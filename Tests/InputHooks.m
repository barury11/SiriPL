#import "InputHost.h"
#import <stdlib.h>
#import <stdio.h>

static NSString *locale;
static BOOL enabled;
BOOL SPLCommandModeEnabled(void) { return enabled; }
@implementation INPreferences
+ (NSString *)siriLanguageCode { return locale; }
@end
@implementation UIViewController @end
@implementation UITextField @end
@implementation UIInputView
- (void)didMoveToWindow {}
@end

@interface AFUISiriViewController : UIViewController
@property(nonatomic) NSUInteger submissions;
@property(nonatomic, copy) NSString *sent;
- (void)keyboardView:(id)view didReceiveText:(NSString *)text;
- (void)siriSessionDidEnd:(id)session;
- (void)siriSessionDidResetContext:(id)session;
@end
@implementation AFUISiriViewController
- (void)keyboardView:(id)view didReceiveText:(NSString *)text { ++_submissions; self.sent = text; }
- (void)siriSessionDidEnd:(id)session {}
- (void)siriSessionDidResetContext:(id)session {}
@end
@interface SiriUIKeyboardView : UIInputView
@property(nonatomic, strong) UITextField *textField;
@property(nonatomic, strong) id delegate;
@property(nonatomic, copy) NSString *submitted;
@property(nonatomic) NSUInteger returns;
- (BOOL)textFieldShouldReturn:(UITextField *)field;
@end
@implementation SiriUIKeyboardView
- (BOOL)textFieldShouldReturn:(UITextField *)field {
    ++_returns;
    self.submitted = field.text;
    if ([self.delegate respondsToSelector:@selector(keyboardView:didReceiveText:)])
        [self.delegate keyboardView:self didReceiveText:field.text];
    return YES;
}
@end

static unsigned checks;
#define CHECK(test) do { ++checks; if (!(test)) { fprintf(stderr,"input hook: line %d\n", __LINE__); exit(1); } } while (0)
int main(void) {
    @autoreleasepool {
        SPLInstallInputForTesting();
        SPLInstallInputForTesting();
        AFUISiriViewController *siri = [AFUISiriViewController new];
        SiriUIKeyboardView *kb = [SiriUIKeyboardView new];
        kb.textField = [UITextField new]; kb.delegate = siri;
        locale = @"en-US"; enabled = YES;
        kb.textField.text = @"nastaw minutnik";
        CHECK([kb textFieldShouldReturn:kb.textField]);
        CHECK(siri.submissions == 1 && [siri.sent isEqual:@"Set a timer"]);
        kb.textField.text = @"na półtorej minuty";
        [kb textFieldShouldReturn:kb.textField];
        CHECK(siri.submissions == 2 && [siri.sent isEqual:@"90 seconds"]);
        [siri siriSessionDidEnd:nil];
        [siri keyboardView:kb didReceiveText:@"Która godzina?"];
        CHECK(siri.submissions == 3 && [siri.sent isEqual:@"What time is it?"]);
        [siri keyboardView:kb didReceiveText:@"Która godzina?"];
        CHECK(siri.submissions == 4 && [siri.sent isEqual:@"Która godzina?"]);
        [siri siriSessionDidResetContext:nil];
        [siri keyboardView:kb didReceiveText:@"Jaka jest pogoda?"];
        CHECK(siri.submissions == 5 && [siri.sent isEqual:@"What is the weather today?"]);
        enabled = NO;
        [siri keyboardView:kb didReceiveText:@"polecenie wznów minutnik"];
        CHECK(siri.submissions == 6 && [siri.sent isEqual:@"polecenie wznów minutnik"]);
        enabled = YES; locale = @"de-DE";
        [siri keyboardView:kb didReceiveText:@"Nastaw minutnik na półtorej minuty"];
        CHECK(siri.submissions == 7 && [siri.sent isEqual:@"Nastaw minutnik na półtorej minuty"]);
        locale = @"en-GB"; kb.delegate = nil;
        kb.textField.text = @"Ustaw minutnik na dziewięćdziesiąt sekund";
        CHECK([kb textFieldShouldReturn:kb.textField]);
        CHECK([kb.submitted isEqual:@"Set a timer for 90 seconds"] && kb.returns == 3 && siri.submissions == 7);
        [kb didMoveToWindow];
        kb.textField.text = @"Która godzina?";
        [kb textFieldShouldReturn:kb.textField];
        CHECK([kb.submitted isEqual:@"What time is it?"] && kb.returns == 4);
        printf("%u input hook checks passed\n", checks);
    }
    return 0;
}
