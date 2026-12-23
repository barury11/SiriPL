%config(generator=internal);

#import <UIKit/UIKit.h>
#import <Speech/Speech.h>
#import <objc/runtime.h>
#import "Polish.h"
#import "SessionLanguage.h"
#import "Timer.h"
#import "Voice.h"

@interface PSSpecifier : NSObject <SPLLanguageSpecifier>
@property (nonatomic, readonly) Class detailControllerClass;
@end
@interface AssistantController : UIViewController
- (NSArray *)specifiers;
@end
@interface AssistantLanguageController : UIViewController
- (PSSpecifier *)specifier;
- (void)spl_showLanguageDetails;
@end
@interface SiriUIKeyboardView : UIInputView
- (BOOL)textFieldShouldBeginEditing:(UITextField *)field;
@end
@interface AFUISiriViewController : UIViewController
@end
@interface SAUIAssistantUtteranceView : NSObject
- (NSString *)dialogIdentifier;
@end
@interface VSSpeechSynthesizer : NSObject
@end

static BOOL IsLanguageRow(PSSpecifier *specifier) {
    if (![specifier respondsToSelector:@selector(detailControllerClass)]) return NO;
    Class detail = specifier.detailControllerClass;
    return detail && [NSStringFromClass(detail) isEqualToString:@"AssistantLanguageController"];
}

static void PrepareLanguageRow(PSSpecifier *row) {
    // On some versions the property getter itself loads the list data.
    static _Thread_local BOOL updating;
    if (updating || !row) return;
    updating = YES;
    @try {
        SPLAddPolishChoice(row);
    } @finally {
        updating = NO;
    }
}

static UITextInputMode *PolishKeyboard(void) {
    for (UITextInputMode *mode in UITextInputMode.activeInputModes) {
        if (SPLIsPolish(mode.primaryLanguage)) return mode;
    }
    return nil;
}

// Only an ordinary text field supplied by Siri's own keyboard view can acquire
// this subclass. UIKit keeps the original field, delegate, text and dictation.
@interface SPLSiriPolishTextField : UITextField
@end
@implementation SPLSiriPolishTextField
- (UITextInputMode *)textInputMode {
    return (SPLIsPolish(SPLSiriLanguage()) ? PolishKeyboard() : nil) ?: [super textInputMode];
}
- (NSString *)textInputContextIdentifier {
    return SPLIsPolish(SPLSiriLanguage()) ? @"SiriPL.PolishKeyboard" : [super textInputContextIdentifier];
}
@end

%group SettingsList
%hook AssistantController
- (NSArray *)specifiers {
    NSArray *rows = %orig;
    for (PSSpecifier *row in rows) if (IsLanguageRow(row)) PrepareLanguageRow(row);
    return rows;
}
%end
%end

%group SettingsData
%hook PSSpecifier
- (void)loadValuesAndTitlesFromDataSource {
    %orig;
    if (IsLanguageRow(self)) PrepareLanguageRow(self);
}
%end
%end

static const char PreviewKey;
static NSString *lastPhoneWrite;

static NSString *const PhoneDomain = @"com.apple.assistant.backedup";
static NSString *const Journal = @"pl.siripl.language.selection";

static NSString *LanguageReadings(void) {
    return [NSString stringWithFormat:@"Klucz sesji: %@\nPreferencja iPhone’a: %@\nJęzyk zgłoszony przez Siri: %@",
            SPLSessionValue(PhoneDomain) ?: @"brak odczytu", SPLPhonePreferenceLanguage() ?: @"brak odczytu",
            SPLSiriLanguage() ?: @"brak odczytu"];
}

static NSString *ShortLanguageReadings(void) {
    return [NSString stringWithFormat:@"%@ / %@ / %@", SPLSessionValue(PhoneDomain) ?: @"—",
            SPLPhonePreferenceLanguage() ?: @"—", SPLSiriLanguage() ?: @"—"];
}

static void StopPreview(UIViewController *controller) {
    AVSpeechSynthesizer *synth = objc_getAssociatedObject(controller, &PreviewKey);
    [synth stopSpeakingAtBoundary:AVSpeechBoundaryImmediate];
}

static void AfterAlert(UIViewController *owner, void (^work)(void)) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *alert = owner.presentedViewController;
        if (!alert) {
            if (owner.viewIfLoaded.window) work();
            return;
        }
        if (![alert isKindOfClass:UIAlertController.class]) return;
        if (alert.isBeingDismissed && [alert.transitionCoordinator animateAlongsideTransition:nil
            completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
                if (!context.isCancelled && owner.viewIfLoaded.window) work();
            }]) return;
        [alert dismissViewControllerAnimated:YES completion:work];
    });
}

%group LanguageScreen
%hook AssistantLanguageController
- (NSArray *)specifiers {
    if ([self respondsToSelector:@selector(specifier)]) PrepareLanguageRow([self specifier]);
    return %orig;
}
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    for (UIBarButtonItem *item in self.navigationItem.rightBarButtonItems) {
        if (item.action == @selector(spl_showLanguageDetails)) return;
    }
    UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithTitle:@"SiriPL" style:UIBarButtonItemStylePlain
                                                           target:self action:@selector(spl_showLanguageDetails)];
    NSArray *existing = self.navigationItem.rightBarButtonItems ?: @[];
    self.navigationItem.rightBarButtonItems = [existing arrayByAddingObject:item];
    if (SPLIsPolish(SPLSiriLanguage())) SPLApplySiriVoice();
}
- (void)viewDidDisappear:(BOOL)animated {
    %orig;
    StopPreview(self);
}
- (void)languageCodeDidChange:(id)notification {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (SPLIsPolish(SPLSiriLanguage())) SPLApplySiriVoice();
    });
}
%new
- (void)spl_showLanguageDetails {
    if (self.presentedViewController) return;
    NSString *language = SPLSiriLanguage();
    AVSpeechSynthesisVoice *voice = SPLInstalledZosia();
    BOOL supportsSpeech = NO;
    for (NSLocale *locale in SFSpeechRecognizer.supportedLocales) {
        if (SPLIsPolish(locale.localeIdentifier)) { supportsSpeech = YES; break; }
    }
    NSString *message = [NSString stringWithFormat:
        @"%@\nGłos zapisany przez Siri: %@\nZosia w iOS: %@\nPolska klawiatura: %@\nPolski na liście Speech: %@",
        LanguageReadings(), SPLCurrentSiriVoiceName() ?: @"brak nazwy",
        voice.identifier ?: @"niedostępna", PolishKeyboard() ? @"włączona" : @"niewłączona",
        supportsSpeech ? @"tak" : @"brak"];
    if (lastPhoneWrite) message = [message stringByAppendingFormat:@"\n\nOstatnia próba\n%@", lastPhoneWrite];
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"SiriPL" message:message
                                                             preferredStyle:UIAlertControllerStyleAlert];
    if (!SPLIsPolish(language)) {
        [sheet addAction:[UIAlertAction actionWithTitle:@"Zapisz polski w kluczu sesji" style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                AfterAlert(self, ^{
                    UIAlertController *confirm = [UIAlertController alertControllerWithTitle:@"Zmienić język Siri na polski?"
                        message:@"SiriPL zmieni istniejący wpis języka sesji i zachowa poprzedni wybór. Rozpoznawanie głosów i polecenia osobiste na HomePodzie mogą być niedostępne dla tego języka."
                        preferredStyle:UIAlertControllerStyleAlert];
                    [confirm addAction:[UIAlertAction actionWithTitle:@"Anuluj" style:UIAlertActionStyleCancel handler:nil]];
                    [confirm addAction:[UIAlertAction actionWithTitle:@"Zmień język" style:UIAlertActionStyleDefault
                        handler:^(UIAlertAction *choice) {
                            NSString *result = SPLChangeSessionLanguage(PhoneDomain, Journal, SPLPhonePreferenceLanguage(), SPLSiriLanguage(), NO);
                            NSString *first = ShortLanguageReadings();
                            lastPhoneWrite = [NSString stringWithFormat:@"%@\nPo próbie\n%@", result, first];
                            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                                lastPhoneWrite = [NSString stringWithFormat:@"%@\nKlucz / preferencja / Siri\nPo próbie: %@\nPo 2 s: %@", result, first, ShortLanguageReadings()];
                                if (SPLIsPolish(SPLSiriLanguage())) SPLApplySiriVoice();
                                if (self.viewIfLoaded.window && !self.presentedViewController) [self spl_showLanguageDetails];
                            });
                        }]];
                    [self presentViewController:confirm animated:YES completion:nil];
                });
            }]];
    }
    if (SPLHasPreviousLanguage(Journal)) {
        [sheet addAction:[UIAlertAction actionWithTitle:@"Przywróć poprzedni język" style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *action) {
                lastPhoneWrite = SPLChangeSessionLanguage(PhoneDomain, Journal, nil, nil, YES);
                AfterAlert(self, ^{ [self spl_showLanguageDetails]; });
            }]];
    }
    if (voice) [sheet addAction:[UIAlertAction actionWithTitle:@"Posłuchaj Zosi" style:UIAlertActionStyleDefault
        handler:^(UIAlertAction *action) {
            StopPreview(self);
            AVSpeechSynthesizer *synth = [AVSpeechSynthesizer new];
            objc_setAssociatedObject(self, &PreviewKey, synth, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            AVSpeechUtterance *sample = [AVSpeechUtterance speechUtteranceWithString:@"Cześć, tu Zosia. Tak brzmi mój polski głos."];
            sample.voice = voice;
            [synth speakUtterance:sample];
        }]];
    if (voice && SPLIsPolish(language)) [sheet addAction:[UIAlertAction actionWithTitle:@"Ustaw Zosię w Siri"
        style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            BOOL saved = SPLApplySiriVoice();
            UIAlertController *result = [UIAlertController alertControllerWithTitle:@"Głos Siri"
                message:saved ? @"Siri potwierdziła zapis głosu Zosia." : @"Siri nie potwierdziła zapisu Zosi jako głosu odpowiedzi."
                preferredStyle:UIAlertControllerStyleAlert];
            [result addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            AfterAlert(self, ^{ [self presentViewController:result animated:YES completion:nil]; });
        }]];
    [sheet addAction:[UIAlertAction actionWithTitle:@"Zamknij" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}
%end
%end

%group SiriKeyboard
%hook SiriUIKeyboardView
- (BOOL)textFieldShouldBeginEditing:(UITextField *)field {
    BOOL allowed = %orig;
    if (allowed && object_getClass(field) == UITextField.class && SPLIsPolish(SPLSiriLanguage()) &&
        PolishKeyboard() && class_getInstanceSize(UITextField.class) == class_getInstanceSize(SPLSiriPolishTextField.class)) {
        object_setClass(field, SPLSiriPolishTextField.class);
    }
    return allowed;
}
%end
%end

static NSString *PolishUtterance(SAUIAssistantUtteranceView *view, NSString *source) {
    if (!SPLIsPolish(SPLSiriLanguage())) return source;
    NSString *dialog = [view respondsToSelector:@selector(dialogIdentifier)] ? [view dialogIdentifier] : nil;
    return SPLPolishReply(source, dialog);
}

%group SiriReply
%hook SAUIAssistantUtteranceView
- (NSString *)text {
    NSString *source = %orig;
    return PolishUtterance(self, source);
}
- (NSString *)af_text {
    NSString *source = %orig;
    return PolishUtterance(self, source);
}
- (NSString *)af_speakableText {
    NSString *source = %orig;
    return PolishUtterance(self, source);
}
%end
%end

%group SiriInput
%hook AFUISiriViewController
- (void)keyboardView:(id)view didReceiveText:(NSString *)text {
    NSString *input = SPLIsPolish(SPLSiriLanguage()) ? SPLTimerInput(text) : text;
    %orig(view, input);
}
%end
%end

%group SiriSpeech
%hook VSSpeechSynthesizer
- (id)startSpeakingRequest:(id)request {
    SPLPrepareSpokenReply(request);
    return %orig;
}
%end
%end

static BOOL SettingsHost(void) {
    return [NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.Preferences"];
}

// Preference bundles and Siri UI frameworks can load after process startup.
// Each group is installed once, on the main queue, after its class is present.
static void InstallLoadedGroups(void) {
    static BOOL list, data, screen, keyboard, input, reply, speech;
    if (SettingsHost()) {
        if (!data && [NSClassFromString(@"PSSpecifier") instancesRespondToSelector:@selector(loadValuesAndTitlesFromDataSource)]) {
            data = YES;
            %init(SettingsData);
        }
        if (!list && [NSClassFromString(@"AssistantController") instancesRespondToSelector:@selector(specifiers)]) {
            list = YES;
            %init(SettingsList);
        }
        if (!screen && [NSClassFromString(@"AssistantLanguageController") instancesRespondToSelector:@selector(specifiers)]) {
            screen = YES;
            %init(LanguageScreen);
        }
    } else {
        if (!input && [NSClassFromString(@"AFUISiriViewController") instancesRespondToSelector:@selector(keyboardView:didReceiveText:)]) {
            input = YES;
            %init(SiriInput);
        }
        if (!keyboard && [NSClassFromString(@"SiriUIKeyboardView") instancesRespondToSelector:@selector(textFieldShouldBeginEditing:)]) {
            keyboard = YES;
            %init(SiriKeyboard);
        }
        if (!reply && [NSClassFromString(@"SAUIAssistantUtteranceView") instancesRespondToSelector:@selector(text)]) {
            reply = YES;
            %init(SiriReply);
        }
        if (!speech && [NSClassFromString(@"VSSpeechSynthesizer") instancesRespondToSelector:@selector(startSpeakingRequest:)]) {
            speech = YES;
            %init(SiriSpeech);
        }
    }
}

%ctor {
    @autoreleasepool {
        NSOperatingSystemVersion os = NSProcessInfo.processInfo.operatingSystemVersion;
        if (os.majorVersion != 15) return;
        NSArray *hosts = @[@"com.apple.Preferences", @"com.apple.springboard", @"com.apple.SiriViewService", @"com.apple.siri"];
        if (![hosts containsObject:NSBundle.mainBundle.bundleIdentifier ?: @""]) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [NSNotificationCenter.defaultCenter addObserverForName:NSBundleDidLoadNotification object:nil queue:nil
                usingBlock:^(NSNotification *note) {
                    if (NSThread.isMainThread) InstallLoadedGroups();
                    else dispatch_async(dispatch_get_main_queue(), ^{ InstallLoadedGroups(); });
                }];
            [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidBecomeActiveNotification object:nil
                queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) { InstallLoadedGroups(); }];
            InstallLoadedGroups();
        });
    }
}
