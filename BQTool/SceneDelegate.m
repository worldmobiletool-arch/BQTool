/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
#import "SceneDelegate.h"
#import "AuthVC.h"
#import "FilesVC.h"

@implementation SceneDelegate

- (void)scene:(UIScene *)scene
willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)connectionOptions {
    UIWindowScene *windowScene = (UIWindowScene *)scene;
    self.window = [[UIWindow alloc] initWithWindowScene:windowScene];

    AuthVC *auth = [[AuthVC alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:auth];
    self.window.rootViewController = nav;
    [self.window makeKeyAndVisible];
}

@end
/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */