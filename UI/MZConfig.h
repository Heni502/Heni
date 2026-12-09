//
//  MZConfig.h
//  Lưu trạng thái bằng NSUserDefaults, dùng đúng key như bản gốc
//  (AimEnabled, ESPEnabled, Box, Line, Fly...) để prefs cũ vẫn đọc được.
//

#import <UIKit/UIKit.h>

extern NSString *const MZConfigDidChangeNotification;

@interface MZConfig : NSObject

+ (instancetype)shared;

- (BOOL)boolForKey:(NSString *)key fallback:(BOOL)fallback;
- (void)setBool:(BOOL)value forKey:(NSString *)key;

- (CGFloat)floatForKey:(NSString *)key fallback:(CGFloat)fallback;
- (void)setFloat:(CGFloat)value forKey:(NSString *)key;

- (UIColor *)colorForKey:(NSString *)key fallback:(UIColor *)fallback;
- (void)setColor:(UIColor *)color forKey:(NSString *)key;

- (void)resetAll;

@end
