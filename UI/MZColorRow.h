//
//  MZColorRow.h
//  Dòng chọn màu (BoxColor / LineColor / SkeletonColor / FovColor).
//

#import <UIKit/UIKit.h>

@interface MZColorRow : UIView

- (instancetype)initWithTitle:(NSString *)title
                          key:(NSString *)key
                     fallback:(UIColor *)fallback;

@property (nonatomic, copy) void (^onChange)(UIColor *color);

@end
