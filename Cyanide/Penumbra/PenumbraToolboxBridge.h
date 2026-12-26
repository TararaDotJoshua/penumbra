//
//  PenumbraToolboxBridge.h
//  Penumbra — semi-jailbreak control panel
//
//  Thin Objective-C bridge between the SwiftUI toolbox and the existing
//  UIKit tool screens (settings_make_* factories). The tool screens are
//  reused as-is until each one is rebuilt in SwiftUI.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface PenumbraToolboxBridge : NSObject

/// Fresh tool screen for a toolbox identifier: "files", "processes",
/// "cleaner", "sysinfo", "daemons". nil for an unknown identifier.
+ (nullable UIViewController *)makeToolViewControllerForIdentifier:(NSString *)identifier;

/// The legacy tab UI (MainTabBarController) kept aside while its screens are
/// still being rebuilt. Retained by SceneDelegate; the bridge holds it weakly.
+ (void)setLegacyRootViewController:(nullable UIViewController *)controller;
+ (nullable UIViewController *)legacyRootViewController;

@end

NS_ASSUME_NONNULL_END
