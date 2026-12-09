//
//  MZOverlayHUD.m
//

#import "MZOverlayHUD.h"
#import "MZTheme.h"
#import "MZConfig.h"

@interface MZOverlayHUD ()
@property (nonatomic, strong) UIView *dot;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *valueLabel;
@end

@implementation MZOverlayHUD

- (instancetype)init {
    self = [super initWithFrame:CGRectMake(0, 0, 168, 40)];
    if (!self) return nil;

    self.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.55];
    self.layer.cornerRadius = 20.0;
    self.layer.borderWidth = 1.0;
    self.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.10].CGColor;

    _dot = [UIView new];
    _dot.backgroundColor = [MZTheme accent];
    _dot.layer.cornerRadius = 3.5;
    _dot.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_dot];

    _statusLabel = [UILabel new];
    _statusLabel.text = @"Running";
    _statusLabel.font = [MZTheme bodyFont:11.0];
    _statusLabel.textColor = [MZTheme textPrimary];
    _statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_statusLabel];

    _valueLabel = [UILabel new];
    _valueLabel.text = @"0 địch";
    _valueLabel.font = [MZTheme monoFont:10.5];
    _valueLabel.textColor = [MZTheme accent];
    _valueLabel.textAlignment = NSTextAlignmentRight;
    _valueLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_valueLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_dot.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14.0],
        [_dot.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_dot.widthAnchor constraintEqualToConstant:7.0],
        [_dot.heightAnchor constraintEqualToConstant:7.0],

        [_statusLabel.leadingAnchor constraintEqualToAnchor:_dot.trailingAnchor constant:7.0],
        [_statusLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],

        [_valueLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-14.0],
        [_valueLabel.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_valueLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:_statusLabel.trailingAnchor constant:8.0],
    ]];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
    [self addGestureRecognizer:pan];

    return self;
}

- (void)pan:(UIPanGestureRecognizer *)g {
    CGPoint d = [g translationInView:self.superview];
    CGPoint o = self.frame.origin;
    if (g.state == UIGestureRecognizerStateChanged) {
        self.frame = CGRectMake(o.x + d.x, o.y + d.y, CGRectGetWidth(self.frame), CGRectGetHeight(self.frame));
        [g setTranslation:CGPointZero inView:self.superview];
    } else if (g.state == UIGestureRecognizerStateEnded) {
        CGRect b = self.superview.bounds;
        CGFloat x = MIN(MAX(self.frame.origin.x, 8.0), CGRectGetWidth(b) - CGRectGetWidth(self.frame) - 8.0);
        CGFloat y = MIN(MAX(self.frame.origin.y, 50.0), CGRectGetHeight(b) - CGRectGetHeight(self.frame) - 30.0);
        [UIView animateWithDuration:0.2 animations:^{
            self.frame = CGRectMake(x, y, CGRectGetWidth(self.frame), CGRectGetHeight(self.frame));
        }];
    }
}

- (void)setEnemyCount:(NSInteger)count distance:(CGFloat)meters {
    self.valueLabel.text = [NSString stringWithFormat:@"%ld địch · %.0f m", (long)count, meters];
}

- (void)setFPS:(CGFloat)fps memory:(CGFloat)mb {
    self.statusLabel.text = [NSString stringWithFormat:@"%.0f fps · %.0f MB", fps, mb];
}

- (void)setRunning:(BOOL)running {
    self.dot.backgroundColor = running ? [MZTheme accent] : [MZTheme danger];
    self.statusLabel.text = running ? @"Running" : @"Standby";
}

@end
