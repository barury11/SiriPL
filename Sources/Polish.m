#import "Polish.h"

BOOL SPLIsPolish(id language) {
    if (![language isKindOfClass:NSString.class]) return NO;
    NSString *code = [[language stringByReplacingOccurrencesOfString:@"_" withString:@"-"] lowercaseString];
    return [code isEqualToString:@"pl"] || [code isEqualToString:@"pl-pl"];
}

BOOL SPLIsZosia(id name) {
    if (![name isKindOfClass:NSString.class]) return NO;
    NSArray *tokens = [[name lowercaseString] componentsSeparatedByCharactersInSet:
                       NSCharacterSet.alphanumericCharacterSet.invertedSet];
    return [tokens containsObject:@"zosia"];
}

BOOL SPLAddPolishChoice(id<SPLLanguageSpecifier> specifier) {
    SEL required[] = {@selector(values), @selector(titleDictionary), @selector(shortTitleDictionary),
                      @selector(setValues:), @selector(setTitleDictionary:), @selector(setShortTitleDictionary:)};
    for (NSUInteger i = 0; i < sizeof(required) / sizeof(*required); ++i) {
        if (![specifier respondsToSelector:required[i]]) return NO;
    }
    NSArray *values = specifier.values;
    NSDictionary *titles = specifier.titleDictionary;
    NSDictionary *shortTitles = specifier.shortTitleDictionary;
    if (![values isKindOfClass:NSArray.class] || !values.count ||
        ![titles isKindOfClass:NSDictionary.class] ||
        (shortTitles && ![shortTitles isKindOfClass:NSDictionary.class])) return NO;

    NSString *polish = @"pl-PL";
    for (id value in values) {
        if (![value isKindOfClass:NSString.class] || ![titles[value] isKindOfClass:NSString.class]) return NO;
        if (SPLIsPolish(value)) return NO;
        if ([value isEqualToString:@"en_US"] || [value isEqualToString:@"en_GB"]) polish = @"pl_PL";
    }
    NSMutableDictionary *full = [titles mutableCopy];
    full[polish] = @"Polski";
    specifier.values = [values arrayByAddingObject:polish];
    specifier.titleDictionary = full;
    if (shortTitles) {
        NSMutableDictionary *shortened = [shortTitles mutableCopy];
        shortened[polish] = @"Polski";
        specifier.shortTitleDictionary = shortened;
    }
    return YES;
}

static NSString *Unit(unsigned long long count, NSUInteger unit) {
    NSArray *forms = @[@[@"godzinę", @"godziny", @"godzin"],
                       @[@"minutę", @"minuty", @"minut"],
                       @[@"sekundę", @"sekundy", @"sekund"]];
    unsigned long long last = count % 10, lastTwo = count % 100;
    NSUInteger form = count == 1 ? 0 : (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14) ? 1 : 2);
    return [NSString stringWithFormat:@"%llu %@", count, forms[unit][form]];
}

NSString *SPLPolishReply(NSString *text, NSString *dialogIdentifier) {
    if (![text isKindOfClass:NSString.class] || text.length == 0 || text.length > 200) return text;
    NSString *key = [[text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] lowercaseString];
    static NSDictionary *timerPhrases, *contextPhrases;
    static NSRegularExpression *confirmation;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        timerPhrases = @{
            @"how long would you like to set the timer for?": @"Na jak długo ustawić minutnik?",
            @"for how long should i set the timer?": @"Na jak długo ustawić minutnik?",
            @"your timer is paused.": @"Minutnik jest wstrzymany.",
            @"your timer has been canceled.": @"Minutnik został anulowany.",
            @"your timer has been cancelled.": @"Minutnik został anulowany.",
            @"there are no timers set.": @"Nie ma ustawionych minutników."
        };
        contextPhrases = @{@"for how long?": @"Na jak długo?", @"how long?": @"Na jak długo?"};
        confirmation = [NSRegularExpression regularExpressionWithPattern:
            @"^(?:your |the )?timer (?:is )?set for (?:([0-9]{1,5}) hours?(?:,? (?:and )?)?)?(?:([0-9]{1,5}) minutes?(?:,? (?:and )?)?)?(?:([0-9]{1,5}) seconds?)?[.!]?$"
            options:0 error:NULL];
    });
    if (timerPhrases[key]) return timerPhrases[key];
    if ([dialogIdentifier isKindOfClass:NSString.class] &&
        [dialogIdentifier rangeOfString:@"timer" options:NSCaseInsensitiveSearch].location != NSNotFound &&
        contextPhrases[key]) return contextPhrases[key];

    NSTextCheckingResult *match = [confirmation firstMatchInString:key options:0 range:NSMakeRange(0, key.length)];
    if (!match) return text;
    NSMutableArray *parts = [NSMutableArray array];
    for (NSUInteger i = 1; i <= 3; ++i) {
        NSRange range = [match rangeAtIndex:i];
        if (range.location != NSNotFound) {
            [parts addObject:Unit((unsigned long long)[[key substringWithRange:range] integerValue], i - 1)];
        }
    }
    if (!parts.count) return text;
    NSString *last = parts.lastObject;
    [parts removeLastObject];
    NSString *duration = parts.count ? [NSString stringWithFormat:@"%@ i %@", [parts componentsJoinedByString:@", "], last] : last;
    return [NSString stringWithFormat:@"Minutnik ustawiony na %@.", duration];
}
