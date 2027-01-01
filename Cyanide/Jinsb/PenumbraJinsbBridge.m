//
//  PenumbraJinsbBridge.m
//  Penumbra
//

#import "PenumbraJinsbBridge.h"
#import "Prefs.h"
#import "Sources.h"
#import "AppInject.h"
#import "Bridge.h"
#import "ViewController.h"

BOOL penumbra_jinsb_is_running(void)
{
    extern int g_rl_ready;
    return g_rl_ready != 0;
}

UIViewController *penumbra_jinsb_root(void)
{
    prefs_keep_copy();

    UINavigationController *log = [[UINavigationController alloc] initWithRootViewController:[MainViewController shared]];
    log.tabBarItem = [[UITabBarItem alloc] initWithTitle:T(@"Log") image:[UIImage systemImageNamed:@"text.alignleft"] tag:0];
    UINavigationController *tweaks = [[UINavigationController alloc] initWithRootViewController:[TweaksViewController new]];
    tweaks.tabBarItem = [[UITabBarItem alloc] initWithTitle:T(@"Tweaks") image:[UIImage systemImageNamed:@"slider.horizontal.3"] tag:1];
    UINavigationController *apps = [[UINavigationController alloc] initWithRootViewController:[AppsViewController new]];
    apps.tabBarItem = [[UITabBarItem alloc] initWithTitle:T(@"Apps") image:[UIImage systemImageNamed:@"app.badge.checkmark"] tag:3];
    UINavigationController *sources = [[UINavigationController alloc] initWithRootViewController:[JinsbSourcesViewController new]];
    sources.tabBarItem = [[UITabBarItem alloc] initWithTitle:T(@"Sources") image:[UIImage systemImageNamed:@"shippingbox"] tag:2];

    UITabBarController *tabs = [UITabBarController new];
    tabs.viewControllers = @[ log, tweaks, apps, sources ];
    return tabs;
}
