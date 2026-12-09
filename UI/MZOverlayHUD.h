//
//  MZOverlayHUD.h
//  HUD nhỏ nằm trên màn hình game: trạng thái phiên + số địch + FPS.
//

#import <UIKit/UIKit.h>

@interface MZOverlayHUD : UIView

- (void)setEnemyCount:(NSInteger)count distance:(CGFloat)meters;
- (void)setFPS:(CGFloat)fps memory:(CGFloat)mb;
- (void)setRunning:(BOOL)running;

@end
