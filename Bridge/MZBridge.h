//
//  MZBridge.h
//  Cầu nối giữa UI và phần logic (aim / esp / hook kernel...).
//
//  UI chỉ báo "key này vừa đổi giá trị", còn bật/tắt thật thì bạn nối vào
//  -[MZBridge hook] hoặc nghe MZFeatureChangedNotification.
//

#import <UIKit/UIKit.h>

extern NSString *const MZFeatureChangedNotification;

typedef void (^MZFeatureHook)(NSString *key, id value);

@interface MZBridge : NSObject

+ (void)setHook:(MZFeatureHook)hook;
+ (void)emit:(NSString *)key value:(id)value;

// trạng thái cho header
+ (NSString *)gameProcessState;     // Running / Stopped
+ (NSString *)hudState;             // Active / Standby
+ (BOOL)engineReady;

@end
