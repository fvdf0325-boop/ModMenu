#import <UIKit/UIKit.h>

@interface ModMenuView : UIView
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) UIStackView *stackView;
@end

@implementation ModMenuView

- (instancetype)init {
    self = [super initWithFrame:CGRectMake(20, 100, 300, 500)];
    if (self) {
        self.layer.cornerRadius = 20;
        self.clipsToBounds = YES;
        self.layer.shadowColor = [UIColor blackColor].CGColor;
        self.layer.shadowOpacity = 0.4;
        self.layer.shadowOffset = CGSizeMake(0, 8);
        self.layer.shadowRadius = 16;
        [self setupBlur];
        [self setupUI];
        [self setupDrag];
    }
    return self;
}

- (void)setupBlur {
    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterialDark];
    self.blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
    self.blurView.frame = self.bounds;
    self.blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:self.blurView];
}

- (void)setupUI {
    UILabel *title = [[UILabel alloc] init];
    title.text = @"⚙ Mod Menu";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:20];
    title.textAlignment = NSTextAlignmentCenter;

    UIView *divider = [[UIView alloc] init];
    divider.backgroundColor = [UIColor colorWithWhite:1 alpha:0.15];
    [divider.heightAnchor constraintEqualToConstant:1].active = YES;

    self.stackView = [[UIStackView alloc] init];
    self.stackView.axis = UILayoutConstraintAxisVertical;
    self.stackView.spacing = 8;
    self.stackView.layoutMargins = UIEdgeInsetsMake(16, 16, 16, 16);
    self.stackView.layoutMarginsRelativeArrangement = YES;
    self.stackView.translatesAutoresizingMaskIntoConstraints = NO;

    [self.stackView addArrangedSubview:title];
    [self.stackView addArrangedSubview:divider];
    [self.stackView addArrangedSubview:[self makeToggle:@"구무기 노쿨"]];
    [self.stackView addArrangedSubview:[self makeToggle:@"디트"]];
    [self.stackView addArrangedSubview:[self makeToggle:@"무한가스"]];
    [self.stackView addArrangedSubview:[self makeToggle:@"원킬"]];
    [self.stackView addArrangedSubview:[self makeSlider:@"사거리" min:1 max:10]];
    [self.stackView addArrangedSubview:[self makeSlider:@"범위" min:1 max:5]];
    [self.stackView addArrangedSubview:[self makeCloseButton]];

    [self.blurView.contentView addSubview:self.stackView];
    [NSLayoutConstraint activateConstraints:@[
        [self.stackView.topAnchor constraintEqualToAnchor:self.blurView.contentView.topAnchor],
        [self.stackView.leadingAnchor constraintEqualToAnchor:self.blurView.contentView.leadingAnchor],
        [self.stackView.trailingAnchor constraintEqualToAnchor:self.blurView.contentView.trailingAnchor],
    ]];
}

- (UIView *)makeToggle:(NSString *)label {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = [UIColor colorWithWhite:1 alpha:0.07];
    card.layer.cornerRadius = 12;
    card.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *lbl = [[UILabel alloc] init];
    lbl.text = label;
    lbl.textColor = UIColor.whiteColor;
    lbl.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    lbl.translatesAutoresizingMaskIntoConstraints = NO;

    UISwitch *sw = [[UISwitch alloc] init];
    sw.onTintColor = [UIColor systemBlueColor];
    sw.translatesAutoresizingMaskIntoConstraints = NO;

    [card addSubview:lbl];
    [card addSubview:sw];
    [NSLayoutConstraint activateConstraints:@[
        [card.heightAnchor constraintEqualToConstant:50],
        [lbl.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [lbl.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
        [sw.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [sw.centerYAnchor constraintEqualToAnchor:card.centerYAnchor],
    ]];
    return card;
}

- (UIView *)makeSlider:(NSString *)label min:(float)min max:(float)max {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = [UIColor colorWithWhite:1 alpha:0.07];
    card.layer.cornerRadius = 12;

    UILabel *lbl = [[UILabel alloc] init];
    lbl.text = [NSString stringWithFormat:@"%@ : %.1f", label, min];
    lbl.textColor = UIColor.whiteColor;
    lbl.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    lbl.translatesAutoresizingMaskIntoConstraints = NO;
    lbl.tag = 100;

    UISlider *slider = [[UISlider alloc] init];
    slider.minimumValue = min;
    slider.maximumValue = max;
    slider.value = min;
    slider.tintColor = [UIColor systemBlueColor];
    slider.translatesAutoresizingMaskIntoConstraints = NO;
    [slider addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];

    [card addSubview:lbl];
    [card addSubview:slider];
    [NSLayoutConstraint activateConstraints:@[
        [card.heightAnchor constraintEqualToConstant:70],
        [lbl.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [lbl.topAnchor constraintEqualToAnchor:card.topAnchor constant:10],
        [lbl.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [slider.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [slider.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [slider.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-10],
    ]];
    return card;
}

- (void)sliderChanged:(UISlider *)slider {
    UIView *card = slider.superview;
    UILabel *lbl = [card viewWithTag:100];
    NSString *base = [lbl.text componentsSeparatedByString:@" :"].firstObject;
    lbl.text = [NSString stringWithFormat:@"%@ : %.1f", base, slider.value];
}

- (UIView *)makeCloseButton {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"닫기" forState:UIControlStateNormal];
    btn.backgroundColor = [UIColor systemBlueColor];
    btn.tintColor = UIColor.whiteColor;
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    btn.layer.cornerRadius = 12;
    [btn addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside];
    [btn.heightAnchor constraintEqualToConstant:44].active = YES;
    return btn;
}

- (void)closeMenu {
    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 0;
        self.transform = CGAffineTransformMake(0.92, 0.0, 0.0, 0.92, 0.0, 0.0);
    } completion:^(BOOL done) {
        [self removeFromSuperview];
    }];
}

- (void)setupDrag {
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleDrag:)];
    [self addGestureRecognizer:pan];
}

- (void)handleDrag:(UIPanGestureRecognizer *)pan {
    CGPoint delta = [pan translationInView:self.superview];
    self.center = CGPointMake(self.center.x + delta.x, self.center.y + delta.y);
    [pan setTranslation:CGPointMake(0, 0) inView:self.superview];
}

@end

extern "C" void ShowModMenu(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                window = ((UIWindowScene *)scene).windows.firstObject;
                break;
            }
        }
        if (!window) {
    UIApplication *app = [UIApplication sharedApplication];

    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in app.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                window = windowScene.windows.firstObject;
                if (window) break;
            }
        }
    }
}

        ModMenuView *menu = [[ModMenuView alloc] init];
        menu.alpha = 0;
        menu.transform = CGAffineTransformMake(0.88, 0.0, 0.0, 0.88, 0.0, 0.0);
        [window addSubview:menu];
        [UIView animateWithDuration:0.3
                              delay:0
             usingSpringWithDamping:0.75
              initialSpringVelocity:0.5
                            options:0
                         animations:^{
            menu.alpha = 1;
            menu.transform = CGAffineTransformMake(1.0, 0.0, 0.0, 1.0, 0.0, 0.0);
        } completion:nil];
    });
}

// ── 플로팅 버튼 ───────────────────────────────────────
@interface FloatingButton : UIButton
@end

@implementation FloatingButton

+ (void)show {
    UIWindow *window = nil;
    UIApplication *app = UIApplication.sharedApplication;

    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in app.connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;

            UIWindowScene *windowScene = (UIWindowScene *)scene;

            for (UIWindow *w in windowScene.windows) {
                if (w.isKeyWindow) {
                    window = w;
                    break;
                }
            }

            if (window) break;
        }
    }

    if (!window) return;

    for (UIView *v in window.subviews) {
        if ([v isKindOfClass:[FloatingButton class]]) {
            return;
        }
    }

    FloatingButton *btn = [FloatingButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(20, 120, 56, 56);
    btn.backgroundColor = [UIColor systemBlueColor];
    btn.layer.cornerRadius = 28;
    btn.layer.shadowColor = UIColor.blackColor.CGColor;
    btn.layer.shadowOpacity = 0.4;
    btn.layer.shadowOffset = CGSizeMake(0, 4);
    btn.layer.shadowRadius = 8;
    btn.alpha = 0.85;

    [btn setTitle:@"⚙" forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:24];

    [btn addTarget:btn
            action:@selector(tapped)
  forControlEvents:UIControlEventTouchUpInside];

    UIPanGestureRecognizer *pan =
        [[UIPanGestureRecognizer alloc] initWithTarget:btn
                                                action:@selector(dragged:)];
    [btn addGestureRecognizer:pan];

    [window addSubview:btn];
}

- (void)tapped {
    ShowModMenu();
}

- (void)dragged:(UIPanGestureRecognizer *)pan {
    CGPoint delta = [pan translationInView:self.superview];
    self.center = CGPointMake(self.center.x + delta.x,
                              self.center.y + delta.y);
    [pan setTranslation:CGPointZero inView:self.superview];
}

@end

__attribute__((constructor))
static void AutoInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        [FloatingButton show];
    });
}
