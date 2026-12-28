//
//  force120_apps.m
//  Cyanide
//
//  UIKit picks each scroll view's frame rate from a table: slow scrolling
//  prefers 48 or 60 Hz, the middle 80, the fastest 80 again. An app at 48 or 60
//  shows every other frame of a 120 Hz display, so force120.m alone can't help
//  there. UIKit also has a debug setting that replaces the table, read once in
//  each app, and only if the feature flag UIKit/UIPreferences is on.
//
//  How it works, with no file outside the preferences and no code of ours:
//   - the replacement table is written to the com.apple.UIKit preferences, which
//     apps may read. Without the flag UIKit never looks at it.
//   - the flag can be switched on for one process by an environment variable.
//     FrontBoard asks +[FBApplicationProcess _internalDebugEnvironmentVariables]
//     for extra variables each time SpringBoard opens an app. Its implementation
//     is replaced with objc_getAssociatedObject: called as a method, that looks
//     up (class, selector), where our dictionary is stored.
//   - a second variable lifts Core Animation's limit for apps that ask for more
//     than 60 Hz but don't declare it in their Info.plist.
//
//  Scroll views only ask while they move, so a still display can slow down.
//  Apps that are already open keep the old table until they're opened again. A
//  respring discards the variables; the table stays behind without effect.
//
//  Found in UIKitCore, QuartzCore, FrontBoard and libsystem_featureflags of iOS
//  27.0.1 (24A446), iPhone19,2. force120.m checks the build.
//

#import "force120_apps.h"
#import "remote_objc.h"
#import "../LogTextView.h"

#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#import <stdio.h>
#import <stdlib.h>
#import <string.h>
#import <unistd.h>

// "frames:speed@minimum/preferred/maximum": from the first frame and at any
// speed prefer 120. The minimum is Apple's own for fast scrolling. UIKit raises
// an exception on a table it can't parse, so this is only ever written whole
// and read back before the flag is switched on.
#define F120_TABLE "0:0@80/120/120"
#define F120_TABLE_DOMAIN "com.apple.UIKit"
static const char * const kF120TableKeys[] = { "ScrollViewVFDStaticTable", "ScrollViewVFDDynamicTable" };
enum { kF120TableKeyCount = sizeof(kF120TableKeys) / sizeof(kF120TableKeys[0]) };

#define F120_FLAG_VARIABLE "FEATUREFLAGS_ENABLED"
#define F120_FLAG "UIKit/UIPreferences"
// 0 = by device and Info.plist, 1 = always limited, 2 = never.
#define F120_LIMIT_VARIABLE "CA_ENABLE_HIGH_FRAME_RATE_RESTRICTION"
#define F120_LIMIT_NEVER "2"

#define F120_LAUNCHER "FBApplicationProcess"
#define F120_LAUNCHER_METHOD "_internalDebugEnvironmentVariables"
#define F120_ORIGINAL_KEY "cyanide_force120OriginalEnvironment"

// The lookup runs on SpringBoard's launch threads: the atomic policy keeps the
// dictionary alive for them while it's being replaced.
#define F120_ASSOCIATION_RETAIN_ATOMIC 0x301
#define F120_ADDRESS_MASK 0x0000007fffffffffULL
#define F120_PAGE_MASK 0x3fffULL

#pragma mark - Checks in Cyanide, an app like any other

// With the variable set, apps read the system's list of features from its files
// instead of shared memory. If they couldn't, features would go missing.
static bool f120_feature_list_readable(void)
{
    NSDictionary *features = [NSDictionary dictionaryWithContentsOfFile:@"/System/Library/FeatureFlags/Domain/UIKit.plist"];
    printf("[120HZ] feature list readable from an app: %lu entries\n", (unsigned long)features.count);
    return features.count > 0;
}

// The way UIKit reads it. The value can take a moment to arrive.
static bool f120_table_readable(void)
{
    for (int attempt = 0; attempt < 20; attempt++) {
        NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@F120_TABLE_DOMAIN];
        int found = 0;
        for (int i = 0; i < kF120TableKeyCount; i++) {
            id value = [defaults objectForKey:@(kF120TableKeys[i])];
            if ([value isKindOfClass:NSString.class] && [value isEqualToString:@F120_TABLE]) found++;
        }
        if (found == kF120TableKeyCount) return true;
        usleep(100000);
    }
    return false;
}

// The flag switches on every debug setting of UIKit that has a value.
static void f120_log_other_settings(void)
{
    CFArrayRef keys = CFPreferencesCopyKeyList(CFSTR(F120_TABLE_DOMAIN), kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    NSArray *names = CFBridgingRelease(keys);
    printf("[120HZ] settings in %s: %s\n", F120_TABLE_DOMAIN,
           names ? [names componentsJoinedByString:@", "].UTF8String : "none or not listed");
}

bool force120_apps_active_here(void)
{
    static bool active;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        bool (*enabled)(const char *, const char *) = dlsym(RTLD_DEFAULT, "_os_feature_enabled_impl");
        if (!getenv(F120_FLAG_VARIABLE) || !enabled || !enabled("UIKit", "UIPreferences")) return;
        NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@F120_TABLE_DOMAIN];
        active = [[defaults objectForKey:@(kF120TableKeys[0])] isEqual:@F120_TABLE];
    });
    return active;
}

#pragma mark - The table

// value 0 removes it.
static bool f120_set_table(bool on)
{
    uint64_t domain = r_nsstr_retained(F120_TABLE_DOMAIN);
    uint64_t table = on ? r_nsstr_retained(F120_TABLE) : 0;
    bool ok = r_is_objc_ptr(domain) && (!on || r_is_objc_ptr(table));
    for (int i = 0; ok && i < kF120TableKeyCount; i++) {
        uint64_t key = r_nsstr_retained(kF120TableKeys[i]);
        ok = r_is_objc_ptr(key);
        if (!ok) break;
        r_dlsym_call(R_TIMEOUT, "CFPreferencesSetAppValue", key, table, domain, 0, 0, 0, 0, 0);
        ok = r_last_call_ok();
        r_release(key);
    }
    if (ok) {
        uint64_t saved = r_dlsym_call(R_TIMEOUT, "CFPreferencesAppSynchronize", domain, 0, 0, 0, 0, 0, 0, 0);
        ok = r_last_call_ok() && (saved & 0xff) != 0;
    }
    for (int i = 0; ok && i < kF120TableKeyCount; i++) {
        uint64_t key = r_nsstr_retained(kF120TableKeys[i]);
        uint64_t value = r_is_objc_ptr(key)
            ? r_dlsym_call(R_TIMEOUT, "CFPreferencesCopyAppValue", key, domain, 0, 0, 0, 0, 0, 0) : 0;
        ok = r_is_objc_ptr(key) && r_last_call_ok();
        if (ok && on) {
            ok = r_is_objc_ptr(value) && (r_msg2(value, "isEqual:", table, 0, 0, 0) & 0xff) != 0 && r_last_call_ok();
        } else if (ok) {
            ok = value == 0;
        }
        if (value) r_release(value);
        if (key) r_release(key);
    }
    if (table) r_release(table);
    if (domain) r_release(domain);
    printf("[120HZ] scroll table on=%d ok=%d\n", on, ok);
    return ok;
}

#pragma mark - The variables

static uint64_t f120_launcher(void)
{
    uint64_t launcher = r_class(F120_LAUNCHER);
    return r_is_objc_ptr(launcher) ? launcher : 0;
}

static uint64_t f120_launcher_method(uint64_t launcher)
{
    return r_dlsym_call(R_TIMEOUT, "class_getClassMethod", launcher, r_sel(F120_LAUNCHER_METHOD), 0, 0, 0, 0, 0, 0);
}

static bool f120_associate(uint64_t launcher, const char *key, uint64_t object)
{
    uint64_t selector = r_sel(key);
    if (!selector) return false;
    r_dlsym_call(R_TIMEOUT, "objc_setAssociatedObject", launcher, selector, object,
                 F120_ASSOCIATION_RETAIN_ATOMIC, 0, 0, 0, 0);
    return r_last_call_ok();
}

// The signed address of a function in SpringBoard, 0 if it wasn't found.
static uint64_t f120_remote_function(const char *symbol)
{
    uint64_t name = r_alloc_str(symbol);
    if (!name) return 0;
    uint64_t function = r_dlsym_call(R_TIMEOUT, "dlsym", (uint64_t)-2, name, 0, 0, 0, 0, 0, 0);
    bool completed = r_last_call_ok();
    r_free(name);
    return completed ? function : 0;
}

// How far SpringBoard's copy of a function is from the one here.
static uint64_t f120_distance(const char *symbol, uint64_t remote)
{
    return (remote & F120_ADDRESS_MASK) - ((uint64_t)dlsym(RTLD_DEFAULT, symbol) & F120_ADDRESS_MASK);
}

// objc_getAssociatedObject in SpringBoard. The system libraries are at another
// address there than in an app, but all of them moved by the same distance, in
// whole pages. A second function has to agree on it.
static uint64_t f120_lookup_function(void)
{
    uint64_t function = f120_remote_function("objc_getAssociatedObject");
    uint64_t other = f120_remote_function("class_getClassMethod");
    uint64_t distance = f120_distance("objc_getAssociatedObject", function);
    uint64_t otherDistance = f120_distance("class_getClassMethod", other);
    // An unsigned one would crash SpringBoard when it's installed.
    bool usable = function && other && distance == otherDistance && (distance & F120_PAGE_MASK) == 0 &&
                  (function & ~F120_ADDRESS_MASK) != 0;
    printf("[120HZ] lookup function 0x%llx distance 0x%llx/0x%llx usable=%d\n", function, distance, otherDistance, usable);
    return usable ? function : 0;
}

// Which implementation the method has now, without its signature.
static uint64_t f120_current_implementation(uint64_t method)
{
    uint64_t current = r_dlsym_call(R_TIMEOUT, "method_getImplementation", method, 0, 0, 0, 0, 0, 0, 0);
    return r_last_call_ok() ? current & F120_ADDRESS_MASK : 0;
}

static bool f120_add_variable(uint64_t variables, const char *name, const char *value)
{
    uint64_t key = r_nsstr_retained(name), object = r_nsstr_retained(value);
    bool ok = r_is_objc_ptr(key) && r_is_objc_ptr(object);
    if (ok) {
        r_msg2(variables, "setObject:forKey:", object, key, 0, 0);
        ok = r_last_call_ok();
    }
    if (key) r_release(key);
    if (object) r_release(object);
    return ok;
}

// What the next app would get.
static bool f120_variable_is_served(uint64_t launcher, const char *name, const char *value)
{
    uint64_t variables = r_msg2(launcher, F120_LAUNCHER_METHOD, 0, 0, 0, 0);
    if (!r_last_call_ok() || !r_is_objc_ptr(variables)) return false;
    uint64_t key = r_nsstr_retained(name);
    if (!r_is_objc_ptr(key)) return false;
    uint64_t served = r_msg2(variables, "objectForKey:", key, 0, 0, 0);
    char text[64] = {0};
    bool ok = r_last_call_ok() && r_is_objc_ptr(served) && r_read_nsstring(served, text, sizeof(text)) &&
              strcmp(text, value) == 0;
    r_release(key);
    return ok;
}

// The original goes back first: until then the dictionary is still looked up.
static bool f120_remove_variables(void)
{
    uint64_t launcher = f120_launcher();
    if (!launcher) return false;
    uint64_t key = r_sel(F120_ORIGINAL_KEY);
    if (!key) return false;
    uint64_t saved = r_dlsym_call(R_TIMEOUT, "objc_getAssociatedObject", launcher, key, 0, 0, 0, 0, 0, 0);
    if (!r_last_call_ok()) return false;
    if (!r_is_objc_ptr(saved)) return true;

    uint64_t original = r_msg2(saved, "unsignedLongLongValue", 0, 0, 0, 0);
    uint64_t method = r_last_call_ok() ? f120_launcher_method(launcher) : 0;
    if (!original || !method) return false;
    if (f120_current_implementation(method) != (original & F120_ADDRESS_MASK)) {
        r_dlsym_call(R_TIMEOUT, "method_setImplementation", method, original, 0, 0, 0, 0, 0, 0);
        if (f120_current_implementation(method) != (original & F120_ADDRESS_MASK)) return false;
    }
    return f120_associate(launcher, F120_LAUNCHER_METHOD, 0) && f120_associate(launcher, F120_ORIGINAL_KEY, 0);
}

static bool f120_install_variables(void)
{
    uint64_t launcher = f120_launcher();
    uint64_t method = launcher ? f120_launcher_method(launcher) : 0;
    uint64_t lookup = method ? f120_lookup_function() : 0;
    if (!lookup) return false;
    uint64_t original = r_dlsym_call(R_TIMEOUT, "method_getImplementation", method, 0, 0, 0, 0, 0, 0, 0);
    if (!r_last_call_ok() || !original || (original & F120_ADDRESS_MASK) == (lookup & F120_ADDRESS_MASK)) return false;

    uint64_t variables = r_msg2(r_class("NSMutableDictionary"), "new", 0, 0, 0, 0);
    bool ok = r_last_call_ok() && r_is_objc_ptr(variables) &&
              f120_add_variable(variables, F120_FLAG_VARIABLE, F120_FLAG) &&
              f120_add_variable(variables, F120_LIMIT_VARIABLE, F120_LIMIT_NEVER) &&
              f120_associate(launcher, F120_LAUNCHER_METHOD, variables);
    if (r_is_objc_ptr(variables)) r_release(variables);
    if (!ok) return false;

    uint64_t saved = r_msg2(r_class("NSNumber"), "numberWithUnsignedLongLong:", original, 0, 0, 0);
    if (!r_last_call_ok() || !r_is_objc_ptr(saved) || !f120_associate(launcher, F120_ORIGINAL_KEY, saved)) return false;

    r_dlsym_call(R_TIMEOUT, "method_setImplementation", method, lookup, 0, 0, 0, 0, 0, 0);
    return f120_current_implementation(method) == (lookup & F120_ADDRESS_MASK) &&
           f120_variable_is_served(launcher, F120_FLAG_VARIABLE, F120_FLAG) &&
           f120_variable_is_served(launcher, F120_LIMIT_VARIABLE, F120_LIMIT_NEVER);
}

#pragma mark - Apply and stop

bool force120_apps_apply_in_session(void)
{
    // Nothing may point apps at the table while it's being written.
    if (!f120_remove_variables()) {
        log_user("[120HZ] The earlier setup for apps could not be removed. Respring, then try again.\n");
        return false;
    }
    if (!f120_feature_list_readable()) {
        log_user("[120HZ] Apps can't read the system's feature list here. Apps keep Apple's scroll speeds.\n");
        return false;
    }
    f120_log_other_settings();
    if (!f120_set_table(true) || !f120_table_readable()) {
        log_user("[120HZ] The scroll table could not be saved for apps. Apps keep Apple's scroll speeds.\n");
        f120_set_table(false);
        return false;
    }
    if (!f120_install_variables()) {
        log_user("[120HZ] SpringBoard could not be set up to open apps with the new table.\n");
        force120_apps_stop_in_session();
        return false;
    }
    log_user("[120HZ] Apps opened from now on scroll at 120 Hz at every speed. Close and reopen the ones already open.\n");
    return true;
}

bool force120_apps_stop_in_session(void)
{
    bool removed = f120_remove_variables();
    // Never while apps are still pointed at it.
    bool cleared = removed && f120_set_table(false);
    printf("[120HZ] apps stop variables=%d table=%d\n", removed, cleared);
    return removed && cleared;
}
