#import "LanguagePreference.h"

NSString *SPLReadPhoneLanguage(id<SPLPhoneLanguagePreference> prefs) {
    if (![prefs respondsToSelector:@selector(_languageCodeWithFallback:)]) return nil;
    id code = [prefs _languageCodeWithFallback:NO];
    return [code isKindOfClass:NSString.class] && [code length] ? code : nil;
}

BOOL SPLRequestPhonePolish(id<SPLPhoneLanguagePreference> prefs) {
    if (![prefs respondsToSelector:@selector(setLanguageCode:)]) return NO;
    NSString *previous = SPLReadPhoneLanguage(prefs);
    NSString *code = [previous containsString:@"_"] ? @"pl_PL" : @"pl-PL";
    [prefs setLanguageCode:code];
    if ([prefs respondsToSelector:@selector(synchronize)]) [prefs synchronize];
    return YES; // Setter invoked. Adoption by Siri is checked independently.
}
