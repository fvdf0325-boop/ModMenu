#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ModMenu : NSObject
/// 메뉴를 화면에 표시합니다
+ (void)show;
/// 메뉴를 숨깁니다
+ (void)hide;
@end

/// 유니티 C# 에서 호출하는 C 함수
#ifdef __cplusplus
extern "C" {
#endif
void _ShowModMenu(void);
void _HideModMenu(void);
#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END
