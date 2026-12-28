//
//  force120_apps.h
//  Cyanide
//
//  120 Hz at every scroll speed in every app opened afterwards. The second half
//  of force120.m, which calls it. See force120_apps.m.
//

#ifndef force120_apps_h
#define force120_apps_h

#import <stdbool.h>

// False when something could not be confirmed; then nothing stays switched on.
bool force120_apps_apply_in_session(void);
// True when nothing of it is left, also when there was nothing.
bool force120_apps_stop_in_session(void);
// Cyanide itself was opened with it. Asks UIKit's own conditions, so it shows
// what other apps get.
bool force120_apps_active_here(void);

#endif /* force120_apps_h */
