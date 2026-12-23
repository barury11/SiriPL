#import <Foundation/Foundation.h>

@protocol SPLVoiceAsset <NSObject>
- (NSString *)name;
- (NSArray *)languages;
- (BOOL)isVoiceReadyToUse;
- (long long)gender;
- (long long)footprint;
- (long long)type;
@end

BOOL SPLReadyZosia(id<SPLVoiceAsset> asset);
void SPLConfigureSpokenReply(id request, NSString *selectedLanguage, id<SPLVoiceAsset> (^findAsset)(void));
