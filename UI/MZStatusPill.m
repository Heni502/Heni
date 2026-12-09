//
//  MZStatusPill.m
//

#import "MZStatusPill.h"
#import "MZTheme.h"

@interface MZStatusPill ()
@property (nonatomic, strong) UIView *dot;
@property (nonatomic, strong) UILabel *captionLabel;
@property (nonatomic, strong) UILabel *valueLabel;
@end

@implementation MZStatusPill

- (instancetype)initWithCaption:(NSString *)caption value:(NSString *)value dot:(UIColor *)dot {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    self.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.04];
    self.layer.cornerRadius = 11.0;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.07].CGColor;

    _dot = [UIView new];
    _dot.backgroundColor = dot;
    _dot.layer.cornerRadius = 3.0;
    _dot.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_dot];

    _captionLabel = [UILabel new];
    _captionLabel.text = caption.uppercaseString;
    _captionLabel.font = [MZTheme bodyFont:8.5];
    _captionLabel.textColor = [MZTheme textFaint];
    _captionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_captionLabel];

    _valueLabel = [UILabel new];
    _valueLabel.text = value;
    _valueLabel.font = [MZTheme bodyFont:12.0];
    _valueLabel.textColor = [MZTheme textPrimary];
    _valueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_valueLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_dot.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:10.0],
        [_dot.topAnchor constraintEqualToAnchor:self.topAnchor constant:13.0],
        [_dot.widthAnchor constraintEqualToConstant:6.0],
        [_dot.heightAnchor constraintEqualToConstant:6.0],

        [_captionLabel.leadingAnchor constraintEqualToAnchor:_dot.trailingAnchor constant:6.0],
        [_captionLabel.centerYAnchor constraintEqualToAnchor:_dot.centerYAnchor],
        [_captionLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-8.0],

        [_valueLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:10.0],
        [_valueLabel.topAnchor constraintEqualToAnchor:_captionLabel.bottomAnchor constant:3.0],
        [_valueLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-9.0],
        [_valueLabel.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor constant:-10.0],
    ]];

    return self;
}

- (void)setValue:(NSString *)value color:(UIColor *)color {
    _value = [value copy];
    self.valueLabel.text = value;
    if (color) self.dot.backgroundColor = color;
}

@end
