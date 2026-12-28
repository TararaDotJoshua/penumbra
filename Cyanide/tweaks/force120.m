//
//  force120.m
//  Cyanide
//
//  iPhones ask for only 80 Hz at many scroll speeds: UIKit and Core Animation
//  map speed to {min, max, preferred} and prefer 80 (or 60, 48) for most of it.
//  The range still allows 120, and every app follows the render server's frame
//  interval inside its own range. So one 120 Hz request from SpringBoard turns
//  80 into 120, with no code in the apps. What prefers 60 or 48 stays at 60;
//  force120_apps.m takes care of that.
//
//  How it works, with no code of ours in SpringBoard:
//   - a CADynamicFrameRateSource asks the render server for 120 Hz. It draws
//     nothing and has no callback; paused, its request is withdrawn.
//   - SpringBoard's exclusive touch gesture sees each touch begin and end. Two
//     targets are added to it: an NSInvocation of [source setPaused:NO], and
//     -[UIDelayedAction touch], which restarts a countdown.
//   - when the countdown ends, the UIDelayedAction runs an NSInvocation of
//     [source setPaused:YES], and the display is back to Apple's behaviour.
//     Always-on display and Low Power Mode are left alone.
//   - the render server option CA_VELOCITY_FRAME_RATE_UNCONSTRAINED lets fast
//     moving layers go above 60 Hz. It only matters while they move.
//
//  The gesture reports no movement, so in apps one touch longer than the
//  countdown falls back to Apple's rates until it ends. While SpringBoard itself
//  scrolls, its timers wait, so 120 Hz should last until the finger lifts.
//
//  Everything is kept in one array associated with the source's class, so a
//  reopened Cyanide finds it again. A respring discards it. The render server
//  option lives in backboardd and stays until it's turned off or a reboot.
//
//  Found in QuartzCore and UIKitCore of iOS 27.0.1 (24A446), iPhone19,2.
//

#import "force120.h"
#import "force120_apps.h"
#import "remote_objc.h"
#import "../LogTextView.h"
#import "../TaskRop/RemoteCall.h"
#import "../kexploit/persistence.h"

#import <stdio.h>
#import <string.h>
#import <sys/sysctl.h>

// Option numbers move between iOS builds; this one is from 24A446.
#define F120_VERIFIED_BUILD "24A446"
#define F120_OPTION_VELOCITY_UNCONSTRAINED 134

// Counted from each touch's beginning and end: a flick is over by then. With
// nothing moving, the request alone draws no frames.
static const double kF120HoldSeconds = 5.0;

// Requests without a reason are limited to 80 Hz. Any nonzero value counts.
static const uint32_t kF120Reason = 0x10001;

// OBJC_ASSOCIATION_RETAIN_NONATOMIC: the atomic one autoreleases the state on
// our thread each time it's read.
#define F120_ASSOCIATION_RETAIN 1

// Order of the objects in the state array. Always-on keeps only the source.
enum {
    kF120Source = 0,
    kF120Hold,
    kF120Release,
    kF120Countdown,
    kF120Gesture,
};

typedef struct { float minimum, maximum, preferred; } F120FrameRateRange;

// What was applied in this boot, saved across Cyanide launches. Written before
// anything changes and removed only by a confirmed stop.
static NSString * const kF120RecordKey = @"CyanideForce120Applied";
static NSString * const kF120RecordBoot = @"boot";
static NSString * const kF120RecordBootTime = @"bootTime";
static NSString * const kF120RecordAlwaysHold = @"alwaysHold";
static NSString * const kF120RecordAllApps = @"allApps";

bool force120_build_verified(void)
{
    static bool verified;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        char build[32] = {0};
        size_t size = sizeof(build) - 1;
        verified = sysctlbyname("kern.osversion", build, &size, NULL, 0) == 0 &&
                   strcmp(build, F120_VERIFIED_BUILD) == 0;
    });
    return verified;
}

#pragma mark - Record

static NSDictionary *f120_record(void)
{
    NSDictionary *record = [NSUserDefaults.standardUserDefaults dictionaryForKey:kF120RecordKey];
    return record && krw_persistence_stamps_match_current_boot(record[kF120RecordBoot], record[kF120RecordBootTime])
        ? record : nil;
}

static void f120_save_record(bool alwaysHold, bool allApps)
{
    // The boot session can be unreadable; the boot time is compared then.
    [NSUserDefaults.standardUserDefaults setObject:@{ kF120RecordBoot: krw_persistence_current_boot_uuid() ?: @"",
                                                      kF120RecordBootTime: @(krw_persistence_current_boot_time_sec()),
                                                      kF120RecordAlwaysHold: @(alwaysHold),
                                                      kF120RecordAllApps: @(allApps) }
                                            forKey:kF120RecordKey];
}

static void f120_clear_record(void)
{
    [NSUserDefaults.standardUserDefaults removeObjectForKey:kF120RecordKey];
}

bool force120_undo_pending(void)
{
    return f120_record() != nil;
}

bool force120_applied_with(bool alwaysHold, bool allApps)
{
    NSDictionary *record = f120_record();
    return record && [record[kF120RecordAlwaysHold] boolValue] == alwaysHold &&
           [record[kF120RecordAllApps] boolValue] == allApps;
}

#pragma mark - Render server option

static bool f120_set_velocity_option(bool on)
{
    r_dlsym_call(R_TIMEOUT, "CARenderServerSetDebugOption",
                 0, F120_OPTION_VELOCITY_UNCONSTRAINED, on ? 1 : 0, 0, 0, 0, 0, 0);
    if (!r_last_call_ok()) return false;
    uint64_t value = r_dlsym_call(R_TIMEOUT, "CARenderServerGetDebugOption",
                                  0, F120_OPTION_VELOCITY_UNCONSTRAINED, 0, 0, 0, 0, 0, 0);
    bool ok = r_last_call_ok() && ((value & 1) != 0) == on;
    printf("[120HZ] velocity option on=%d value=0x%llx ok=%d\n", on, value, ok);
    return ok;
}

#pragma mark - State in SpringBoard

static uint64_t f120_anchor(void) { return r_class("CADynamicFrameRateSource"); }
static uint64_t f120_state_key(void) { return r_sel("cyanide_force120State"); }

// False when it couldn't be read, so "nothing there" is not guessed.
static bool f120_load_state(uint64_t *stateOut)
{
    uint64_t anchor = f120_anchor(), key = f120_state_key();
    if (!r_is_objc_ptr(anchor) || !key) return false;
    *stateOut = r_dlsym_call(R_TIMEOUT, "objc_getAssociatedObject", anchor, key, 0, 0, 0, 0, 0, 0);
    return r_last_call_ok();
}

static bool f120_store_state(uint64_t state)
{
    r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject",
                 f120_anchor(), f120_state_key(), state, F120_ASSOCIATION_RETAIN, 0, 0, 0, 0);
    return r_last_call_ok();
}

static uint64_t f120_state_object(uint64_t state, uint64_t index)
{
    uint64_t object = r_msg2(state, "objectAtIndex:", index, 0, 0, 0);
    return r_last_call_ok() && r_is_objc_ptr(object) ? object : 0;
}

static bool f120_main(uint64_t object, const char *selector, uint64_t a0, uint64_t a1)
{
    r_msg2_main(object, selector, a0, a1, 0, 0);
    return r_last_main_ok();
}

// For what could be the last reference: these objects belong to the main thread.
static void f120_release_on_main(uint64_t object)
{
    if (!r_is_objc_ptr(object)) return;
    r_msg2(object, "performSelectorOnMainThread:withObject:waitUntilDone:", r_sel("release"), 0, 0, 0);
}

// Takes the state away from the class and lets it go.
static bool f120_discard_state(uint64_t state)
{
    r_msg2(state, "retain", 0, 0, 0, 0);
    if (!r_last_call_ok()) return false;
    bool ok = f120_store_state(0);
    f120_release_on_main(state);
    return ok;
}

// Withdraws the request. In this order, and only as far as each step is
// confirmed: touches stop asking for 120 Hz, the request is withdrawn, and only
// then does the countdown go, which would have withdrawn it otherwise. If a step
// fails, the state stays so that a later stop can try again.
static bool f120_tear_down(void)
{
    uint64_t state = 0;
    if (!f120_load_state(&state)) return false;
    if (!r_is_objc_ptr(state)) return true;

    uint64_t count = r_msg2(state, "count", 0, 0, 0, 0);
    if (!r_last_call_ok()) return false;
    uint64_t source = f120_state_object(state, kF120Source);
    if (!source) return false;

    if (count <= kF120Gesture) {   // always on: no touch targets
        return f120_main(source, "setPaused:", 1, 0) && f120_discard_state(state);
    }
    uint64_t gesture = f120_state_object(state, kF120Gesture);
    uint64_t hold = f120_state_object(state, kF120Hold);
    uint64_t countdown = f120_state_object(state, kF120Countdown);
    return gesture && hold && countdown &&
           f120_main(gesture, "removeTarget:action:", hold, r_sel("invoke")) &&
           f120_main(source, "setPaused:", 1, 0) &&
           f120_main(gesture, "removeTarget:action:", countdown, r_sel("touch")) &&
           f120_main(countdown, "cancel", 0, 0) &&
           f120_discard_state(state);
}

#pragma mark - Building the parts

// A retained, still paused source that asks for 120 Hz once it's unpaused.
static uint64_t f120_make_source(void)
{
    uint64_t display = r_msg2_main(r_class("CADisplay"), "mainDisplay", 0, 0, 0, 0);
    if (!r_last_main_ok() || !r_is_objc_ptr(display)) return 0;
    uint64_t allocated = r_msg2(f120_anchor(), "alloc", 0, 0, 0, 0);
    if (!r_is_objc_ptr(allocated)) return 0;
    uint64_t source = r_msg2_main(allocated, "initWithDisplay:", display, 0, 0, 0);
    if (!r_last_main_ok() || !r_is_objc_ptr(source)) return 0;

    uint64_t reasons = r_dlsym_call(R_TIMEOUT, "calloc", 1, 16, 0, 0, 0, 0, 0, 0);
    bool ok = reasons && remote_write(reasons, &kF120Reason, sizeof(kF120Reason)) &&
              f120_main(source, "setHighFrameRateReasons:count:", reasons, 1);
    if (ok) r_free(reasons);   // copied by then; after a lost reply it may still be read

    const F120FrameRateRange range = { 120, 120, 120 };
    if (ok) {
        r_msg2_main_raw(source, "setPreferredFrameRateRange:", &range, sizeof(range),
                        NULL, 0, NULL, 0, NULL, 0);
        ok = r_last_main_ok();
    }
    if (ok) return source;
    f120_release_on_main(source);
    return 0;
}

// A retained invocation of [source setPaused:paused] that keeps the source alive.
static uint64_t f120_make_pause_invocation(uint64_t source, bool paused)
{
    const uint8_t value = paused ? 1 : 0;
    uint64_t invocation = r_invocation_retained(source, "setPaused:", &value, sizeof(value));
    if (!invocation) return 0;
    r_msg2(invocation, "setTarget:", source, 0, 0, 0);
    bool ok = r_last_call_ok();
    if (ok) {
        r_msg2(invocation, "retainArguments", 0, 0, 0, 0);
        ok = r_last_call_ok();
    }
    if (ok) return invocation;
    f120_release_on_main(invocation);
    return 0;
}

// A retained UIDelayedAction that runs `invocation` when it isn't touched for
// kF120HoldSeconds. Its init starts the first countdown.
static uint64_t f120_make_countdown(uint64_t invocation)
{
    uint64_t allocated = r_msg2(r_class("UIDelayedAction"), "alloc", 0, 0, 0, 0);
    uint64_t invoke = r_sel("invoke");
    if (!r_is_objc_ptr(allocated) || !invoke) return 0;
    const uint64_t userInfo = 0;
    uint64_t countdown = r_msg2_main_raw(allocated, "initWithTarget:action:userInfo:delay:",
                                         &invocation, sizeof(invocation), &invoke, sizeof(invoke),
                                         &userInfo, sizeof(userInfo),
                                         &kF120HoldSeconds, sizeof(kF120HoldSeconds));
    return r_last_main_ok() && r_is_objc_ptr(countdown) ? countdown : 0;
}

// The main display's exclusive touch gesture: SpringBoard's own observer of
// every touch sequence. Only looked up; the accessors that create a manager
// assert on displays they don't know.
static uint64_t f120_touch_gesture(void)
{
    uint64_t shared = r_msg2_main(r_class("_UISystemGestureManager"), "_sharedInstanceIfExists", 0, 0, 0, 0);
    uint64_t screen = r_msg2_main(r_class("UIScreen"), "mainScreen", 0, 0, 0, 0);
    if (!r_is_objc_ptr(shared) || !r_is_objc_ptr(screen)) return 0;
    uint64_t identity = r_msg2_main(screen, "displayIdentity", 0, 0, 0, 0);
    uint64_t managers = r_ivar_value(shared, "_displayIdentityToManagerMap");
    if (!r_is_objc_ptr(identity) || !r_is_objc_ptr(managers)) return 0;
    uint64_t manager = r_msg2_main(managers, "objectForKey:", identity, 0, 0, 0);
    if (!r_responds(manager, "exclusiveTouchGesture")) return 0;
    uint64_t gesture = r_msg2_main(manager, "exclusiveTouchGesture", 0, 0, 0, 0);
    return r_responds(gesture, "removeTarget:action:") ? gesture : 0;
}

static bool f120_available(void)
{
    uint64_t source = f120_anchor();
    uint64_t countdown = r_class("UIDelayedAction");
    return r_is_objc_ptr(source) && r_is_objc_ptr(countdown) &&
           r_dlsym_call(R_TIMEOUT, "class_getInstanceMethod", source,
                        r_sel("setHighFrameRateReasons:count:"), 0, 0, 0, 0, 0, 0) != 0 &&
           r_dlsym_call(R_TIMEOUT, "class_getInstanceMethod", countdown,
                        r_sel("touch"), 0, 0, 0, 0, 0, 0) != 0;
}

#pragma mark - Apply and stop

static bool f120_append(uint64_t state, uint64_t object)
{
    if (!r_is_objc_ptr(object)) return false;
    r_msg2(state, "addObject:", object, 0, 0, 0);
    return r_last_call_ok();
}

// Hands our reference over to the array.
static bool f120_append_owned(uint64_t state, uint64_t object)
{
    bool ok = f120_append(state, object);
    f120_release_on_main(object);
    return ok;
}

// The state is stored before anything is switched on, so that whatever gets
// switched on can always be found and undone.
static bool f120_start(bool alwaysHold)
{
    uint64_t state = r_msg2(r_class("NSMutableArray"), "new", 0, 0, 0, 0);
    if (!r_last_call_ok() || !r_is_objc_ptr(state)) return false;

    uint64_t source = f120_make_source();
    uint64_t hold = 0, countdown = 0, gesture = 0;
    bool ok = f120_append_owned(state, source), counting = false;
    if (ok && !alwaysHold) {
        hold = f120_make_pause_invocation(source, false);
        ok = f120_append_owned(state, hold);
        uint64_t release = ok ? f120_make_pause_invocation(source, true) : 0;
        ok = ok && f120_append_owned(state, release);
        gesture = ok ? f120_touch_gesture() : 0;
        if (ok && !gesture) log_user("[120HZ] SpringBoard's touch gesture was not found.\n");
        counting = ok = ok && gesture;
        countdown = ok ? f120_make_countdown(release) : 0;
        ok = ok && f120_append(state, countdown) && f120_append(state, gesture);
    }
    ok = ok && f120_store_state(state);
    // The countdown is running and doesn't keep its target alive for certain.
    // If it can't be cancelled, the parts are left behind; the source is paused.
    if (ok || !counting || (countdown && f120_main(countdown, "cancel", 0, 0))) {
        f120_release_on_main(countdown);
        f120_release_on_main(state);
    }
    if (!ok) return false;

    if (alwaysHold) return f120_main(source, "setPaused:", 0, 0);
    // Countdown first: a hold must never be there without one.
    return f120_main(gesture, "addTarget:action:", countdown, r_sel("touch")) &&
           f120_main(gesture, "addTarget:action:", hold, r_sel("invoke"));
}

bool force120_apply_in_session(bool alwaysHold, bool allApps)
{
    if (!force120_build_verified()) {
        log_user("[120HZ] Only checked on iOS 27.0.1 (%s). Nothing changed.\n", F120_VERIFIED_BUILD);
        return false;
    }
    if (!f120_available()) {
        log_user("[120HZ] The frame rate classes were not found. Nothing changed.\n");
        return false;
    }
    f120_save_record(alwaysHold, allApps);
    if (!f120_tear_down()) {
        log_user("[120HZ] The earlier setup could not be removed. Try again, or respring first.\n");
        return false;
    }
    if (!f120_start(alwaysHold)) {
        log_user("[120HZ] Could not set up 120 Hz.\n");
        force120_stop_in_session();
        return false;
    }
    if (!f120_set_velocity_option(true)) {
        log_user("[120HZ] The render server refused the option for fast animations. Touch and scrolling still work.\n");
    }
    if (alwaysHold) log_user("[120HZ] 120 Hz is requested all the time.\n");
    else log_user("[120HZ] 120 Hz for %.0f seconds each time a touch starts or ends.\n", kF120HoldSeconds);
    // The rest works without this part, but then it isn't what was asked for.
    return allApps ? force120_apps_apply_in_session() : force120_apps_stop_in_session();
}

bool force120_stop_in_session(void)
{
    if (!force120_build_verified()) return true;   // never applied here
    bool removed = f120_tear_down();
    bool optionOff = f120_set_velocity_option(false);
    bool appsOff = force120_apps_stop_in_session();
    printf("[120HZ] stop removed=%d optionOff=%d appsOff=%d\n", removed, optionOff, appsOff);
    if (removed && optionOff && appsOff) {
        f120_clear_record();
        return true;
    }
    log_user("[120HZ] Turning off was not confirmed. Restore the normal frame rate again in the tweak's settings.\n");
    return false;
}
