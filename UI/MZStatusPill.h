//
//  MZStatusPill.h
//  Ô trạng thái nhỏ trong header: GAME PROCESS / HUD OVERLAY.
//

#import <UIKit/UIKit.h>

@interface MZStatusPill : UIView

@property (nonatomic, copy) NSString *value;

- (instancetype)initWithCaption:(NSString *)caption value:(NSString *)value dot:(UIColor *)dot;

- (void)setValue:(NSString *)value color:(UIColor *)color;

@end
