//
//  MZConfig.m
//

#import "MZConfig.h"

NSString *const MZConfigDidChangeNotification = @"MZConfigDidChangeNotification";

@implementation MZConfig

+ (instancetype)shared {
    static MZConfig *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [MZConfig new]; });
    return s;
}

- (NSUserDefaults *)defaults {
    return [NSUserDefaults standardUserDefaults];
}

- (void)notify:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:MZConfigDidChangeNotification
                                                        object:self
                                                      userInfo:@{@"key": key ?: @""}];
}

- (BOOL)boolForKey:(NSString *)key fallback:(BOOL)fallback {
    id v = [[self defaults] objectForKey:key];
    return v ? [[self defaults] boolForKey:key] : fallback;
}

- (void)setBool:(BOOL)value forKey:(NSString *)key {
    [[self defaults] setBool:value forKey:key];
    [self notify:key];
}

- (CGFloat)floatForKey:(NSString *)key fallback:(CGFloat)fallback {
    id v = [[self defaults] objectForKey:key];
    return v ? [[self defaults] floatForKey:key] : fallback;
}

- (void)setFloat:(CGFloat)value forKey:(NSString *)key {
    [[self defaults] setFloat:(float)value forKey:key];
    [self notify:key];
}

- (UIColor *)colorForKey:(NSString *)key fallback:(UIColor *)fallback {
    NSArray *arr = [[self defaults] arrayForKey:key];
    if (arr.count == 3) {
        return [UIColor colorWithRed:[arr[0] doubleValue]
                               green:[arr[1] doubleValue]
                                blue:[arr[2] doubleValue]
                               alpha:1.0];
    }
    return fallback;
}

- (void)setColor:(UIColor *)color forKey:(NSString *)key {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) {
        CGFloat w = 0;
        if ([color getWhite:&w alpha:&a]) { r = g = b = w; }
    }
    [[self defaults] setObject:@[@(r), @(g), @(b)] forKey:key];
    [self notify:key];
}

- (void)resetAll {
    NSDictionary *d = [[self defaults] dictionaryRepresentation];
    for (NSString *k in d.allKeys) {
        if ([k hasPrefix:@"Aim"] || [k hasPrefix:@"ESP"] || [k hasPrefix:@"Silent"] ||
            [k hasPrefix:@"Floating"] || [k hasPrefix:@"Box"] || [k hasPrefix:@"Fov"] ||
            [k hasPrefix:@"Line"] || [k hasPrefix:@"Skeleton"] || [k hasPrefix:@"Ghost"] ||
            [k hasPrefix:@"Fly"] || [k hasPrefix:@"RunSpeed"] || [k isEqualToString:@"FastFire"] ||
            [k isEqualToString:@"AutoFire"] || [k isEqualToString:@"ShootNoReload"] ||
            [k isEqualToString:@"VisualSpin"] || [k isEqualToString:@"FakeLag"]) {
            [[self defaults] removeObjectForKey:k];
        }
    }
    [self notify:@"*"];
}

@end
