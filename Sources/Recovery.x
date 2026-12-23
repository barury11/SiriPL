%config(generator=internal);
#import <UIKit/UIKit.h>
#import <Intents/Intents.h>
#import <objc/runtime.h>
#import "SessionLanguage.h"
#import "CommandMode.h"

@protocol SPLNativeLanguage <NSObject>
+ (id)sharedPreferences;
- (void)setLanguageCode:(NSString *)code;
- (void)synchronize;
@end
@interface AssistantController : UIViewController
- (void)spl_showRecovery;
@end

static NSString *const Domain = @"com.apple.assistant.backedup";
static NSString *const Journal = @"pl.siripl.language.selection";
static NSString *status;
static NSString *notifiedLanguage;

static void Recover(void) {
    NSString *language = nil;
    SPLRecoveryState state = SPLRecoverPreviousLanguage(Domain, Journal, [INPreferences siriLanguageCode], &language);
    switch (state) {
        case SPLRecoveryNoBackup:
            if (!status) status = @"Brak zapisanej zmiany alpha.4.";
            break;
        case SPLRecoveryUnavailable:
            status = @"System nie potwierdził przywrócenia wpisu języka.";
            break;
        case SPLRecoveryOtherSelection:
            status = @"W ustawieniach jest już inny język. Zachowano ten wybór.";
            break;
        case SPLRecoveryConfirmed:
            status = @"Wpis języka i odczyt Siri potwierdzają poprzedni wybór.";
            break;
        case SPLRecoveryWroteKey:
        case SPLRecoveryWaitingForSiri: {
            status = [NSString stringWithFormat:@"Poprzedni język w ustawieniach: %@.", language];
            Class<SPLNativeLanguage> cls = (Class)NSClassFromString(@"AFPreferences");
            id<SPLNativeLanguage> prefs = [cls respondsToSelector:@selector(sharedPreferences)] ? [cls sharedPreferences] : nil;
            if ([prefs respondsToSelector:@selector(setLanguageCode:)] && ![notifiedLanguage isEqual:language] &&
                [SPLSessionValue(Domain) isEqual:language]) {
                notifiedLanguage = [language copy];
                [prefs setLanguageCode:language];
                if ([prefs respondsToSelector:@selector(synchronize)]) [prefs synchronize];
            }
            break;
        }
    }
}

%group RecoveryScreen
%hook AssistantController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    Recover();
    NSArray *items = self.navigationItem.rightBarButtonItems ?: @[];
    for (UIBarButtonItem *item in items) if (item.action == @selector(spl_showRecovery)) return;
    UIBarButtonItem *button = [[UIBarButtonItem alloc] initWithTitle:@"SiriPL" style:UIBarButtonItemStylePlain
                                                             target:self action:@selector(spl_showRecovery)];
    self.navigationItem.rightBarButtonItems = [items arrayByAddingObject:button];
}
%new
- (void)spl_showRecovery {
    if (self.presentedViewController) return;
    Recover();
    NSString *message = [NSString stringWithFormat:@"%@\n\nKlucz sesji: %@\nJęzyk zgłoszony przez Siri: %@",
                         status, SPLSessionValue(Domain) ?: @"brak odczytu", [INPreferences siriLanguageCode] ?: @"brak odczytu"];
    BOOL enabled = SPLCommandModeEnabled();
    message = [NSString stringWithFormat:@"Polskie polecenia: %@\n%@\n\nWłącz „Napisz do Siri”. W polu Siri możesz wpisać komendę lub podyktować ją mikrofonem polskiej klawiatury. Rozpoznane polecenie trafi po angielsku do tej samej sesji.", enabled ? @"włączone" : @"wyłączone", message];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"SiriPL" message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:enabled ? @"Wyłącz polskie polecenia" : @"Włącz polskie polecenia"
        style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            BOOL saved = SPLSetCommandMode(!enabled);
            status = saved ? @"Zapisano wybór SiriPL." : @"System nie potwierdził zapisu wyboru SiriPL.";
        }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}
%end
%end

static void AttachStatusButton(void) {
    static BOOL installed;
    if (!installed && [NSClassFromString(@"AssistantController") instancesRespondToSelector:@selector(viewDidAppear:)]) {
        installed = YES;
        %init(RecoveryScreen);
    }
}

%ctor {
    @autoreleasepool {
        if (NSProcessInfo.processInfo.operatingSystemVersion.majorVersion != 15 ||
            ![NSBundle.mainBundle.bundleIdentifier isEqualToString:@"com.apple.Preferences"]) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            Recover();
            AttachStatusButton();
            [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidBecomeActiveNotification object:nil
                queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) { Recover(); AttachStatusButton(); }];
            [NSNotificationCenter.defaultCenter addObserverForName:NSBundleDidLoadNotification object:nil queue:nil
                usingBlock:^(NSNotification *note) {
                    if (NSThread.isMainThread) AttachStatusButton();
                    else dispatch_async(dispatch_get_main_queue(), ^{ AttachStatusButton(); });
                }];
        });
    }
}
