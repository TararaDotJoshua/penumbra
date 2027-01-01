// Kernel.m - the kernel side of the jinsb injector, on top of Penumbra's
// Terminus session (Cyanide/kexploit/terminus_backend.h) instead of jinsb's
// own copy of Terminus.
//
// The jinsb engine only needs: kernel reads, checked 64-bit stores, this
// process' proc and task, and a live session while the call pump is built.
// Penumbra already owns the ANE carrier for the lifetime of the app, so
// kernel_run() does not open or close a session: it makes sure the existing
// one is ready, grants this process read-write access under /private/var for
// the pump files in /private/var/tmp, and runs the hook.
#import "Kernel.h"
#import "krw_private.h"
#import "terminus_backend.h"
#import "terminus_sbx.h"
#import "kutils.h"
#import "SettingsViewController.h"
#import <UIKit/UIKit.h>
#include <unistd.h>

extern void app_log(const char *line);
static void L(NSString *f, ...) {
    va_list ap; va_start(ap, f);
    NSString *s = [[NSString alloc] initWithFormat:f arguments:ap];
    va_end(ap);
    app_log(s.UTF8String);
}

static int gReady, gSocket;
static uint64_t gKernelBase, gHeapAnchor;

static int kernel_up(void) {
    if (terminus_backend_is_active()) return 0;
    // Same two-step start Penumbra uses: the first call may only stage KASLR.
    int status = terminus_backend_start();
    if (status != 0) status = terminus_backend_start();
    if (!terminus_backend_is_active()) {
        L(@"[K] RESULT: kernel access is not active (%d) — activate Penumbra first", status);
        return -1;
    }
    return 0;
}

static void kernel_probe(void) {
    gKernelBase = terminus_backend_kernel_base();
    gSocket = krw_uses_socket_carrier() ? 1 : 0;
    uint64_t allproc = terminus_backend_allproc();
    uint64_t first = 0;
    if (allproc && fc_kread(allproc, &first, 8) == 0) gHeapAnchor = fc_strip(first);
    gReady = 1;
}

uint64_t fc_strip(uint64_t pointer) {
    register uint64_t x0 __asm__("x0") = pointer; __asm__(".long 0xdac147e0" : "+r"(x0));      // xpacd x0
    return x0;
}

int fc_kernel_39bit(void) { return (gKernelBase >> 40) == 0xffffff; }

// Same guard as jinsb's Kernel.m: a read of an address that is not kernel
// memory panics ("kaddr not in kernel"), so every read is range-checked.
static int addr_ok(uint64_t a) {
    uint64_t v = a | 0xff00000000000000ull;
    uint64_t base = gKernelBase | 0xff00000000000000ull;
    uint64_t heap = gHeapAnchor | 0xff00000000000000ull;
    if (base && v >= base - 0x4000000ull && v < base + 0x10000000ull) return 1;
    if (fc_kernel_39bit() && gHeapAnchor) return (v > heap ? v - heap : heap - v) < (96ull << 30);
    return v >= 0xfffffe0000000000ull && v < 0xfffffffffffff000ull;
}

int fc_kread(uint64_t address, void *out, uint32_t size) {
    if (!address || !size || !addr_ok(address) || !addr_ok(address + size - 1)) {
        static int said; if (said++ < 4) L(@"[K] read of 0x%llx refused: not an address of kernel memory", address);
        return -1;
    }
    return terminus_backend_read(address, out, size) == 0 ? 0 : -1;
}

int fc_kwrite64(const char *what, uint64_t address, uint64_t value, int live) {
    uint64_t old = 0, now = 0;
    if ((address & 7) || fc_kread(address, &old, 8)) { L(@"[K] %s: cannot read 0x%llx", what, address); return -1; }
    if (old == value) return 0;
    for (int attempt = 0; attempt < 3; attempt++) {
        // socket carrier: one direct eight-byte copy. ANE carrier: zero and
        // exact stores only (the max store must not be used for zero, and the
        // exact store is the one the kernel accepts for a lowered value).
        int s;
        if (gSocket) s = terminus_backend_write(address, &value, 8);
        else if (!value) s = terminus_backend_kwrite64_exact(address, value);
        else if (value > old) s = terminus_backend_kmax64(address, value);
        else s = terminus_backend_kwrite64_exact(address, value);
        if (s != 0) { L(@"[K] %s: store at 0x%llx failed: %d", what, address, s); return -1; }
        if (live) return 0;
        // a store can become visible a little after the call returns
        for (int i = 0; i < 40; i++) { if (fc_kread(address, &now, 8)) return -1; if (now == value) return 0; usleep(5000); }
        L(@"[K] %s: 0x%llx reads 0x%llx, wanted 0x%llx (was 0x%llx), attempt %d", what, address, now, value, old, attempt);
        old = now;
    }
    return -1;
}

uint64_t fc_proc(void) { return terminus_backend_is_active() ? proc_self() : 0; }
uint64_t fc_task(void) { return terminus_backend_is_active() ? task_self() : 0; }

int kernel_run(void (*hook)(void)) {
    if (!hook) return -1;
    if (kernel_up()) return -1;
    if (!gReady) kernel_probe();
    // The pump files live in /private/var/tmp; this app's sandbox does not
    // allow writing there unless it holds the broad extension Penumbra's
    // escape already hands out.
    NSString *why = nil;
    if (!terminus_sbx_escape(&why)) {
        L(@"[K] RESULT: no /private/var write access (%@)", why ?: @"unknown");
        return -1;
    }
    if (!terminus_backend_resume_bulk_reads()) {
        L(@"[K] RESULT: fast kernel reads are not available; restart the device");
        return -1;
    }
    // Cyanide's own live tweaks hold SpringBoard's exception port while they
    // run. jinsb needs that same port for its call pump, so stop and close
    // the Cyanide session first (a no-op when nothing is running).
    settings_destroy_springboard_remote_call();
    usleep(400000);
    hook();
    return 0;
}

static void selftest_hook(void) {
    static uint8_t a[0x400], b[0x400]; double t0 = CFAbsoluteTimeGetCurrent();
    uint64_t task = fc_task();
    int bad = !task || fc_kread(task & ~0xfull, a, sizeof a) || fc_kread(task & ~0xfull, b, sizeof b);
    L(@"[K] self test: 2 x 0x400 bytes of the own task in %.0f ms", (CFAbsoluteTimeGetCurrent() - t0) * 1e3);
    L(@"[K] RESULT: kernel self test %s (proc 0x%llx task 0x%llx)", bad ? "FAILED" : "passed", fc_proc(), task);
}

int kernel_selftest(void) { return kernel_run(selftest_hook); }
