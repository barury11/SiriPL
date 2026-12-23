#import "LanguagePreference.h"

NSString *SPLReadPhoneLanguage(id<SPLPhoneLanguagePreference> prefs) {
    if (![prefs respondsToSelector:@selector(_languageCodeWithFallback:)]) return nil;
    id code = [prefs _languageCodeWithFallback:NO];
    return [code isKindOfClass:NSString.class] && [code length] ? code : nil;
}
