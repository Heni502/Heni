//
//  Tweak.xm
//  Gắn overlay window + nút nổi + panel menu vào Free Fire VN.
//

#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "UI/MZMenuController.h"
#import "UI/MZFloatButton.h"
#import "UI/MZOverlayHUD.h"
#import "UI/MZTheme.h"
#import "Bridge/MZBridge.h"

#pragma mark - Window cho phép chạm xuyên qua

@interface MZOverlayWindow : UIWindow
@end

@implementation MZOverlayWindow

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    UIView *hit = [super hitTest:point withEvent:event];
    // chạm vào vùng trống thì trả về game
    if (hit == self.rootViewController.view) return nil;
    return hit;
}

@end

#pragma mark - Trạng thái

static MZOverlayWindow *gWindow;
static MZMenuController *gMenu;
static MZFloatButton *gButton;
static MZOverlayHUD *gHUD;

static UIWindowScene *MZActiveScene(void) {
    for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
        if ([s isKindOfClass:[UIWindowScene class]] &&
            s.activationState == UISceneActivationStateForegroundActive) {
            return (UIWindowScene *)s;
        }
    }
    for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
        if ([s isKindOfClass:[UIWindowScene class]]) return (UIWindowScene *)s;
    }
    return nil;
}

static void MZInstallOverlay(void) {
    if (gWindow) return;

    UIWindowScene *scene = MZActiveScene();
    if (scene) {
        gWindow = [[MZOverlayWindow alloc] initWithWindowScene:scene];
    } else {
        gWindow = [[MZOverlayWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    }

    gWindow.windowLevel = UIWindowLevelStatusBar + 240.0;
    gWindow.backgroundColor = [UIColor clearColor];
    gWindow.rootViewController = [UIViewController new];
    gWindow.rootViewController.view.backgroundColor = [UIColor clearColor];
    gWindow.hidden = NO;

    // panel menu
    gMenu = [MZMenuController new];
    gMenu.view.frame = gWindow.bounds;
    gMenu.onClose = ^{
        if (gButton) [gButton show];
    };
    gMenu.onToggleHUD = ^(BOOL running) {
        if (gHUD) [gHUD setRunning:running];
    };
    [gWindow.rootViewController addChildViewController:gMenu];
    [gWindow.rootViewController.view addSubview:gMenu.view];
    [gMenu didMoveToParentViewController:gWindow.rootViewController];
    gMenu.view.hidden = YES;

    // nút nổi
    gButton = [MZFloatButton new];
    gButton.onTap = ^{
        [gMenu showMenu];
        [gButton hide];   // ẩn nút khi panel mở
    };
    [gWindow.rootViewController.view addSubview:gButton];

    // HUD nhỏ (chỉ hiện khi bật trong cài đặt)
    gHUD = [MZOverlayHUD new];
    gHUD.frame = CGRectMake(14, 58, 176, 40);
    gHUD.hidden = YES;
    [gWindow.rootViewController.view addSubview:gHUD];

    // nối logic: mỗi lần gạt công tắc, MZBridge phát ra key + value
    [MZBridge setHook:^(NSString *key, id value) {
        NSLog(@"[Mizze] %@ -> %@", key, value);
        // TODO: nối vào hàm bật/tắt thật của bạn ở đây
    }];

    NSLog(@"[Mizze] overlay installed");
}

static void MZRefreshFrames(void) {
    if (!gWindow) return;
    gWindow.frame = [UIScreen mainScreen].bounds;
    gMenu.view.frame = gWindow.bounds;
}

%ctor {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        if (!gWindow) MZInstallOverlay();
        MZRefreshFrames();
    }];

    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidChangeStatusBarOrientationNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        MZRefreshFrames();
    }];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        MZInstallOverlay();
    });
}
