//
//  MZFloatButton.h
//  Nút nổi kéo được, nhớ vị trí (FloatingMenuBtnX / FloatingMenuBtnY).
//

#import <UIKit/UIKit.h>

@interface MZFloatButton : UIView

@property (nonatomic, copy) void (^onTap)(void);

- (void)show;
- (void)hide;

@end
