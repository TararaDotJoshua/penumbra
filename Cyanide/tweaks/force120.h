//
//  force120.h
//  Cyanide
//
//  120 Hz for a few seconds around each touch, and the normal LTPO range the
//  rest of the time. See force120.m.
//

#ifndef force120_h
#define force120_h

#import <stdbool.h>

// alwaysHold: ask for 120 Hz all the time instead of only around touches.
// allApps: also open apps with 120 Hz at every scroll speed (force120_apps.h).
bool force120_apply_in_session(bool alwaysHold, bool allApps);
bool force120_stop_in_session(void);
// Something from this boot is still to be turned off. Stays true after a failed
// stop and after a respring; only a confirmed stop or a reboot ends it.
bool force120_undo_pending(void);
// The last apply used these values and hasn't been stopped since.
bool force120_applied_with(bool alwaysHold, bool allApps);

// The Core Animation option number below is checked for this iOS build.
bool force120_build_verified(void);

#endif /* force120_h */
