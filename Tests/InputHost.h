#import <Foundation/Foundation.h>

@interface UIViewController : NSObject @end
@interface UIInputView : NSObject
@property(nonatomic, strong) NSObject *window;
- (void)didMoveToWindow;
@end
@interface UITextField : NSObject
@property(nonatomic, copy) NSString *text;
@end
@interface INPreferences : NSObject
+ (NSString *)siriLanguageCode;
@end

void SPLInstallInputForTesting(void);
