#import "Voice.h"
#import "LanguagePreference.h"
#import "Polish.h"
#import "SpokenReply.h"
#import <Intents/Intents.h>

// These declarations describe optional iOS 15 interfaces. All private classes
// are resolved at runtime. The package contains no Apple framework or voice.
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
@protocol SPLPreferences <SPLPhoneLanguagePreference>
+ (id)sharedPreferences;
- (id<SPLVoiceInfo>)outputVoice;
- (void)setOutputVoice:(id)voice;
- (void)synchronize;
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

static id<SPLVoiceAsset> FindAsset(AVSpeechSynthesisVoice *voice) {
    Class<SPLAssets> cls = (Class)NSClassFromString(@"VSMobileAssetsManager");
    if (![cls respondsToSelector:@selector(sharedManager)] || !voice) return nil;
    id<SPLAssets> manager = [cls sharedManager];
    if ([manager respondsToSelector:@selector(voiceAssetWithName:localOnly:outError:)]) {
        for (NSString *name in @[voice.identifier, voice.name, @"zosia"]) {
            id candidate = [manager voiceAssetWithName:name localOnly:YES outError:NULL];
            if (SPLReadyZosia(candidate)) return candidate;
        }
    }
    if (![manager respondsToSelector:@selector(installedLocalVoices)]) return nil;
    id items = [manager installedLocalVoices];
    if ([items isKindOfClass:NSDictionary.class]) items = [items allValues];
    if (![items isKindOfClass:NSArray.class] && ![items isKindOfClass:NSSet.class]) return nil;
    for (id candidate in items) if (SPLReadyZosia(candidate)) return candidate;
    return nil;
}

static id<SPLPreferences> Preferences(void) {
    Class<SPLPreferences> cls = (Class)NSClassFromString(@"AFPreferences");
    return [cls respondsToSelector:@selector(sharedPreferences)] ? [cls sharedPreferences] : nil;
}

NSString *SPLPhonePreferenceLanguage(void) {
    return SPLReadPhoneLanguage(Preferences());
}

BOOL SPLSelectPhonePolish(void) {
    return SPLRequestPhonePolish(Preferences());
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
    if ([current respondsToSelector:@selector(VSVoiceAsset)] && SPLReadyZosia(current.VSVoiceAsset)) return YES;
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
    // VoiceServices can expose a usable local voice even if AFPreferences did
    // not accept it as a persistent Siri voice. Use it for this request only.
    SPLConfigureSpokenReply(object, SPLSiriLanguage(), ^id<SPLVoiceAsset>(void) {
        id<SPLVoiceInfo> selected = CurrentVoice();
        id<SPLVoiceAsset> asset = [selected respondsToSelector:@selector(VSVoiceAsset)] ? selected.VSVoiceAsset : nil;
        return SPLReadyZosia(asset) ? asset : FindAsset(SPLInstalledZosia());
    });
}
