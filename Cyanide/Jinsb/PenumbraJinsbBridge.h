//
//  PenumbraJinsbBridge.h
//  Penumbra
//
//  Entry point to the jinsb live-tweak engine that is built into Penumbra.
//  The engine's own screens (Log, Tweaks, Apps, Sources) are returned as one
//  UITabBarController for Penumbra's SwiftUI Tools screen to host.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// True while jinsb's hooks and tweaks are running in SpringBoard.
BOOL penumbra_jinsb_is_running(void);

/// The jinsb tab UI: Log | Tweaks | Apps | Sources.
UIViewController *penumbra_jinsb_root(void);

NS_ASSUME_NONNULL_END
