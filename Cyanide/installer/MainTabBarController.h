//
//  MainTabBarController.h
//  Cyanide
//
//  Hosts the QueuePopupBar above the system tab bar, and opens the queue in a
//  sheet from it. On a phone in landscape, SideTabBar takes the place of both.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MainTabBarController : UITabBarController
// Penumbra: close handler when this tab UI is shown as the legacy toolbox
// inside the SwiftUI presenter. Adds a Done button to each tab root.
@property (nonatomic, copy, nullable) void (^onCloseToolbox)(void);
// Suppresses/restores the queue popup bar (used by pushed full-screen views
// such as the Process Viewer so the banner doesn't float above them).
- (void)setPopupBarSuppressed:(BOOL)suppressed;
@end

NS_ASSUME_NONNULL_END
