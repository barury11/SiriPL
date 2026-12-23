#import "../Sources/Polish.h"
#import "../Sources/Timer.h"
#import "../Sources/Commands.h"
#import "../Sources/LanguagePreference.h"
#import "../Sources/SessionLanguage.h"
#import "../Sources/SpokenReply.h"
#include <stdio.h>

@interface TestPhonePreference : NSObject <SPLPhoneLanguagePreference>
@property (nonatomic, copy) NSString *stored;
@end
@implementation TestPhonePreference
- (NSString *)_languageCodeWithFallback:(BOOL)fallback { return fallback ? @"unexpected fallback" : self.stored; }
@end

@interface TestChoice : NSObject <SPLLanguageSpecifier>
@property (nonatomic, retain) NSArray *values;
@property (nonatomic, retain) NSDictionary *titleDictionary, *shortTitleDictionary;
@end
@implementation TestChoice
@end

@interface TestAsset : NSObject <SPLVoiceAsset>
@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSArray *languages;
@property (nonatomic) BOOL isVoiceReadyToUse;
@property (nonatomic) long long gender, footprint, type;
@end
@implementation TestAsset
@end

@interface TestSpeech : NSObject
@property (nonatomic, copy) NSUUID *siriRequestId;
@property (nonatomic, copy) NSString *languageCode, *voiceName, *text, *utterance;
@property (nonatomic, copy) NSAttributedString *attributedText;
@property (nonatomic) long long gender, footprint, voiceType;
@end
@implementation TestSpeech
@end

static unsigned checks;
static void check(BOOL condition, const char *expression, int line) {
    ++checks;
    if (condition) return;
    fprintf(stderr, "line %d failed: %s\n", line, expression);
    exit(EXIT_FAILURE);
}
#define CHECK(expr) check((expr), #expr, __LINE__)

static void checkSpokenReplies(void) {
    TestAsset *zosia = [TestAsset new];
    zosia.name = @"Zosia";
    zosia.languages = @[@"pl_PL"];
    zosia.isVoiceReadyToUse = YES;
    zosia.type = 7; zosia.gender = 2; zosia.footprint = 13;
    __block NSUInteger lookups = 0;
    id<SPLVoiceAsset> (^asset)(void) = ^id<SPLVoiceAsset>(void) { ++lookups; return zosia; };
    TestSpeech *request = [TestSpeech new];
    request.languageCode = @"en-US";
    request.text = @"Your timer is paused.";
    SPLConfigureSpokenReply(request, @"pl-PL", asset);
    CHECK(lookups == 0);
    request.siriRequestId = NSUUID.UUID;
    SPLConfigureSpokenReply(request, @"en-GB", asset);
    CHECK(lookups == 0);
    request.utterance = @"<speak>Your timer is paused.</speak>";
    SPLConfigureSpokenReply(request, @"pl-PL", asset);
    CHECK([request.text isEqual:@"Your timer is paused."] && lookups == 0);
    request.utterance = request.text;
    request.attributedText = [[NSAttributedString alloc] initWithString:request.text];
    SPLConfigureSpokenReply(request, @"pl-PL", asset);
    CHECK(lookups == 0);
    request.attributedText = nil;
    SPLConfigureSpokenReply(request, @"pl-PL", asset);
    CHECK([request.text isEqual:@"Minutnik jest wstrzymany."]);
    CHECK([request.utterance isEqual:request.text]);
    CHECK([request.voiceName isEqual:@"Zosia"] && [request.languageCode isEqual:@"pl-PL"]);
    CHECK(request.voiceType == 7 && request.gender == 2 && request.footprint == 13);
    request.text = nil; request.voiceName = nil; request.languageCode = @"en-US";
    request.utterance = @"Your timer is set for 1 minute and 30 seconds.";
    SPLConfigureSpokenReply(request, @"pl", asset);
    CHECK(request.text == nil && [request.utterance isEqual:@"Minutnik ustawiony na 1 minutę i 30 sekund."]);
    request.voiceName = nil; request.languageCode = @"en-US";
    SPLConfigureSpokenReply(request, @"pl_PL", asset);
    CHECK([request.voiceName isEqual:@"Zosia"] && [request.languageCode isEqual:@"pl-PL"]);
    request.voiceName = nil; request.languageCode = @"en-US"; request.utterance = @"What shall I send?";
    SPLConfigureSpokenReply(request, @"pl", asset);
    CHECK(request.voiceName == nil && [request.utterance isEqual:@"What shall I send?"]);
    zosia.isVoiceReadyToUse = NO;
    request.utterance = @"Your timer is paused.";
    SPLConfigureSpokenReply(request, @"pl", asset);
    CHECK(request.voiceName == nil && [request.utterance isEqual:@"Your timer is paused."]);
    zosia.isVoiceReadyToUse = YES; zosia.languages = @[@"en-US"];
    CHECK(!SPLReadyZosia(zosia));
    zosia.languages = @[@"pl-PL"]; zosia.name = @"Ewa";
    CHECK(!SPLReadyZosia(zosia));
}

int main(void) {
    @autoreleasepool {
        CHECK(SPLIsPolish(@"pl"));
        CHECK(SPLIsPolish(@"PL_pl"));
        CHECK(!SPLIsPolish(@"en-PL"));
        CHECK(!SPLIsPolish(NSNull.null));
        CHECK(SPLIsZosia(@"com.apple.voice.compact.pl-PL.Zosia"));
        CHECK(!SPLIsZosia(@"Zosia2"));
        CHECK(!SPLIsZosia(@"Ewa"));
        TestChoice *row = [TestChoice new];
        row.values = @[@"en_US", @"de_DE"];
        row.titleDictionary = @{@"en_US": @"English", @"de_DE": @"Deutsch"};
        row.shortTitleDictionary = @{@"en_US": @"EN", @"de_DE": @"DE"};
        CHECK(SPLAddPolishChoice(row));
        CHECK([row.values.lastObject isEqual:@"pl_PL"]);
        CHECK([row.titleDictionary[@"de_DE"] isEqual:@"Deutsch"]);
        CHECK([row.shortTitleDictionary[@"en_US"] isEqual:@"EN"]);
        CHECK([row.shortTitleDictionary[@"pl_PL"] isEqual:@"Polski"]);
        CHECK(!SPLAddPolishChoice(row));
        CHECK(row.values.count == 3);
        row.values = @[@"en-US"];
        row.titleDictionary = @{@"en-US": @"English"};
        row.shortTitleDictionary = nil;
        CHECK(SPLAddPolishChoice(row));
        CHECK([row.values.lastObject isEqual:@"pl-PL"]);
        CHECK(!row.shortTitleDictionary);
        row.values = @[@"en-US", @"pl"];
        row.titleDictionary = @{@"en-US": @"English", @"pl": @"polski"};
        CHECK(!SPLAddPolishChoice(row));
        CHECK(row.values.count == 2);
        row.values = @[@"unexpected"];
        CHECK(!SPLAddPolishChoice(row));
        CHECK(row.values.count == 1);
        CHECK([SPLPolishReply(@"For how long?", @"Timer#Duration") isEqual:@"Na jak długo?"]);
        CHECK([SPLPolishReply(@"For how long?", @"Weather") isEqual:@"For how long?"]);
        CHECK([SPLPolishReply(@"Your timer is set for 1 minute and 30 seconds.", nil)
               isEqual:@"Minutnik ustawiony na 1 minutę i 30 sekund."]);
        CHECK([SPLPolishReply(@"Timer set for 22 minutes.", nil) isEqual:@"Minutnik ustawiony na 22 minuty."]);
        CHECK([SPLPolishReply(@"Timer set for 12 seconds.", nil) isEqual:@"Minutnik ustawiony na 12 sekund."]);
        CHECK([SPLPolishReply(@"Your timer is set for 1 hour, 2 minutes and 3 seconds.", nil)
               isEqual:@"Minutnik ustawiony na 1 godzinę, 2 minuty i 3 sekundy."]);
        CHECK([SPLPolishReply(@"Timer set for 1 minute to call Ewa.", nil) isEqual:@"Timer set for 1 minute to call Ewa."]);
        CHECK([SPLPolishReply(@"<speak>Your timer is paused.</speak>", nil) isEqual:@"<speak>Your timer is paused.</speak>"]);
        CHECK([SPLPolishReply(@"Minutnik został anulowany.", nil) isEqual:@"Minutnik został anulowany."]);
        CHECK(SPLPolishReply(nil, nil) == nil);
        CHECK([SPLTimerInput(@"Nastaw minutnik") isEqual:@"Ustaw minutnik"]);
        CHECK([SPLTimerInput(@"Nastaw odliczanie na półtorej minuty!") isEqual:@"Ustaw minutnik na 90 sekund"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na dziewięćdziesiąt sekund") isEqual:@"Ustaw minutnik na 90 sekund"]);
        CHECK([SPLTimerInput(@"włącz timer na 1,5 godziny") isEqual:@"Ustaw minutnik na 5400 sekund"]);
        CHECK([SPLTimerInput(@"Nastaw minutnik na minutę i trzydzieści sekund") isEqual:@"Ustaw minutnik na 90 sekund"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na dwieście trzydzieści dwie sekundy") isEqual:@"Ustaw minutnik na 232 sekundy"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na kwadrans") isEqual:@"Ustaw minutnik na 900 sekund"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na pół sekundy") isEqual:@"Ustaw minutnik na pół sekundy"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na dwie trzy minuty") isEqual:@"Ustaw minutnik na dwie trzy minuty"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na pięć minut o nazwie Ewa") isEqual:@"Ustaw minutnik na pięć minut o nazwie Ewa"]);
        CHECK([SPLTimerInput(@"Przypomnij mi: nastaw minutnik na pół godziny") isEqual:@"Przypomnij mi: nastaw minutnik na pół godziny"]);
        CHECK([SPLTimerInput(@"Na półtorej minuty") isEqual:@"Na półtorej minuty"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na 0 sekund") isEqual:@"Ustaw minutnik na 0 sekund"]);
        CHECK(SPLTimerInput(nil) == nil);
        TestPhonePreference *prefs = [TestPhonePreference new];
        prefs.stored = @"en-US";
        CHECK([SPLReadPhoneLanguage(prefs) isEqual:@"en-US"]);
        NSString *domain = [@"pl.siripl.tests." stringByAppendingString:NSUUID.UUID.UUIDString];
        NSString *journal = [domain stringByAppendingString:@".journal"];
        NSUserDefaults *test = [[NSUserDefaults alloc] initWithSuiteName:domain];
        CHECK(!SPLSessionValue(domain));
        SPLChangeSessionLanguage(domain, journal, @"en-US", @"en-US", NO);
        CHECK(!SPLSessionValue(domain) && !SPLHasPreviousLanguage(journal));
        [test setObject:@"en-US" forKey:@"Session Language"]; [test synchronize];
        SPLChangeSessionLanguage(domain, journal, @"de-DE", @"en-US", NO);
        CHECK([SPLSessionValue(domain) isEqual:@"en-US"] && !SPLHasPreviousLanguage(journal));
        SPLChangeSessionLanguage(domain, journal, @"en_US", @"en-US", NO);
        CHECK([SPLSessionValue(domain) isEqual:@"pl-PL"] && SPLHasPreviousLanguage(journal));
        SPLChangeSessionLanguage(domain, journal, @"en-US", @"en-US", NO);
        SPLChangeSessionLanguage(domain, journal, nil, nil, YES);
        CHECK([SPLSessionValue(domain) isEqual:@"en-US"] && !SPLHasPreviousLanguage(journal));
        [test setObject:@"en_US" forKey:@"Session Language"]; [test synchronize];
        SPLChangeSessionLanguage(domain, journal, @"en-US", @"en-US", NO);
        CHECK([SPLSessionValue(domain) isEqual:@"pl_PL"]);
        [test setObject:@"de-DE" forKey:@"Session Language"]; [test synchronize];
        SPLChangeSessionLanguage(domain, journal, nil, nil, YES);
        CHECK([SPLSessionValue(domain) isEqual:@"de-DE"]);
        NSString *candidate = nil;
        CHECK(SPLRecoverPreviousLanguage(domain, journal, @"de-DE", &candidate) == SPLRecoveryOtherSelection && !candidate);
        CHECK([SPLSessionValue(domain) isEqual:@"de-DE"] && SPLHasPreviousLanguage(journal));
        [test setObject:@"pl-PL" forKey:@"Session Language"]; [test synchronize];
        CHECK(SPLRecoverPreviousLanguage(domain, journal, @"pl-PL", &candidate) == SPLRecoveryWroteKey);
        CHECK([candidate isEqual:@"en_US"] && [SPLSessionValue(domain) isEqual:@"en_US"]);
        CHECK(SPLRecoverPreviousLanguage(domain, journal, @"pl-PL", &candidate) == SPLRecoveryWaitingForSiri);
        CHECK(SPLHasPreviousLanguage(journal));
        CHECK(SPLRecoverPreviousLanguage(domain, journal, @"en-US", &candidate) == SPLRecoveryConfirmed);
        CHECK(!SPLHasPreviousLanguage(journal));
        CHECK(SPLRecoverPreviousLanguage(domain, journal, @"en-US", &candidate) == SPLRecoveryNoBackup);
        [test setObject:@"pl-PL" forKey:@"Session Language"]; [test synchronize];
        CHECK(SPLRecoverPreviousLanguage(domain, journal, @"pl-PL", &candidate) == SPLRecoveryNoBackup);
        CHECK([SPLSessionValue(domain) isEqual:@"pl-PL"] && !candidate);
        [test removePersistentDomainForName:domain]; [test removePersistentDomainForName:journal]; [test synchronize];
        CHECK(SPLCommandsAvailable(@"en_US", YES) && SPLCommandsAvailable(@"en-GB", YES));
        CHECK(!SPLCommandsAvailable(@"pl-PL", YES) && !SPLCommandsAvailable(@"en-US", NO));
        CHECK(!SPLCommandsAvailable(nil, YES));
        SPLCommandSession *turn = [SPLCommandSession new];
        CHECK([[turn submit:@"Nastaw odliczanie na półtorej minuty." at:1] isEqual:@"Set a timer for 90 seconds"]);
        CHECK([[turn submit:@"Która godzina?" at:2] isEqual:@"Która godzina?"]);
        CHECK([[turn submit:@"Polecenie: która godzina?" at:3] isEqual:@"What time is it?"]);
        CHECK([[turn submit:@"Polecenie   Jaka będzie jutro pogoda?" at:4] isEqual:@"What is the weather tomorrow?"]);
        CHECK([[turn submit:@"Polecenie nastaw minutnik" at:5] isEqual:@"Set a timer"]);
        CHECK([[turn submit:@"Na półtorej minuty" at:9] isEqual:@"90 seconds"]);
        CHECK([[turn submit:@"Na minutę" at:10] isEqual:@"Na minutę"]);
        CHECK([[turn submit:@"Polecenie ustaw minutnik" at:20] isEqual:@"Set a timer"]);
        CHECK([[turn submit:@"Na dwie minuty" at:85] isEqual:@"Na dwie minuty"]);
        CHECK([[turn submit:@"polecenie ustaw minutnik" at:90] isEqual:@"Set a timer"]);
        CHECK([[turn submit:@"anuluj." at:91] isEqual:@"Cancel"]);
        CHECK([[turn submit:@"Polecenie uruchom timer na sekundę" at:92] isEqual:@"Set a timer for 1 second"]);
        CHECK([[turn submit:@"polecenie wyślij wiadomość do Ani" at:93] isEqual:@"polecenie wyślij wiadomość do Ani"]);
        CHECK([[[SPLCommandSession new] submit:@"Która godzina?" at:1] isEqual:@"What time is it?"]);
        CHECK([[[SPLCommandSession new] submit:@"Wiadomość: ustaw minutnik na minutę" at:1] isEqual:@"Wiadomość: ustaw minutnik na minutę"]);
        checkSpokenReplies();
        printf("%u checks passed\n", checks);
    }
    return 0;
}
