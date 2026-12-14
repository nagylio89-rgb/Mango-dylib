#import <UIKit/UIKit.h>

@interface MangoWelcomeBanner : NSObject
+ (void)present;
+ (void)dismiss;
@end

static UIView *gMangoOverlay = nil;

@implementation MangoWelcomeBanner

+ (UIViewController *)topViewController {
    UIWindow *keyWindow = nil;

    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] &&
            scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) {
                    keyWindow = window;
                    break;
                }
            }
            if (!keyWindow && windowScene.windows.count > 0) {
                keyWindow = windowScene.windows.firstObject;
            }
            if (keyWindow) {
                break;
            }
        }
    }

    UIViewController *vc = keyWindow.rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }

    if ([vc isKindOfClass:[UINavigationController class]]) {
        vc = ((UINavigationController *)vc).visibleViewController ?: vc;
    } else if ([vc isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tab = (UITabBarController *)vc;
        vc = tab.selectedViewController ?: vc;
        if ([vc isKindOfClass:[UINavigationController class]]) {
            vc = ((UINavigationController *)vc).visibleViewController ?: vc;
        }
    }

    return vc;
}

+ (UIImage *)mangoBadgeImage {
    CGSize size = CGSizeMake(110.0, 110.0);
    UIGraphicsBeginImageContextWithOptions(size, NO, 0.0);

    // Mangó test
    UIBezierPath *body = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(28.0, 24.0, 54.0, 72.0)
                                                    cornerRadius:26.0];
    [[UIColor colorWithRed:1.0 green:0.62 blue:0.10 alpha:1.0] setFill];
    [body fill];
    body.lineWidth = 2.5;
    [[UIColor colorWithRed:0.45 green:0.18 blue:0.05 alpha:1.0] setStroke];
    [body stroke];

    // Zöld levél
    UIBezierPath *leaf = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(52.0, 8.0, 28.0, 14.0)];
    [[UIColor colorWithRed:0.22 green:0.74 blue:0.32 alpha:1.0] setFill];
    [leaf fill];

    // Bal és jobb szem
    [[UIColor colorWithRed:0.14 green:0.09 blue:0.07 alpha:1.0] setFill];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(41.0, 50.0, 10.0, 12.0)] fill];
    [[UIColor colorWithRed:0.14 green:0.09 blue:0.07 alpha:1.0] setFill];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(59.0, 50.0, 10.0, 12.0)] fill];

    // Szemcsillogás
    [[UIColor whiteColor] setFill];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(43.0, 52.0, 4.0, 4.0)] fill];
    [[UIColor whiteColor] setFill];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(61.0, 52.0, 4.0, 4.0)] fill];

    // Mosoly
    UIBezierPath *smile = [UIBezierPath bezierPath];
    [smile moveToPoint:CGPointMake(48.0, 68.0)];
    [smile addQuadCurveToPoint:CGPointMake(62.0, 68.0) controlPoint:CGPointMake(55.0, 76.0)];
    smile.lineWidth = 2.5;
    smile.lineCapStyle = kCGLineCapRound;
    [[UIColor colorWithRed:0.25 green:0.10 blue:0.05 alpha:1.0] setStroke];
    [smile stroke];

    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

+ (void)present {
    if (gMangoOverlay != nil) {
        return;
    }

    UIViewController *topVC = [self topViewController];
    if (!topVC || !topVC.view) {
        return;
    }

    UIView *host = topVC.view;
    UIView *overlay = [[UIView alloc] initWithFrame:host.bounds];
    overlay.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.35];
    overlay.alpha = 0.0;
    overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    CGFloat w = MIN(host.bounds.size.width - 36.0, 330.0);
    CGFloat h = 300.0;

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0.0, 0.0, w, h)];
    card.center = CGPointMake(CGRectGetMidX(host.bounds), CGRectGetMidY(host.bounds));
    card.backgroundColor = [UIColor colorWithRed:1.0 green:0.97 blue:0.91 alpha:1.0];
    card.layer.cornerRadius = 20.0;
    card.layer.borderWidth = 2.0;
    card.layer.borderColor = [UIColor colorWithRed:1.0 green:0.58 blue:0.10 alpha:1.0].CGColor;
    card.transform = CGAffineTransformMakeScale(0.92, 0.92);
    card.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin |
                            UIViewAutoresizingFlexibleRightMargin |
                            UIViewAutoresizingFlexibleTopMargin |
                            UIViewAutoresizingFlexibleBottomMargin;

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(w - 42.0, 8.0, 34.0, 34.0);
    [closeBtn setTitle:@"✕" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor darkGrayColor] forState:UIControlStateNormal];
    [closeBtn addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:closeBtn];

    UIImageView *iconView = [[UIImageView alloc] initWithFrame:CGRectMake((w - 110.0) / 2.0, 16.0, 110.0, 110.0)];
    iconView.image = [self mangoBadgeImage];
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    [card addSubview:iconView];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16.0, 132.0, w - 32.0, 32.0)];
    title.text = @"Welcome to Mango";
    title.font = [UIFont boldSystemFontOfSize:22.0];
    title.textAlignment = NSTextAlignmentCenter;
    title.textColor = [UIColor colorWithRed:0.15 green:0.10 blue:0.07 alpha:1.0];
    [card addSubview:title];

    UILabel *desc = [[UILabel alloc] initWithFrame:CGRectMake(20.0, 168.0, w - 40.0, 44.0)];
    desc.text = @"Mango v1.3.35 ready — sign & install apps.";
    desc.font = [UIFont systemFontOfSize:14.0];
    desc.textAlignment = NSTextAlignmentCenter;
    desc.numberOfLines = 2;
    desc.textColor = [UIColor colorWithRed:0.35 green:0.27 blue:0.20 alpha:1.0];
    [card addSubview:desc];

    UIButton *okBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    okBtn.frame = CGRectMake((w - 170.0) / 2.0, 230.0, 170.0, 42.0);
    okBtn.backgroundColor = [UIColor colorWithRed:1.0 green:0.55 blue:0.08 alpha:1.0];
    okBtn.layer.cornerRadius = 12.0;
    [okBtn setTitle:@"Get Started" forState:UIControlStateNormal];
    okBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15.0];
    [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [okBtn addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchUpInside];
    [card addSubview:okBtn];

    [overlay addSubview:card];
    [host addSubview:overlay];
    gMangoOverlay = overlay;

    [UIView animateWithDuration:0.22 animations:^{
        overlay.alpha = 1.0;
        card.transform = CGAffineTransformIdentity;
    }];
}

+ (void)dismiss {
    UIView *viewToRemove = gMangoOverlay;
    if (!viewToRemove) {
        return;
    }
    gMangoOverlay = nil;

    [UIView animateWithDuration:0.16 animations:^{
        viewToRemove.alpha = 0.0;
    } completion:^(BOOL finished) {
        [viewToRemove removeFromSuperview];
    }];
}

@end

__attribute__((constructor))
static void InitMangoWelcome(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [MangoWelcomeBanner present];
    });
}
