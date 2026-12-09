//
//  MZSliderRow.m
//

#import "MZSliderRow.h"
#import "MZTheme.h"
#import "MZConfig.h"

@interface MZSliderRow ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *valueLabel;
@property (nonatomic, strong) UISlider *slider;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *format;
@end

@implementation MZSliderRow

- (instancetype)initWithTitle:(NSString *)title
                          key:(NSString *)key
                          min:(CGFloat)min
                          max:(CGFloat)max
                       format:(NSString *)format
                     fallback:(CGFloat)fallback {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    self.key = key;
    self.format = format ?: @"%.0f";

    self.backgroundColor = [MZTheme card];
    self.layer.cornerRadius = 13.0;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [MZTheme cardStroke].CGColor;

    _titleLabel = [UILabel new];
    _titleLabel.text = title;
    _titleLabel.font = [MZTheme bodyFont:13.0];
    _titleLabel.textColor = [MZTheme textSecondary];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_titleLabel];

    _valueLabel = [UILabel new];
    _valueLabel.font = [MZTheme monoFont:12.0];
    _valueLabel.textColor = [MZTheme accent];
    _valueLabel.textAlignment = NSTextAlignmentRight;
    _valueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_valueLabel];

    _slider = [UISlider new];
    _slider.minimumValue = min;
    _slider.maximumValue = max;
    _slider.minimumTrackTintColor = [MZTheme accent];
    _slider.maximumTrackTintColor = [UIColor colorWithWhite:1.0 alpha:0.12];
    _slider.translatesAutoresizingMaskIntoConstraints = NO;
    [_slider addTarget:self action:@selector(valueChanged) forControlEvents:UIControlEventValueChanged];
    [self addSubview:_slider];

    [NSLayoutConstraint activateConstraints:@[
        [_titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14.0],
        [_titleLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:11.0],

        [_valueLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-14.0],
        [_valueLabel.centerYAnchor constraintEqualToAnchor:_titleLabel.centerYAnchor],
        [_valueLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:_titleLabel.trailingAnchor constant:8.0],

        [_slider.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:12.0],
        [_slider.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-12.0],
        [_slider.topAnchor constraintEqualToAnchor:_titleLabel.bottomAnchor constant:2.0],
        [_slider.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-6.0],
    ]];

    CGFloat saved = [[MZConfig shared] floatForKey:key fallback:fallback];
    _slider.value = saved;
    [self updateValueLabel];

    return self;
}

- (void)updateValueLabel {
    if ([self.format containsString:@"m"] && ![self.format containsString:@"%%"]) {
        self.valueLabel.text = [NSString stringWithFormat:self.format, (int)lroundf(self.slider.value)];
    } else if ([self.format containsString:@"%%"]) {
        self.valueLabel.text = [NSString stringWithFormat:self.format, (double)self.slider.value];
    } else {
        self.valueLabel.text = [NSString stringWithFormat:self.format, (double)self.slider.value];
    }
}

- (void)valueChanged {
    [self updateValueLabel];
    [[MZConfig shared] setFloat:self.slider.value forKey:self.key];
    if (self.onChange) self.onChange(self.slider.value);
}

@end
