//
//  MZSwitchRow.m
//

#import "MZSwitchRow.h"
#import "MZTheme.h"
#import "MZConfig.h"

@interface MZSwitchRow ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subLabel;
@property (nonatomic, strong) UISwitch *toggle;
@end

@implementation MZSwitchRow

- (instancetype)initWithTitle:(NSString *)title
                     subtitle:(NSString *)subtitle
                          key:(NSString *)key
                       accent:(UIColor *)accent {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    self.configKey = key;
    self.backgroundColor = [MZTheme card];
    self.layer.cornerRadius = 13.0;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [MZTheme cardStroke].CGColor;

    _titleLabel = [UILabel new];
    _titleLabel.text = title;
    _titleLabel.font = [MZTheme bodyFont:14.0];
    _titleLabel.textColor = [MZTheme textPrimary];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_titleLabel];

    _toggle = [UISwitch new];
    _toggle.onTintColor = accent ?: [MZTheme accent];
    _toggle.transform = CGAffineTransformMakeScale(0.78, 0.78);
    _toggle.translatesAutoresizingMaskIntoConstraints = NO;
    [_toggle addTarget:self action:@selector(changed) forControlEvents:UIControlEventValueChanged];
    [self addSubview:_toggle];

    if (subtitle.length) {
        _subLabel = [UILabel new];
        _subLabel.text = subtitle;
        _subLabel.font = [MZTheme bodyFont:11.0];
        _subLabel.textColor = [MZTheme textFaint];
        _subLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_subLabel];
    }

    [NSLayoutConstraint activateConstraints:@[
        [_titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14.0],
        [_titleLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:subtitle.length ? 9.0 : 12.0],
        [_toggle.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10.0],
        [_toggle.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_toggle.leadingAnchor constant:-8.0],
    ]];

    if (_subLabel) {
        [NSLayoutConstraint activateConstraints:@[
            [_subLabel.leadingAnchor constraintEqualToAnchor:_titleLabel.leadingAnchor],
            [_subLabel.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:2.0],
            [_subLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-9.0],
        ]];
    } else {
        [NSLayoutConstraint activateConstraints:@[
            [_titleLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-12.0],
        ]];
    }

    BOOL on = [[MZConfig shared] boolForKey:key fallback:[self defaultOnForKey:key]];
    _toggle.on = on;
    [self refreshTitleColor];

    return self;
}

- (BOOL)defaultOnForKey:(NSString *)key {
    // mặc định bật cho vài key hiển thị (giống bản gốc)
    static NSSet *on;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        on = [NSSet setWithArray:@[@"AimEnabled", @"ESPEnabled", @"Box", @"Health", @"EnemyCount"]];
    });
    return [on containsObject:key];
}

- (void)changed {
    [[MZConfig shared] setBool:self.toggle.on forKey:self.configKey];
    [self refreshTitleColor];
    if (self.onChange) self.onChange(self.toggle.on);
    UIImpactFeedbackGenerator *h = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [h impactOccurred];
}

- (void)refreshTitleColor {
    self.titleLabel.textColor = self.toggle.on ? [MZTheme textPrimary] : [MZTheme textSecondary];
    self.layer.borderColor = (self.toggle.on ? [[MZTheme accent] colorWithAlphaComponent:0.30]
                                             : [MZTheme cardStroke]).CGColor;
}

- (BOOL)isOn { return self.toggle.isOn; }

- (void)setOn:(BOOL)on animated:(BOOL)animated {
    [self.toggle setOn:on animated:animated];
    [self changed];
}

@end
