#import "Voice.h"
#import "Polish.h"
#import <Intents/Intents.h>

// These declarations describe optional iOS 15 interfaces. All private classes
// are resolved at runtime. The package contains no Apple framework or voice.
@protocol SPLVoiceAsset <NSObject>
- (NSString *)name;
- (NSArray *)languages;
- (BOOL)isVoiceReadyToUse;
- (long long)gender;
- (long long)footprint;
- (long long)type;
@end
@protocol SPLAssets <NSObject>
+ (id)sharedManager;
- (id)voiceAssetWithName:(NSString *)name localOnly:(BOOL)local outError:(NSError **)error;
- (id)installedLocalVoices;
@end
@protocol SPLVoiceInfo <NSObject>
+ (long long)genderForVSSpeechGender:(long long)gender;
- (instancetype)initWithLanguageCode:(NSString *)language gender:(long long)gender
                                name:(NSString *)name footprint:(long long)footprint isCustom:(BOOL)custom;
- (NSString *)name;
- (NSString *)languageCode;
- (id<SPLVoiceAsset>)VSVoiceAsset;
- (BOOL)isMatchForVoiceAsset:(id)asset;
@end
@protocol SPLPreferences <NSObject>
+ (id)sharedPreferences;
- (id<SPLVoiceInfo>)outputVoice;
- (void)setOutputVoice:(id)voice;
- (void)synchronize;
@end
@protocol SPLSpokenRequest <NSObject>
@property (nonatomic, copy) NSUUID *siriRequestId;
@property (nonatomic, copy) NSString *languageCode, *voiceName, *text;
@property (nonatomic, copy) NSAttributedString *attributedText;
@property (nonatomic) long long footprint, gender, voiceType;
@end

NSString *SPLSiriLanguage(void) {
    return [INPreferences siriLanguageCode];
}

AVSpeechSynthesisVoice *SPLInstalledZosia(void) {
    AVSpeechSynthesisVoice *best = nil;
    for (AVSpeechSynthesisVoice *voice in AVSpeechSynthesisVoice.speechVoices) {
        if (SPLIsPolish(voice.language) && (SPLIsZosia(voice.name) || SPLIsZosia(voice.identifier)) &&
            (!best || voice.quality > best.quality)) best = voice;
    }
    return best;
}

static BOOL ReadyZosia(id<SPLVoiceAsset> asset) {
    if (![asset respondsToSelector:@selector(isVoiceReadyToUse)] || ![asset isVoiceReadyToUse] ||
        ![asset respondsToSelector:@selector(name)] || !SPLIsZosia(asset.name) ||
        ![asset respondsToSelector:@selector(languages)] || ![asset.languages isKindOfClass:NSArray.class] ||
        ![asset respondsToSelector:@selector(gender)] || ![asset respondsToSelector:@selector(footprint)] ||
        ![asset respondsToSelector:@selector(type)]) return NO;
    for (id code in asset.languages) if (SPLIsPolish(code)) return YES;
    return NO;
}

static id<SPLVoiceAsset> FindAsset(AVSpeechSynthesisVoice *voice) {
    Class<SPLAssets> cls = (Class)NSClassFromString(@"VSMobileAssetsManager");
    if (![cls respondsToSelector:@selector(sharedManager)] || !voice) return nil;
    id<SPLAssets> manager = [cls sharedManager];
    if ([manager respondsToSelector:@selector(voiceAssetWithName:localOnly:outError:)]) {
        for (NSString *name in @[voice.identifier, voice.name, @"zosia"]) {
            id candidate = [manager voiceAssetWithName:name localOnly:YES outError:NULL];
            if (ReadyZosia(candidate)) return candidate;
        }
    }
    if (![manager respondsToSelector:@selector(installedLocalVoices)]) return nil;
    id items = [manager installedLocalVoices];
    if ([items isKindOfClass:NSDictionary.class]) items = [items allValues];
    if (![items isKindOfClass:NSArray.class] && ![items isKindOfClass:NSSet.class]) return nil;
    for (id candidate in items) if (ReadyZosia(candidate)) return candidate;
    return nil;
}

static id<SPLPreferences> Preferences(void) {
    Class<SPLPreferences> cls = (Class)NSClassFromString(@"AFPreferences");
    return [cls respondsToSelector:@selector(sharedPreferences)] ? [cls sharedPreferences] : nil;
}

static id<SPLVoiceInfo> CurrentVoice(void) {
    id<SPLPreferences> prefs = Preferences();
    return [prefs respondsToSelector:@selector(outputVoice)] ? [prefs outputVoice] : nil;
}

NSString *SPLCurrentSiriVoiceName(void) {
    id<SPLVoiceInfo> voice = CurrentVoice();
    return [voice respondsToSelector:@selector(name)] ? voice.name : nil;
}

// Called only in Settings, after iOS reports that Polish was selected.
BOOL SPLApplySiriVoice(void) {
    NSString *language = SPLSiriLanguage();
    if (!SPLIsPolish(language)) return NO;
    id<SPLPreferences> prefs = Preferences();
    if (![prefs respondsToSelector:@selector(setOutputVoice:)]) return NO;
    id<SPLVoiceInfo> current = CurrentVoice();
    if ([current respondsToSelector:@selector(VSVoiceAsset)] && ReadyZosia(current.VSVoiceAsset)) return YES;
    id<SPLVoiceAsset> asset = FindAsset(SPLInstalledZosia());
    Class<SPLVoiceInfo> cls = (Class)NSClassFromString(@"AFVoiceInfo");
    if (!asset || ![cls respondsToSelector:@selector(genderForVSSpeechGender:)] ||
        ![(Class)cls instancesRespondToSelector:@selector(initWithLanguageCode:gender:name:footprint:isCustom:)]) return NO;
    id<SPLVoiceInfo> info = [(id<SPLVoiceInfo>)[(Class)cls alloc] initWithLanguageCode:language
        gender:[cls genderForVSSpeechGender:asset.gender] name:asset.name footprint:asset.footprint isCustom:NO];
    if (![info respondsToSelector:@selector(isMatchForVoiceAsset:)] || ![info isMatchForVoiceAsset:asset]) return NO;
    [prefs setOutputVoice:info];
    if ([prefs respondsToSelector:@selector(synchronize)]) [prefs synchronize];
    id<SPLVoiceInfo> readback = CurrentVoice();
    return [readback respondsToSelector:@selector(isMatchForVoiceAsset:)] && [readback isMatchForVoiceAsset:asset];
}

void SPLPrepareSpokenReply(id object) {
    id<SPLSpokenRequest> request = object;
    if (![request respondsToSelector:@selector(siriRequestId)] || !request.siriRequestId ||
        ![request respondsToSelector:@selector(languageCode)] || !SPLIsPolish(SPLSiriLanguage())) return;
    // Let Siri retain its playback queue, audio routing, cancellation and feedback settings.
    NSString *source = [request respondsToSelector:@selector(text)] ? request.text : nil;
    if (source && ![source isKindOfClass:NSString.class]) return;
    NSString *polish = SPLPolishReply(source, nil);
    BOOL translated = source && ![polish isEqualToString:source];
    if (!translated && !SPLIsPolish(request.languageCode)) return;
    if (translated) {
        if (![request respondsToSelector:@selector(setText:)] ||
            ![request respondsToSelector:@selector(attributedText)] || request.attributedText.length ||
            [source containsString:@"<"]) return;
    }
    id<SPLVoiceInfo> current = CurrentVoice();
    id<SPLVoiceAsset> asset = [current respondsToSelector:@selector(VSVoiceAsset)] ? current.VSVoiceAsset : nil;
    if (!ReadyZosia(asset)) return;
    SEL setters[] = {@selector(setLanguageCode:), @selector(setVoiceName:), @selector(setFootprint:),
                     @selector(setGender:), @selector(setVoiceType:)};
    for (NSUInteger i = 0; i < sizeof(setters) / sizeof(*setters); ++i) {
        if (![request respondsToSelector:setters[i]]) return;
    }
    if (translated) request.text = polish;
    request.languageCode = @"pl-PL";
    request.voiceName = asset.name;
    request.gender = asset.gender;
    request.footprint = asset.footprint;
    request.voiceType = asset.type;
}
