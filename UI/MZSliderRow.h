//
//  MZSliderRow.h
//  Dòng có thanh kéo (AimSpeed, FOV, khoảng cách ESP...).
//

#import <UIKit/UIKit.h>

@interface MZSliderRow : UIView

- (instancetype)initWithTitle:(NSString *)title
                          key:(NSString *)key
                          min:(CGFloat)min
                          max:(CGFloat)max
                       format:(NSString *)format   // vd: @"%.0f%%"  |  @"%d m"  |  @"%.2f"
                     fallback:(CGFloat)fallback;

@property (nonatomic, copy) void (^onChange)(CGFloat value);

@end
