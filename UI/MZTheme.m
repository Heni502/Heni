//
//  MZTheme.m
//

#import "MZTheme.h"

static inline UIColor *MZRGBA(CGFloat r, CGFloat g, CGFloat b, CGFloat a) {
    return [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:a];
}

@implementation MZTheme

+ (UIColor *)bgTop      { return MZRGBA(9, 12, 17, 1.0); }
+ (UIColor *)bgBottom   { return MZRGBA(19, 26, 36, 1.0); }
+ (UIColor *)card       { return MZRGBA(255, 255, 255, 0.045); }
+ (UIColor *)cardStroke { return MZRGBA(255, 255, 255, 0.09); }
+ (UIColor *)accent     { return MZRGBA(74, 227, 161, 1.0); }
+ (UIColor *)accentSoft { return MZRGBA(74, 227, 161, 0.16); }
+ (UIColor *)cyan       { return MZRGBA(90, 200, 250, 1.0); }
+ (UIColor *)danger     { return MZRGBA(255, 96, 106, 1.0); }
+ (UIColor *)textPrimary   { return MZRGBA(255, 255, 255, 0.95); }
+ (UIColor *)textSecondary { return MZRGBA(255, 255, 255, 0.58); }
+ (UIColor *)textFaint     { return MZRGBA(255, 255, 255, 0.32); }

+ (UIFont *)titleFont:(CGFloat)size  { return [UIFont systemFontOfSize:size weight:UIFontWeightBold]; }
+ (UIFont *)headerFont:(CGFloat)size { return [UIFont systemFontOfSize:size weight:UIFontWeightHeavy]; }
+ (UIFont *)bodyFont:(CGFloat)size   { return [UIFont systemFontOfSize:size weight:UIFontWeightMedium]; }
+ (UIFont *)monoFont:(CGFloat)size   { return [UIFont monospacedSystemFontOfSize:size weight:UIFontWeightSemibold]; }

+ (CAGradientLayer *)ambientGlowInRect:(CGRect)rect {
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = rect;
    g.type = kCAGradientLayerRadial;
    g.colors = @[(__bridge id)MZRGBA(74, 227, 161, 0.22).CGColor,
                 (__bridge id)MZRGBA(90, 200, 250, 0.10).CGColor,
                 (__bridge id)[UIColor clearColor].CGColor];
    g.locations = @[@0.0, @0.5, @1.0];
    g.startPoint = CGPointMake(0.5, 0.0);
    g.endPoint = CGPointMake(0.5, 1.0);
    return g;
}

+ (CAGradientLayer *)panelGradientInRect:(CGRect)rect {
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = rect;
    g.colors = @[(__bridge id)MZRGBA(16, 21, 29, 0.97).CGColor,
                 (__bridge id)MZRGBA(10, 13, 18, 0.97).CGColor];
    g.startPoint = CGPointMake(0.15, 0.0);
    g.endPoint = CGPointMake(0.85, 1.0);
    return g;
}

+ (CAGradientLayer *)accentButtonGradientInRect:(CGRect)rect {
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = rect;
    g.colors = @[(__bridge id)MZRGBA(74, 227, 161, 1.0).CGColor,
                 (__bridge id)MZRGBA(58, 199, 199, 1.0).CGColor];
    g.startPoint = CGPointMake(0.0, 0.5);
    g.endPoint = CGPointMake(1.0, 0.5);
    return g;
}

@end
