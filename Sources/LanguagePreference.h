#import <Foundation/Foundation.h>

@protocol SPLPhoneLanguagePreference <NSObject>
- (NSString *)_languageCodeWithFallback:(BOOL)fallback;
@end

NSString *SPLReadPhoneLanguage(id<SPLPhoneLanguagePreference> prefs);
