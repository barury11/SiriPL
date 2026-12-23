#import "SessionLanguage.h"
#import "Polish.h"
#import <CoreFoundation/CoreFoundation.h>

static NSString *const Session = @"Session Language";
static NSString *const Previous = @"Previous SiriPL session language";

static BOOL Refresh(NSString *domain) {
    return CFPreferencesSynchronize((__bridge CFStringRef)domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
}

static NSString *Read(NSString *domain, NSString *key) {
    id value = CFBridgingRelease(CFPreferencesCopyValue((__bridge CFStringRef)key, (__bridge CFStringRef)domain,
                                                        kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
    return [value isKindOfClass:NSString.class] && [value length] ? value : nil;
}

static BOOL Write(NSString *domain, NSString *key, NSString *value) {
    CFPreferencesSetValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, (__bridge CFStringRef)domain,
                          kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    if (!Refresh(domain)) return NO;
    NSString *actual = Read(domain, key);
    return value ? [actual isEqualToString:value] : actual == nil;
}

NSString *SPLSessionValue(NSString *domain) {
    return Refresh(domain) ? Read(domain, Session) : nil;
}

BOOL SPLHasPreviousLanguage(NSString *journal) {
    return Refresh(journal) && Read(journal, Previous) != nil;
}

static NSString *Comparable(NSString *language) {
    return [[language stringByReplacingOccurrencesOfString:@"_" withString:@"-"] lowercaseString];
}

#if !defined(SPL_RECOVERY_ONLY)
NSString *SPLChangeSessionLanguage(NSString *domain, NSString *journal, NSString *phone, NSString *siri, BOOL restore) {
    NSString *current = SPLSessionValue(domain);
    if (!Refresh(journal)) return @"Brak dostępu do zapisu poprzedniego języka.";
    NSString *previous = Read(journal, Previous);
    if (!current) return @"Brak czytelnej wartości klucza sesji na tym iOS.";
    if (CFPreferencesAppValueIsForced((__bridge CFStringRef)Session, (__bridge CFStringRef)domain))
        return @"System zarządza tym ustawieniem.";
    if (restore) {
        if (!previous) return @"Brak poprzedniego wyboru do przywrócenia.";
        if ([current isEqualToString:previous]) {
            return Write(journal, Previous, nil) ? @"Poprzedni język jest już w kluczu sesji." : @"Pozostał zapis poprzedniego wyboru.";
        }
        if (!SPLIsPolish(current)) return @"Język zmienił się od ostatniej próby. Zachowano obecny wybór.";
        if (!Write(domain, Session, previous)) return @"System nie potwierdził przywrócenia klucza.";
        Write(journal, Previous, nil);
        return @"Przywrócono poprzednią wartość klucza sesji.";
    }
    if (SPLIsPolish(current)) return @"Klucz sesji już zawiera polski.";
    if (![Comparable(current) isEqualToString:Comparable(phone)] || ![Comparable(current) isEqualToString:Comparable(siri)])
        return @"Przed zmianą odczyty języka są rozbieżne. Zachowano obecny wybór.";
    if (!Write(journal, Previous, current)) return @"Nie udało się zachować poprzedniego języka.";
    if (![SPLSessionValue(domain) isEqualToString:current]) return @"W trakcie próby zmienił się język. Zachowano nowszy wybór.";
    NSString *polish = [current containsString:@"_"] ? @"pl_PL" : @"pl-PL";
    return Write(domain, Session, polish) ? @"Odczytano polski z klucza sesji." : @"System nie potwierdził zmiany klucza sesji.";
}

#endif

// alpha.4 saved the original string in this journal before setting Polish.
// Keep that evidence until both the stored and effective languages agree.
SPLRecoveryState SPLRecoverPreviousLanguage(NSString *domain, NSString *journal, NSString *reported, NSString **restored) {
    if (restored) *restored = nil;
    if (!Refresh(journal)) return SPLRecoveryUnavailable;
    NSString *previous = Read(journal, Previous);
    if (!previous) return SPLRecoveryNoBackup;
    NSString *current = SPLSessionValue(domain);
    if (!current || SPLIsPolish(previous) ||
        CFPreferencesAppValueIsForced((__bridge CFStringRef)Session, (__bridge CFStringRef)domain)) return SPLRecoveryUnavailable;
    if ([Comparable(current) isEqual:Comparable(previous)]) {
        if (![Comparable(reported) isEqual:Comparable(previous)]) {
            if (restored) *restored = previous;
            return SPLRecoveryWaitingForSiri;
        }
        return Write(journal, Previous, nil) ? SPLRecoveryConfirmed : SPLRecoveryUnavailable;
    }
    if (!SPLIsPolish(current)) return SPLRecoveryOtherSelection;
    if (![SPLSessionValue(domain) isEqual:current] || !Write(domain, Session, previous)) return SPLRecoveryUnavailable;
    if (restored) *restored = previous;
    return SPLRecoveryWroteKey;
}
