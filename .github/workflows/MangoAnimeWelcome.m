#import <UIKit/UIKit.h>

@interface MangoAnimeCardController : NSObject
+ (void)showWelcomeCard;
+ (void)closeWelcomeCard:(id)sender;
@end

static UIView *gMangoBackdropView = nil;

@implementation MangoAnimeCardController

+ (UIViewController *)topActiveViewController {
    UIWindow *activeWindow = nil;

    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] &&
            scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) {
                    activeWindow = window;
                    break;
                }
            }
            if (!activeWindow && windowScene.windows.count > 0) {
                activeWindow = windowScene.windows.firstObject;
            }
            if (activeWindow) {
                break;
            }
        }
    }

    UIViewController *topVC = activeWindow.rootViewController;
    while (topVC.presentedViewController) {
        topVC = topVC.presentedViewController;
    }

    if ([topVC isKindOfClass:[UINavigationController class]]) {
        topVC = ((UINavigationController *)topVC).visibleViewController ?: topVC;
    } else if ([topVC isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tabController = (UITabBarController *)topVC;
        topVC = tabController.selectedViewController ?: topVC;
        if ([topVC isKindOfClass:[UINavigationController class]]) {
            topVC = ((UINavigationController *)topVC).visibleViewController ?: topVC;
        }
    }

    return topVC;
}

+ (UIImage *)createAnimeMangoIllustrationWithSize:(CGSize)canvasSize {
    UIGraphicsBeginImageContextWithOptions(canvasSize, NO, 0.0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();

    CGFloat w = canvasSize.width;
    CGFloat h = canvasSize.height;

    // Anime csillagok
    [[UIColor colorWithRed:1.0 green:0.75 blue:0.15 alpha:0.95] setFill];
    CGPoint starCenters[3] = {
        CGPointMake(w * 0.15, h * 0.24),
        CGPointMake(w * 0.85, h * 0.22),
        CGPointMake(w * 0.84, h * 0.68)
    };
    CGFloat starSizes[3] = {6.0, 7.5, 5.0};

    for (int i = 0; i < 3; i++) {
        CGFloat cx = starCenters[i].x;
        CGFloat cy = starCenters[i].y;
        CGFloat r = starSizes[i];

        UIBezierPath *star = [UIBezierPath bezierPath];
        [star moveToPoint:CGPointMake(cx, cy - r)];
        [star addQuadCurveToPoint:CGPointMake(cx + r, cy) controlPoint:CGPointMake(cx, cy)];
        [star addQuadCurveToPoint:CGPointMake(cx, cy + r) controlPoint:CGPointMake(cx, cy)];
        [star addQuadCurveToPoint:CGPointMake(cx - r, cy) controlPoint:CGPointMake(cx, cy)];
        [star addQuadCurveToPoint:CGPointMake(cx, cy - r) controlPoint:CGPointMake(cx, cy)];
        [star closePath];
        [star fill];
    }

    // Mangó test színátmenettel
    CGRect mangoRect = CGRectMake(w * 0.26, h * 0.22, w * 0.48, h * 0.65);
    UIBezierPath *mangoPath = [UIBezierPath bezierPathWithRoundedRect:mangoRect
                                                       cornerRadius:mangoRect.size.width * 0.48];

    CGContextSaveGState(ctx);
    [mangoPath addClip];

    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    NSArray *colors = @[
        (__bridge id)[UIColor colorWithRed:1.0 green:0.89 blue:0.24 alpha:1.0].CGColor,
        (__bridge id)[UIColor colorWithRed:1.0 green:0.56 blue:0.10 alpha:1.0].CGColor,
        (__bridge id)[UIColor colorWithRed:0.95 green:0.28 blue:0.24 alpha:1.0].CGColor
    ];
    CGFloat locations[3] = {0.0, 0.60, 1.0};
