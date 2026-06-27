#import "ModMenuFramework.h"

// ModMenuUI.mm 의 ShowModMenu 재사용
extern void ShowModMenu(void);

@implementation ModMenu

+ (void)show {
    ShowModMenu();
}

+ (void)hide {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = [UIApplication sharedApplication].keyWindow;
        for (UIView *view in window.subviews) {
            if ([view isKindOfClass:NSClassFromString(@"ModMenuView")]) {
                [view removeFromSuperview];
            }
        }
    });
}

@end

// 유니티 브릿지
void _ShowModMenu(void) { [ModMenu show]; }
void _HideModMenu(void) { [ModMenu hide]; }
