#import <Foundation/Foundation.h>

@protocol SPLPhoneLanguagePreference <NSObject>
- (NSString *)_languageCodeWithFallback:(BOOL)fallback;
- (void)setLanguageCode:(NSString *)code;
- (void)synchronize;
@end

NSString *SPLReadPhoneLanguage(id<SPLPhoneLanguagePreference> prefs);
BOOL SPLRequestPhonePolish(id<SPLPhoneLanguagePreference> prefs);
