//
//  MZMenuController.h
//  Panel menu chính: header + 3 tab (AIM / ESP / MISC) + nút START/STOP.
//

#import <UIKit/UIKit.h>

@interface MZMenuController : UIViewController

@property (nonatomic, copy) void (^onClose)(void);
@property (nonatomic, copy) void (^onToggleHUD)(BOOL running);

- (void)showMenu;
- (void)hideMenu;
- (BOOL)menuVisible;

@end
