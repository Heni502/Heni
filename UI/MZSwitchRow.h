//
//  MZSwitchRow.h
//  Một dòng bật/tắt trong menu.
//

#import <UIKit/UIKit.h>

@interface MZSwitchRow : UIView

@property (nonatomic, copy) NSString *configKey;
@property (nonatomic, copy) void (^onChange)(BOOL on);

- (instancetype)initWithTitle:(NSString *)title
                     subtitle:(NSString *)subtitle
                        key:(NSString *)key
                     accent:(UIColor *)accent;

- (BOOL)isOn;
- (void)setOn:(BOOL)on animated:(BOOL)animated;

@end
