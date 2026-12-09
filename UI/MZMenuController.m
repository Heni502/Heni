//
//  MZMenuController.m
//

#import "MZMenuController.h"
#import "MZTheme.h"
#import "MZConfig.h"
#import "MZSwitchRow.h"
#import "MZSliderRow.h"
#import "MZColorRow.h"
#import "MZStatusPill.h"
#import "MZBridge.h"

@interface MZMenuController ()

@property (nonatomic, strong) UIView *dim;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) CAGradientLayer *panelGradient;
@property (nonatomic, strong) CAGradientLayer *ambient;

@property (nonatomic, strong) UIButton *closeButton;
@property (nonatomic, strong) UILabel *brandLabel;
@property (nonatomic, strong) UILabel *buildLabel;

@property (nonatomic, strong) MZStatusPill *gamePill;
@property (nonatomic, strong) MZStatusPill *hudPill;

@property (nonatomic, strong) UIView *tabBar;
@property (nonatomic, strong) NSMutableArray<UIButton *> *tabButtons;
@property (nonatomic, strong) UIView *tabIndicator;

@property (nonatomic, strong) UIScrollView *scroll;
@property (nonatomic, strong) UIStackView *content;

@property (nonatomic, strong) UIButton *actionButton;
@property (nonatomic, strong) CAGradientLayer *actionGradient;
@property (nonatomic, strong) UILabel *actionLabel;

@property (nonatomic, assign) NSInteger selectedTab;
@property (nonatomic, assign) BOOL hudRunning;
@property (nonatomic, assign) BOOL shown;

@end

@implementation MZMenuController

static const CGFloat kPanelMaxWidth  = 358.0;
static const CGFloat kPanelMaxHeight = 648.0;
static const CGFloat kPanelRadius    = 26.0;

- (instancetype)init {
    self = [super initWithNibName:nil bundle:nil];
    if (!self) return nil;
    self.modalPresentationStyle = UIModalPresentationOverFullScreen;
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];

    [self setupDim];
    [self setupPanel];
    [self setupHeader];
    [self setupTabs];
    [self setupScroll];
    [self setupFooter];
    [self buildContentForTab:0];

    self.hudRunning = YES;
    self.view.alpha = 0.0;
    self.shown = NO;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    CGRect bounds = self.view.bounds;
    CGFloat width = MIN(kPanelMaxWidth, CGRectGetWidth(bounds) - 24.0);
    CGFloat height = MIN(kPanelMaxHeight, CGRectGetHeight(bounds) - 130.0);

    self.panelGradient.frame = CGRectMake(0, 0, width, height);
    self.panel.frame = CGRectMake((CGRectGetWidth(bounds) - width) / 2.0,
                                  (CGRectGetHeight(bounds) - height) / 2.0,
                                  width, height);
    self.ambient.frame = CGRectInset(self.panel.frame, -70, -60);

    [self.panel layoutIfNeeded];
    [self layoutTabs];
}

#pragma mark - Nền mờ + panel

- (void)setupDim {
    _dim = [[UIView alloc] initWithFrame:self.view.bounds];
    _dim.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.42];
    _dim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissTapped)];
    [_dim addGestureRecognizer:tap];
    [self.view addSubview:_dim];
}

- (void)setupPanel {
    _ambient = [MZTheme ambientGlowInRect:CGRectZero];
    _ambient.opacity = 0.9;
    [self.view.layer addSublayer:_ambient];

    _panel = [[UIView alloc] initWithFrame:CGRectZero];
    _panel.layer.cornerRadius = kPanelRadius;
    _panel.layer.masksToBounds = YES;
    _panel.layer.borderWidth = 1.0;
    _panel.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.10].CGColor;
    [self.view addSubview:_panel];

    _panelGradient = [MZTheme panelGradientInRect:CGRectZero];
    [_panel.layer addSublayer:_panelGradient];
}

#pragma mark - Header

- (void)setupHeader {
    UIView *dot = [UIView new];
    dot.backgroundColor = [MZTheme accent];
    dot.layer.cornerRadius = 4.0;
    dot.translatesAutoresizingMaskIntoConstraints = NO;
    [_panel addSubview:dot];

    _brandLabel = [UILabel new];
    _brandLabel.text = @"MIZZE";
    _brandLabel.font = [MZTheme headerFont:17.0];
    _brandLabel.textColor = [MZTheme textPrimary];
    _brandLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_panel addSubview:_brandLabel];

    _buildLabel = [UILabel new];
    _buildLabel.text = @"Free Fire VN · Build 1.134.1";
    _buildLabel.font = [MZTheme bodyFont:10.5];
    _buildLabel.textColor = [MZTheme textFaint];
    _buildLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_panel addSubview:_buildLabel];

    _closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [_closeButton setImage:[UIImage systemImageNamed:@"xmark"] forState:UIControlStateNormal];
    _closeButton.tintColor = [MZTheme textSecondary];
    _closeButton.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.06];
    _closeButton.layer.cornerRadius = 14.0;
    _closeButton.translatesAutoresizingMaskIntoConstraints = NO;
    [_closeButton addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];
    [_panel addSubview:_closeButton];

    _gamePill = [[MZStatusPill alloc] initWithCaption:@"Game process" value:@"Running" dot:[MZTheme accent]];
    _gamePill.translatesAutoresizingMaskIntoConstraints = NO;
    [_panel addSubview:_gamePill];

    _hudPill = [[MZStatusPill alloc] initWithCaption:@"HUD overlay" value:@"Active" dot:[MZTheme cyan]];
    _hudPill.translatesAutoresizingMaskIntoConstraints = NO;
    [_panel addSubview:_hudPill];

    [NSLayoutConstraint activateConstraints:@[
        [dot.leadingAnchor constraintEqualToAnchor:_panel.leadingAnchor constant:20.0],
        [dot.topAnchor constraintEqualToAnchor:_panel.topAnchor constant:24.0],
        [dot.widthAnchor constraintEqualToConstant:8.0],
        [dot.heightAnchor constraintEqualToConstant:8.0],

        [_brandLabel.leadingAnchor constraintEqualToAnchor:dot.trailingAnchor constant:8.0],
        [_brandLabel.centerYAnchor constraintEqualToAnchor:dot.centerYAnchor],

        [_buildLabel.leadingAnchor constraintEqualToAnchor:_brandLabel.leadingAnchor],
        [_buildLabel.topAnchor constraintEqualToAnchor:_brandLabel.bottomAnchor constant:1.0],

        [_closeButton.trailingAnchor constraintEqualToAnchor:_panel.trailingAnchor constant:-18.0],
        [_closeButton.topAnchor constraintEqualToAnchor:_panel.topAnchor constant:20.0],
        [_closeButton.widthAnchor constraintEqualToConstant:28.0],
        [_closeButton.heightAnchor constraintEqualToConstant:28.0],

        [_gamePill.leadingAnchor constraintEqualToAnchor:_panel.leadingAnchor constant:18.0],
        [_gamePill.topAnchor constraintEqualToAnchor:_buildLabel.bottomAnchor constant:14.0],
        [_gamePill.heightAnchor constraintEqualToConstant:46.0],

        [_hudPill.leadingAnchor constraintEqualToAnchor:_gamePill.trailingAnchor constant:8.0],
        [_hudPill.trailingAnchor constraintEqualToAnchor:_panel.trailingAnchor constant:-18.0],
        [_hudPill.topAnchor constraintEqualToAnchor:_gamePill.topAnchor],
        [_hudPill.heightAnchor constraintEqualToAnchor:_gamePill.heightAnchor],
        [_hudPill.widthAnchor constraintEqualToAnchor:_gamePill.widthAnchor],
    ]];
}

#pragma mark - Tabs

- (void)setupTabs {
    _tabBar = [UIView new];
    _tabBar.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.045];
    _tabBar.layer.cornerRadius = 12.0;
    _tabBar.translatesAutoresizingMaskIntoConstraints = NO;
    [_panel addSubview:_tabBar];

    _tabButtons = [NSMutableArray array];
    NSArray *titles = @[@"AIM", @"ESP", @"MISC"];

    for (NSInteger i = 0; i < titles.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        [b setTitle:titles[i] forState:UIControlStateNormal];
        [b setTitleColor:[MZTheme textSecondary] forState:UIControlStateNormal];
        b.titleLabel.font = [MZTheme titleFont:11.5];
        b.tag = i;
        [b addTarget:self action:@selector(tabTapped:) forControlEvents:UIControlEventTouchUpInside];
        [_tabBar addSubview:b];
        [_tabButtons addObject:b];
    }

    _tabIndicator = [UIView new];
    _tabIndicator.backgroundColor = [MZTheme accent];
    _tabIndicator.layer.cornerRadius = 1.5;
    [_tabBar addSubview:_tabIndicator];

    [NSLayoutConstraint activateConstraints:@[
        [_tabBar.leadingAnchor constraintEqualToAnchor:_panel.leadingAnchor constant:18.0],
        [_tabBar.trailingAnchor constraintEqualToAnchor:_panel.trailingAnchor constant:-18.0],
        [_tabBar.topAnchor constraintEqualToAnchor:_gamePill.bottomAnchor constant:14.0],
        [_tabBar.heightAnchor constraintEqualToConstant:38.0],
    ]];

    [self selectTab:0 animated:NO];
}

- (void)layoutTabs {
    CGFloat w = CGRectGetWidth(self.tabBar.bounds) / MAX(1, self.tabButtons.count);
    CGFloat h = CGRectGetHeight(self.tabBar.bounds);

    [self.tabButtons enumerateObjectsUsingBlock:^(UIButton *b, NSUInteger i, BOOL *stop) {
        b.frame = CGRectMake(i * w, 0, w, h);
    }];

    CGFloat cx = self.selectedTab * w + w / 2.0;
    self.tabIndicator.frame = CGRectMake(cx - 13.0, h - 5.0, 26.0, 3.0);
}

- (void)tabTapped:(UIButton *)sender {
    if (sender.tag == self.selectedTab) return;
    [self selectTab:sender.tag animated:YES];
    [self buildContentForTab:sender.tag];
    UISelectionFeedbackGenerator *h = [UISelectionFeedbackGenerator new];
    [h selectionChanged];
}

- (void)selectTab:(NSInteger)tab animated:(BOOL)animated {
    self.selectedTab = tab;
    [self.tabButtons enumerateObjectsUsingBlock:^(UIButton *b, NSUInteger i, BOOL *stop) {
        [b setTitleColor:(i == tab ? [MZTheme textPrimary] : [MZTheme textSecondary])
                forState:UIControlStateNormal];
    }];

    CGFloat w = CGRectGetWidth(self.tabBar.bounds) / MAX(1, self.tabButtons.count);
    CGFloat h = CGRectGetHeight(self.tabBar.bounds);
    CGFloat cx = tab * w + w / 2.0;
    CGRect target = CGRectMake(cx - 13.0, h - 5.0, 26.0, 3.0);

    if (animated) {
        [UIView animateWithDuration:0.22 animations:^{ self.tabIndicator.frame = target; }];
    } else {
        self.tabIndicator.frame = target;
    }
}

#pragma mark - Scroll + content

- (void)setupScroll {
    _scroll = [UIScrollView new];
    _scroll.showsVerticalScrollIndicator = NO;
    _scroll.alwaysBounceVertical = YES;
    _scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [_panel addSubview:_scroll];

    _content = [UIStackView new];
    _content.axis = UILayoutConstraintAxisVertical;
    _content.spacing = 7.0;
    _content.translatesAutoresizingMaskIntoConstraints = NO;
    [_scroll addSubview:_content];

    UILayoutGuide *g = _scroll.contentLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [_scroll.leadingAnchor constraintEqualToAnchor:_panel.leadingAnchor constant:18.0],
        [_scroll.trailingAnchor constraintEqualToAnchor:_panel.trailingAnchor constant:-18.0],
        [_scroll.topAnchor constraintEqualToAnchor:_tabBar.bottomAnchor constant:12.0],

        [_content.leadingAnchor constraintEqualToAnchor:g.leadingAnchor],
        [_content.trailingAnchor constraintEqualToAnchor:g.trailingAnchor],
        [_content.topAnchor constraintEqualToAnchor:g.topAnchor],
        [_content.bottomAnchor constraintEqualToAnchor:g.bottomAnchor constant:-14.0],
        [_content.widthAnchor constraintEqualToAnchor:_scroll.widthAnchor],
    ]];
}

- (void)addSection:(NSString *)title top:(CGFloat)top {
    UIView *prev = self.content.arrangedSubviews.lastObject;
    if (prev) [self.content setCustomSpacing:top afterView:prev];

    UILabel *l = [UILabel new];
    l.text = title.uppercaseString;
    l.font = [MZTheme headerFont:9.5];
    l.textColor = [MZTheme textFaint];
    l.tag = 900;
    [self.content addArrangedSubview:l];
    [self.content setCustomSpacing:7.0 afterView:l];
}

- (void)addSwitch:(NSString *)title sub:(NSString *)sub key:(NSString *)key {
    MZSwitchRow *row = [[MZSwitchRow alloc] initWithTitle:title subtitle:sub key:key accent:[MZTheme accent]];
    row.onChange = ^(BOOL on) { [MZBridge emit:key value:@(on)]; };
    [self.content addArrangedSubview:row];
}

- (void)addSlider:(NSString *)title key:(NSString *)key min:(CGFloat)min max:(CGFloat)max
           format:(NSString *)format fallback:(CGFloat)fallback {
    MZSliderRow *row = [[MZSliderRow alloc] initWithTitle:title key:key min:min max:max
                                                   format:format fallback:fallback];
    row.onChange = ^(CGFloat v) { [MZBridge emit:key value:@(v)]; };
    [self.content addArrangedSubview:row];
}

- (void)addColor:(NSString *)title key:(NSString *)key fallback:(UIColor *)fallback {
    MZColorRow *row = [[MZColorRow alloc] initWithTitle:title key:key fallback:fallback];
    row.onChange = ^(UIColor *c) { [MZBridge emit:key value:c]; };
    [self.content addArrangedSubview:row];
}

- (void)buildContentForTab:(NSInteger)tab {
    for (UIView *v in [self.content.arrangedSubviews copy]) {
        [self.content removeArrangedSubview:v];
        [v removeFromSuperview];
    }

    self.content.spacing = 7.0;

    if (tab == 0) {
        [self addSection:@"Neural aim" top:2];
        [self addSwitch:@"Bật Aim" sub:@"Kích hoạt khi vào trận" key:@"AimEnabled"];
        [self addSwitch:@"NEURAL AIM" sub:@"Tự chọn mục tiêu trong FOV" key:@"ExplicitAimMenuV1"];
        [self addSlider:@"Tốc độ aim" key:@"AimSpeed" min:1 max:100 format:@"%.0f%%" fallback:45];
        [self addSwitch:@"Ưu tiên cổ" sub:nil key:@"AimNeck"];
        [self addSwitch:@"Kích hoạt khi bắn" sub:nil key:@"AimActivation"];

        [self addSection:@"Silent" top:14];
        [self addSwitch:@"Silent Aim" sub:nil key:@"SilentAim"];
        [self addSlider:@"Bán kính FOV" key:@"SilentFovSize" min:40 max:420 format:@"%.0f" fallback:170];
        [self addSlider:@"Tỷ lệ đầu" key:@"SilentHeadPercent" min:0 max:100 format:@"%.0f%%" fallback:62];
        [self addSlider:@"Aim lag" key:@"AimLag" min:0 max:200 format:@"%.0f ms" fallback:0];

        [self addSection:@"Tuỳ chọn" top:14];
        [self addSwitch:@"Aimbot Fire" sub:nil key:@"AimbotFire"];
        [self addSwitch:@"Aimbot Scope" sub:nil key:@"AimbotScope"];
        [self addSwitch:@"Hip fire luôn bật" sub:nil key:@"AimHipAlways"];
        [self addSwitch:@"Khoá mục tiêu (Aim Kill)" sub:nil key:@"AimKill"];
        [self addSwitch:@"Vẽ đường ngắm" sub:nil key:@"AimTargetLine"];
        [self addSwitch:@"Hiện vòng FOV" sub:nil key:@"ShowFov"];

    } else if (tab == 1) {
        [self addSection:@"Hologram ESP" top:2];
        [self addSwitch:@"Bật ESP" sub:@"Vẽ người chơi xuyên tường" key:@"ESPEnabled"];
        [self addSwitch:@"HOLOGRAM ESP" sub:nil key:@"ReferenceESPStyleV1"];
        [self addSwitch:@"Làm gọn ESP" sub:nil key:@"CleanESP"];
        [self addSlider:@"Tầm ESP" key:@"ESPMaxDistance" min:50 max:400 format:@"%d m" fallback:200];

        [self addSection:@"Thành phần" top:14];
        [self addSwitch:@"Khung" sub:nil key:@"Box"];
        [self addSwitch:@"Khung 3D" sub:nil key:@"Box3D"];
        [self addSwitch:@"Đường nối" sub:nil key:@"Line"];
        [self addSwitch:@"Tên" sub:nil key:@"Name"];
        [self addSwitch:@"Máu" sub:nil key:@"Health"];
        [self addSwitch:@"Khoảng cách" sub:nil key:@"Dis"];
        [self addSwitch:@"Skeleton" sub:nil key:@"Skeleton"];
        [self addSwitch:@"Đếm địch" sub:nil key:@"EnemyCount"];
        [self addSwitch:@"Chấm đầu" sub:nil key:@"HeadRedDot"];
        [self addSwitch:@"Trục XYZ" sub:nil key:@"XYZAxes"];

        [self addSection:@"Màu" top:14];
        [self addColor:@"Màu khung" key:@"BoxColor"
               fallback:[UIColor colorWithRed:0.29 green:0.89 blue:0.63 alpha:1.0]];
        [self addColor:@"Màu đường" key:@"LineColor"
               fallback:[UIColor colorWithRed:0.35 green:0.78 blue:0.98 alpha:1.0]];
        [self addColor:@"Màu skeleton" key:@"SkeletonColor"
               fallback:[UIColor colorWithRed:1.00 green:0.85 blue:0.35 alpha:1.0]];
        [self addColor:@"Màu FOV" key:@"FovColor"
               fallback:[UIColor colorWithRed:1.00 green:0.42 blue:0.42 alpha:1.0]];

    } else {
        [self addSection:@"Di chuyển" top:2];
        [self addSwitch:@"Ghost Mode" sub:@"Xuyên vật thể" key:@"GhostMode"];
        [self addSwitch:@"Bay" sub:nil key:@"Fly"];
        [self addSlider:@"Độ cao bay" key:@"FlyHeight" min:0 max:8 format:@"%.1f" fallback:2.0];
        [self addSlider:@"Tốc chạy" key:@"RunSpeed" min:1 max:5 format:@"%.2f" fallback:1.0];

        [self addSection:@"Chiến đấu" top:14];
        [self addSwitch:@"Bắn nhanh" sub:nil key:@"FastFire"];
        [self addSwitch:@"Không nạp đạn" sub:nil key:@"ShootNoReload"];
        [self addSwitch:@"Auto Fire" sub:nil key:@"AutoFire"];
        [self addSwitch:@"Visual Spin" sub:nil key:@"VisualSpin"];
        [self addSwitch:@"Fake Lag" sub:nil key:@"FakeLag"];

        [self addSection:@"Khác" top:14];
        [self addSwitch:@"Ẩn nút phụ" sub:@"Thu gọn bảng điều khiển nổi" key:@"HideFeatureButtons"];
        [self addSwitch:@"Nút Auto Fire nổi" sub:nil key:@"AutoFireFloating"];
        [self addSwitch:@"Nút Ghost nổi" sub:nil key:@"GhostModeFloating"];
        [self addSwitch:@"Nút Fly nổi" sub:nil key:@"FlyFloating"];
        [self addSwitch:@"Nút Fake Lag nổi" sub:nil key:@"FakeLagFloating"];
        [self addSwitch:@"Nút Speed nổi" sub:nil key:@"RunSpeedFloating"];
    }

    [self.scroll setContentOffset:CGPointZero animated:NO];
}

#pragma mark - Footer

- (void)setupFooter {
    _actionButton = [UIButton buttonWithType:UIButtonTypeCustom];
    _actionButton.layer.cornerRadius = 15.0;
    _actionButton.layer.masksToBounds = YES;
    _actionButton.translatesAutoresizingMaskIntoConstraints = NO;
    [_actionButton addTarget:self action:@selector(actionTapped) forControlEvents:UIControlEventTouchUpInside];
    [_panel addSubview:_actionButton];

    _actionLabel = [UILabel new];
    _actionLabel.text = @"STOP LEMONADE";
    _actionLabel.font = [MZTheme headerFont:13.0];
    _actionLabel.textColor = [UIColor colorWithRed:0.04 green:0.09 blue:0.07 alpha:1.0];
    _actionLabel.userInteractionEnabled = NO;
    _actionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    [_actionButton addSubview:_actionLabel];

    [NSLayoutConstraint activateConstraints:@[
        [_scroll.bottomAnchor constraintEqualToAnchor:_actionButton.topAnchor constant:-12.0],

        [_actionButton.leadingAnchor constraintEqualToAnchor:_panel.leadingAnchor constant:18.0],
        [_actionButton.trailingAnchor constraintEqualToAnchor:_panel.trailingAnchor constant:-18.0],
        [_actionButton.bottomAnchor constraintEqualToAnchor:_panel.bottomAnchor constant:-18.0],
        [_actionButton.heightAnchor constraintEqualToConstant:48.0],

        [_actionLabel.centerXAnchor constraintEqualToAnchor:_actionButton.centerXAnchor],
        [_actionLabel.centerYAnchor constraintEqualToAnchor:_actionButton.centerYAnchor],
    ]];
}

- (void)viewWillLayoutSubviews {
    [super viewWillLayoutSubviews];
    CGRect r = self.actionButton.bounds;
    if (CGRectGetWidth(r) > 0) {
        self.actionGradient.frame = r;
        if (!self.actionGradient.superlayer) {
            self.actionGradient = [MZTheme accentButtonGradientInRect:r];
            [self.actionButton.layer insertSublayer:self.actionGradient atIndex:0];
        }
    }
}

- (void)actionTapped {
    self.hudRunning = !self.hudRunning;
    self.actionLabel.text = self.hudRunning ? @"STOP LEMONADE" : @"START LEMONADE";
    self.hudPill.value = self.hudRunning ? @"Active" : @"Standby";
    if (self.onToggleHUD) self.onToggleHUD(self.hudRunning);
    UIImpactFeedbackGenerator *h = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy];
    [h impactOccurred];
}

#pragma mark - Hiện / ẩn

- (void)showMenu {
    if (self.shown) return;
    self.shown = YES;
    self.view.hidden = NO;
    self.panel.transform = CGAffineTransformMakeScale(0.92, 0.92);
    [UIView animateWithDuration:0.30
                          delay:0
         usingSpringWithDamping:0.86
          initialSpringVelocity:0.6
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.view.alpha = 1.0;
        self.panel.transform = CGAffineTransformIdentity;
    } completion:nil];

    self.gamePill.value = [MZBridge gameProcessState];
    self.hudPill.value = [MZBridge hudState];
}

- (void)hideMenu {
    if (!self.shown) return;
    self.shown = NO;
    [UIView animateWithDuration:0.18 animations:^{
        self.view.alpha = 0.0;
        self.panel.transform = CGAffineTransformMakeScale(0.96, 0.96);
    } completion:^(BOOL finished) {
        self.view.hidden = YES;
        self.panel.transform = CGAffineTransformIdentity;
    }];
}

- (BOOL)menuVisible { return self.shown; }

- (void)closeTapped {
    [self hideMenu];
    if (self.onClose) self.onClose();
}

- (void)dismissTapped {
    [self closeTapped];
}

@end
