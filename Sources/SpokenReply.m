#import "SpokenReply.h"
#import "Polish.h"

@protocol SPLSpokenRequest <NSObject>
@property (nonatomic, copy) NSUUID *siriRequestId;
@property (nonatomic, copy) NSString *languageCode, *voiceName, *text, *utterance;
@property (nonatomic, copy) NSAttributedString *attributedText;
@property (nonatomic) long long footprint, gender, voiceType;
@end

BOOL SPLReadyZosia(id<SPLVoiceAsset> asset) {
    if (![asset respondsToSelector:@selector(isVoiceReadyToUse)] || ![asset isVoiceReadyToUse] ||
        ![asset respondsToSelector:@selector(name)] || !SPLIsZosia(asset.name) ||
        ![asset respondsToSelector:@selector(languages)] || ![asset.languages isKindOfClass:NSArray.class] ||
        ![asset respondsToSelector:@selector(gender)] || ![asset respondsToSelector:@selector(footprint)] ||
        ![asset respondsToSelector:@selector(type)]) return NO;
    for (id code in asset.languages) if (SPLIsPolish(code)) return YES;
    return NO;
}

static BOOL LocalizedTimerReply(NSString *text) {
    if (!text.length || text.length > 200) return NO;
    static NSSet *phrases;
    static NSRegularExpression *duration;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        phrases = [NSSet setWithArray:@[@"Na jak długo?", @"Na jak długo ustawić minutnik?",
            @"Minutnik jest wstrzymany.", @"Minutnik został anulowany.", @"Nie ma ustawionych minutników."]];
        NSString *unit = @"[0-9]{1,5} (?:godzinę|godziny|godzin|minutę|minuty|minut|sekundę|sekundy|sekund)";
        NSString *pattern = [NSString stringWithFormat:@"^Minutnik ustawiony na %@(?:(?:, | i )%@){0,2}[.]$", unit, unit];
        duration = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:NULL];
    });
    return [phrases containsObject:text] ||
        [duration firstMatchInString:text options:0 range:NSMakeRange(0, text.length)] != nil;
}

void SPLConfigureSpokenReply(id object, NSString *selectedLanguage,
                             id<SPLVoiceAsset> (^findAsset)(void)) {
    id<SPLSpokenRequest> request = object;
    if (!SPLIsPolish(selectedLanguage) || ![request respondsToSelector:@selector(siriRequestId)] ||
        !request.siriRequestId || ![request respondsToSelector:@selector(languageCode)]) return;
    NSString *text = [request respondsToSelector:@selector(text)] ? request.text : nil;
    NSString *utterance = [request respondsToSelector:@selector(utterance)] ? request.utterance : nil;
    if ((text && ![text isKindOfClass:NSString.class]) || (utterance && ![utterance isKindOfClass:NSString.class])) return;
    NSString *source = text.length ? text : utterance;
    NSString *polish = SPLPolishReply(source, nil);
    BOOL translated = source && ![polish isEqualToString:source];
    if (!translated && !SPLIsPolish(request.languageCode) && !LocalizedTimerReply(source)) return;
    if (translated) {
        if ((text.length && utterance.length && ![text isEqualToString:utterance]) ||
            (text.length && ![request respondsToSelector:@selector(setText:)]) ||
            (utterance.length && ![request respondsToSelector:@selector(setUtterance:)]) ||
            ![request respondsToSelector:@selector(attributedText)] || request.attributedText.length ||
            [source containsString:@"<"]) return;
    }
    SEL selectors[] = {@selector(setLanguageCode:), @selector(setVoiceName:), @selector(setFootprint:),
                       @selector(setGender:), @selector(setVoiceType:)};
    for (NSUInteger i = 0; i < sizeof(selectors) / sizeof(*selectors); ++i) {
        if (![request respondsToSelector:selectors[i]]) return;
    }
    id<SPLVoiceAsset> asset = findAsset();
    if (!SPLReadyZosia(asset)) return;
    if (translated && text.length) request.text = polish;
    if (translated && utterance.length) request.utterance = polish;
    request.languageCode = @"pl-PL";
    request.voiceName = asset.name;
    request.gender = asset.gender;
    request.footprint = asset.footprint;
    request.voiceType = asset.type;
}
