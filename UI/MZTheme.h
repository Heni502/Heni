//
//  MZTheme.h
//  Bảng màu / font / kích thước dùng chung cho toàn bộ menu.
//

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface MZTheme : NSObject

+ (UIColor *)bgTop;
+ (UIColor *)bgBottom;
+ (UIColor *)card;
+ (UIColor *)cardStroke;
+ (UIColor *)accent;        // mint
+ (UIColor *)accentSoft;
+ (UIColor *)cyan;
+ (UIColor *)danger;
+ (UIColor *)textPrimary;
+ (UIColor *)textSecondary;
+ (UIColor *)textFaint;

+ (UIFont *)titleFont:(CGFloat)size;
+ (UIFont *)headerFont:(CGFloat)size;
+ (UIFont *)bodyFont:(CGFloat)size;
+ (UIFont *)monoFont:(CGFloat)size;

+ (CAGradientLayer *)ambientGlowInRect:(CGRect)rect;
+ (CAGradientLayer *)panelGradientInRect:(CGRect)rect;
+ (CAGradientLayer *)accentButtonGradientInRect:(CGRect)rect;

@end
