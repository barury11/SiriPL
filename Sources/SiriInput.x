%config(generator=internal);
#if defined(SPL_INPUT_HARNESS)
#import "InputHost.h"
#else
#import <UIKit/UIKit.h>
#import <Intents/Intents.h>
#endif
#import <objc/runtime.h>
#import "Commands.h"
#import "CommandMode.h"

@interface AFUISiriViewController : UIViewController
@end
@interface SiriUIKeyboardView : UIInputView
- (id)delegate;
- (UITextField *)textField;
@end

static const char SessionKey, FallbackKey;
static BOOL controllerInstalled;

static NSString *Submitted(id owner, const void *key, NSString *text) {
    if (!SPLCommandsAvailable([INPreferences siriLanguageCode], SPLCommandModeEnabled())) {
        objc_setAssociatedObject(owner, key, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return text;
    }
    SPLCommandSession *session = objc_getAssociatedObject(owner, key);
    if (!session) {
        session = [SPLCommandSession new];
        objc_setAssociatedObject(owner, key, session, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return [session submit:text at:NSProcessInfo.processInfo.systemUptime];
}

%group Submit
%hook AFUISiriViewController
- (void)keyboardView:(id)view didReceiveText:(NSString *)text {
    NSString *command = Submitted(self, &SessionKey, text);
    %orig(view, command);
}
- (void)siriSessionDidEnd:(id)session {
    objc_setAssociatedObject(self, &SessionKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    %orig;
}
- (void)siriSessionDidResetContext:(id)session {
    objc_setAssociatedObject(self, &SessionKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    %orig;
}
%end
%end

%group KeyboardReturn
%hook SiriUIKeyboardView
- (BOOL)textFieldShouldReturn:(UITextField *)field {
    // When the known final delegate is installed, let that delegate own translation.
    id delegate = [self respondsToSelector:@selector(delegate)] ? [self delegate] : nil;
    if (!(controllerInstalled && [delegate isKindOfClass:NSClassFromString(@"AFUISiriViewController")]) &&
        [field isKindOfClass:UITextField.class] && [self respondsToSelector:@selector(textField)] && [self textField] == field) {
        NSString *input = field.text;
        NSString *command = Submitted(self, &FallbackKey, input);
        if (command && ![command isEqualToString:input]) field.text = command;
    }
    return %orig;
}
- (void)didMoveToWindow {
    %orig;
    if (!self.window) objc_setAssociatedObject(self, &FallbackKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
%end
%end

static void AttachInput(void) {
    static BOOL keyboardInstalled;
    Class controller = NSClassFromString(@"AFUISiriViewController");
    if (!controllerInstalled && [controller instancesRespondToSelector:@selector(keyboardView:didReceiveText:)]) {
        controllerInstalled = YES;
        %init(Submit);
    }
    if (!keyboardInstalled && [NSClassFromString(@"SiriUIKeyboardView") instancesRespondToSelector:@selector(textFieldShouldReturn:)]) {
        keyboardInstalled = YES;
        %init(KeyboardReturn);
    }
}

#if defined(SPL_INPUT_HARNESS)
void SPLInstallInputForTesting(void) { AttachInput(); }
#else
%ctor {
    @autoreleasepool {
        if (NSProcessInfo.processInfo.operatingSystemVersion.majorVersion != 15) return;
        NSArray *hosts = @[@"com.apple.springboard", @"com.apple.SiriViewService", @"com.apple.siri"];
        if (![hosts containsObject:NSBundle.mainBundle.bundleIdentifier ?: @""]) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [NSNotificationCenter.defaultCenter addObserverForName:NSBundleDidLoadNotification object:nil queue:nil
                usingBlock:^(NSNotification *note) {
                    if (NSThread.isMainThread) AttachInput();
                    else dispatch_async(dispatch_get_main_queue(), ^{ AttachInput(); });
                }];
            [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidBecomeActiveNotification object:nil
                queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) { AttachInput(); }];
            AttachInput();
        });
    }
}
#endif
