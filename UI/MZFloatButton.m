//
//  MZFloatButton.m
//

#import "MZFloatButton.h"
#import "MZTheme.h"
#import "MZConfig.h"

@interface MZFloatButton ()
@property (nonatomic, strong) UIView *glass;
@property (nonatomic, strong) UIImageView *icon;
@property (nonatomic, strong) CAGradientLayer *glow;
@property (nonatomic, assign) BOOL dragging;
@property (nonatomic, assign) CGPoint dragStart;
@property (nonatomic, assign) CGPoint startOrigin;
@end

@implementation MZFloatButton

static const CGFloat kSize = 52.0;

- (instancetype)init {
    self = [super initWithFrame:CGRectMake(0, 0, kSize, kSize)];
    if (!self) return nil;

    self.backgroundColor = [UIColor clearColor];

    _glass = [[UIView alloc] initWithFrame:self.bounds];
    _glass.backgroundColor = [UIColor colorWithWhite:0.06 alpha:0.88];
    _glass.layer.cornerRadius = kSize / 2.0;
    _glass.layer.borderWidth = 1.0;
    _glass.layer.borderColor = [[MZTheme accent] colorWithAlphaComponent:0.45].CGColor;
    _glass.layer.shadowColor = [UIColor blackColor].CGColor;
    _glass.layer.shadowOpacity = 0.45;
    _glass.layer.shadowRadius = 10.0;
    _glass.layer.shadowOffset = CGSizeMake(0, 4);
    _glass.userInteractionEnabled = NO;
    [self addSubview:_glass];

    _icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"gearshape.fill"]];
    _icon.tintColor = [MZTheme accent];
    _icon.contentMode = UIViewContentModeScaleAspectFit;
    _icon.frame = CGRectInset(self.bounds, 15, 15);
    _icon.userInteractionEnabled = NO;
    [self addSubview:_icon];

    _glow = [MZTheme ambientGlowInRect:CGRectInset(self.bounds, -14, -14)];
    _glow.cornerRadius = kSize / 2.0;
    [self.layer insertSublayer:_glow atIndex:0];

    [self restoreFromDefaults];

    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap)];
    [self addGestureRecognizer:tap];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
    [self addGestureRecognizer:pan];

    return self;
}

- (void)handleTap {
    UIImpactFeedbackGenerator *h = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [h impactOccurred];
    if (self.onTap) self.onTap();
}

- (void)handlePan:(UIPanGestureRecognizer *)pan {
    CGPoint p = [pan translationInView:self.superview];

    switch (pan.state) {
        case UIGestureRecognizerStateBegan:
            self.dragging = YES;
            self.dragStart = p;
            self.startOrigin = self.frame.origin;
            break;
        case UIGestureRecognizerStateChanged: {
            CGPoint origin = CGPointMake(self.startOrigin.x + p.x, self.startOrigin.y + p.y);
            self.frame = CGRectMake(origin.x, origin.y, kSize, kSize);
            break;
        }
        case UIGestureRecognizerStateEnded:
        case UIGestureRecognizerStateCancelled: {
            self.dragging = NO;
            [self snapToEdge];
            [self savePosition];
            break;
        }
        default:
            break;
    }
}

- (void)snapToEdge {
    if (!self.superview) return;
    CGRect bounds = self.superview.bounds;
    CGFloat margin = 10.0;
    CGFloat x = self.frame.origin.x;
    CGFloat y = self.frame.origin.y;

    x = MIN(MAX(x, margin), CGRectGetWidth(bounds) - kSize - margin);
    y = MIN(MAX(y, 64.0), CGRectGetHeight(bounds) - kSize - 40.0);

    // bám mép gần nhất
    CGFloat centerX = x + kSize / 2.0;
    x = (centerX < CGRectGetMidX(bounds)) ? margin : CGRectGetWidth(bounds) - kSize - margin;

    [UIView animateWithDuration:0.25
                          delay:0
         usingSpringWithDamping:0.85
          initialSpringVelocity:0.5
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.frame = CGRectMake(x, y, kSize, kSize);
    } completion:nil];
}

- (void)savePosition {
    CGFloat x = self.frame.origin.x / MAX(1.0, CGRectGetWidth(self.superview.bounds));
    CGFloat y = self.frame.origin.y / MAX(1.0, CGRectGetHeight(self.superview.bounds));
    [[MZConfig shared] setFloat:x forKey:@"FloatingMenuBtnX"];
    [[MZConfig shared] setFloat:y forKey:@"FloatingMenuBtnY"];
}

- (void)restoreFromDefaults {
    if (!self.superview) return;

    CGFloat rx = [[MZConfig shared] floatForKey:@"FloatingMenuBtnX" fallback:-1.0];
    CGFloat ry = [[MZConfig shared] floatForKey:@"FloatingMenuBtnY" fallback:0.36];

    CGRect b = self.superview.bounds;
    CGFloat x = (rx < 0) ? 10.0 : rx * CGRectGetWidth(b);
    CGFloat y = (ry < 0) ? 0.36 * CGRectGetHeight(b) : ry * CGRectGetHeight(b);

    x = MIN(MAX(x, 10.0), CGRectGetWidth(b) - kSize - 10.0);
    y = MIN(MAX(y, 64.0), CGRectGetHeight(b) - kSize - 40.0);

    self.frame = CGRectMake(x, y, kSize, kSize);
}

- (void)didMoveToSuperview {
    [super didMoveToSuperview];
    [self restoreFromDefaults];
}

- (void)show {
    self.hidden = NO;
    self.alpha = 0.0;
    [UIView animateWithDuration:0.2 animations:^{ self.alpha = 1.0; }];
}

- (void)hide {
    [UIView animateWithDuration:0.15 animations:^{ self.alpha = 0.0; } completion:^(BOOL f) {
        self.hidden = YES;
    }];
}

@end
