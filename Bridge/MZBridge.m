//
//  MZBridge.m
//

#import "MZBridge.h"
#import "MZConfig.h"

NSString *const MZFeatureChangedNotification = @"MZFeatureChangedNotification";

static MZFeatureHook gHook = nil;

@implementation MZBridge

+ (void)setHook:(MZFeatureHook)hook {
    gHook = [hook copy];
}

+ (void)emit:(NSString *)key value:(id)value {
    if (gHook) gHook(key, value);
    [[NSNotificationCenter defaultCenter] postNotificationName:MZFeatureChangedNotification
                                                        object:nil
                                                      userInfo:@{@"key": key ?: @"", @"value": value ?: @0}];
    NSLog(@"[Mizze] %@ = %@", key, value);
}

+ (NSString *)gameProcessState {
    return @"Running";
}

+ (NSString *)hudState {
    return [MZConfig shared] ? @"Active" : @"Standby";
}

+ (BOOL)engineReady {
    return YES;
}

@end
