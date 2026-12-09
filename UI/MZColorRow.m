//
//  MZColorRow.m
//

#import "MZColorRow.h"
#import "MZTheme.h"
#import "MZConfig.h"

@interface MZColorRow ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *swatch;
@property (nonatomic, strong) UIStackView *palette;
@property (nonatomic, strong) NSLayoutConstraint *paletteHeight;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, strong) UIColor *current;
@end

@implementation MZColorRow

- (instancetype)initWithTitle:(NSString *)title key:(NSString *)key fallback:(UIColor *)fallback {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    self.key = key;
    self.current = [[MZConfig shared] colorForKey:key fallback:fallback];

    self.backgroundColor = [MZTheme card];
    self.layer.cornerRadius = 13.0;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [MZTheme cardStroke].CGColor;
    self.clipsToBounds = YES;

    _titleLabel = [UILabel new];
    _titleLabel.text = title;
    _titleLabel.font = [MZTheme bodyFont:13.0];
    _titleLabel.textColor = [MZTheme textSecondary];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_titleLabel];

    _swatch = [UIButton buttonWithType:UIButtonTypeCustom];
    _swatch.backgroundColor = self.current;
    _swatch.layer.cornerRadius = 8.0;
    _swatch.layer.borderWidth = 1.0;
    _swatch.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
    _swatch.translatesAutoresizingMaskIntoConstraints = NO;
    [_swatch addTarget:self action:@selector(togglePalette) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_swatch];

    _palette = [[UIStackView alloc] init];
    _palette.axis = UILayoutConstraintAxisHorizontal;
    _palette.distribution = UIStackViewDistributionEqualSpacing;
    _palette.alignment = UIStackViewAlignmentCenter;
    _palette.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_palette];

    NSArray *colors = @[
        [UIColor colorWithRed:0.29 green:0.89 blue:0.63 alpha:1.0],   // mint
        [UIColor colorWithRed:0.35 green:0.78 blue:0.98 alpha:1.0],   // cyan
        [UIColor colorWithRed:1.00 green:0.85 blue:0.35 alpha:1.0],   // vàng
        [UIColor colorWithRed:1.00 green:0.42 blue:0.42 alpha:1.0],   // đỏ
        [UIColor colorWithRed:0.78 green:0.55 blue:1.00 alpha:1.0],   // tím
        [UIColor colorWithRed:1.00 green:1.00 blue:1.00 alpha:1.0],   // trắng
        [UIColor colorWithRed:1.00 green:0.55 blue:0.20 alpha:1.0],   // cam
        [UIColor colorWithRed:0.55 green:0.60 blue:0.68 alpha:1.0],   // xám
    ];

    for (UIColor *c in colors) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.backgroundColor = c;
        b.layer.cornerRadius = 13.0;
        b.tag = [colors indexOfObject:c];
        b.translatesAutoresizingMaskIntoConstraints = NO;
        [b.widthAnchor constraintEqualToConstant:26.0].active = YES;
        [b.heightAnchor constraintEqualToConstant:26.0].active = YES;
        [b addTarget:self action:@selector(pickColor:) forControlEvents:UIControlEventTouchUpInside];
        [_palette addArrangedSubview:b];
    }

    _paletteHeight = [_palette.heightAnchor constraintEqualToConstant:0.0];

    [NSLayoutConstraint activateConstraints:@[
        [_titleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14.0],
        [_titleLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:12.0],
        [_titleLabel.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-12.0],

        [_swatch.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-12.0],
        [_swatch.centerYAnchor constraintEqualToAnchor:_titleLabel.centerYAnchor],
        [_swatch.widthAnchor constraintEqualToConstant:42.0],
        [_swatch.heightAnchor constraintEqualToConstant:26.0],

        [_palette.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14.0],
        [_palette.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-14.0],
        [_palette.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-12.0],
        _paletteHeight,
    ]];

    return self;
}

- (void)togglePalette {
    BOOL open = self.paletteHeight.constant > 0;
    self.paletteHeight.constant = open ? 0 : 34;
    [UIView animateWithDuration:0.24
                          delay:0
         usingSpringWithDamping:0.9
          initialSpringVelocity:0.4
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{ [self.superview layoutIfNeeded]; }
                     completion:nil];
}

- (void)pickColor:(UIButton *)sender {
    self.current = sender.backgroundColor;
    self.swatch.backgroundColor = self.current;
    [[MZConfig shared] setColor:self.current forKey:self.key];
    if (self.onChange) self.onChange(self.current);
    [self togglePalette];
}

@end
