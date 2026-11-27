#import <UIKit/UIKit.h>
#import "KelenRootController.h"
#import "KelenVarCleanController.h"
#import "KelenSettingController.h"
#import "KelenStrings.h"

// Diem vao ung dung cau hinh doc lap: 3 tab Blacklist / varClean / Setting.
// Chi ghi file plist cau hinh chung; KHONG chua hook cua tweak.

@interface KelenAppDelegate : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation KelenAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];

    UINavigationController *blacklistNav =
        [[UINavigationController alloc] initWithRootViewController:[KelenRootController new]];
    blacklistNav.tabBarItem = [[UITabBarItem alloc]
        initWithTitle:[KelenStrings t:@"tabBlacklist"]
              image:[UIImage systemImageNamed:@"list.bullet"]
                tag:0];

    UINavigationController *cleanNav =
        [[UINavigationController alloc] initWithRootViewController:[KelenVarCleanController new]];
    cleanNav.tabBarItem = [[UITabBarItem alloc]
        initWithTitle:[KelenStrings t:@"tabVarClean"]
              image:[UIImage systemImageNamed:@"trash"]
                tag:1];

    UINavigationController *settingNav =
        [[UINavigationController alloc] initWithRootViewController:[KelenSettingController new]];
    settingNav.tabBarItem = [[UITabBarItem alloc]
        initWithTitle:[KelenStrings t:@"tabSetting"]
              image:[UIImage systemImageNamed:@"gearshape"]
                tag:2];

    UITabBarController *tabs = [UITabBarController new];
    tabs.viewControllers = @[ blacklistNav, cleanNav, settingNav ];

    self.window.rootViewController = tabs;
    [self.window makeKeyAndVisible];
    return YES;
}

@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([KelenAppDelegate class]));
    }
}
