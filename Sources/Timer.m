#import "Timer.h"

static NSDictionary<NSString *, NSNumber *> *Numbers(void) {
    static NSDictionary *numbers;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        numbers = @{
            @"zero": @0, @"jeden": @1, @"jedna": @1, @"jedną": @1, @"dwa": @2, @"dwie": @2,
            @"trzy": @3, @"cztery": @4, @"pięć": @5, @"sześć": @6, @"siedem": @7, @"osiem": @8,
            @"dziewięć": @9, @"dziesięć": @10, @"jedenaście": @11, @"dwanaście": @12,
            @"trzynaście": @13, @"czternaście": @14, @"piętnaście": @15, @"szesnaście": @16,
            @"siedemnaście": @17, @"osiemnaście": @18, @"dziewiętnaście": @19, @"dwadzieścia": @20,
            @"trzydzieści": @30, @"czterdzieści": @40, @"pięćdziesiąt": @50, @"sześćdziesiąt": @60,
            @"siedemdziesiąt": @70, @"osiemdziesiąt": @80, @"dziewięćdziesiąt": @90, @"sto": @100,
            @"dwieście": @200, @"trzysta": @300, @"czterysta": @400, @"pięćset": @500,
            @"sześćset": @600, @"siedemset": @700, @"osiemset": @800, @"dziewięćset": @900
        };
    });
    return numbers;
}

static NSDictionary<NSString *, NSNumber *> *Units(void) {
    static NSDictionary *units;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        units = @{@"sekundę": @1, @"sekunda": @1, @"sekundy": @1, @"sekund": @1, @"s": @1,
                  @"minutę": @60, @"minuta": @60, @"minuty": @60, @"minut": @60, @"min": @60,
                  @"godzinę": @3600, @"godzina": @3600, @"godziny": @3600, @"godzin": @3600,
                  @"godz": @3600, @"h": @3600};
    });
    return units;
}

// Work in halves so that half a minute is exactly 30 seconds. A fractional
// second has no representation in our input and must go through unchanged.
static NSInteger HalfUnits(NSArray<NSString *> *words) {
    if (!words.count || words.count > 3) return -1;
    NSString *first = words.firstObject;
    if (words.count == 1) {
        if ([first isEqual:@"pół"]) return 1;
        if ([first isEqual:@"półtorej"] || [first isEqual:@"półtora"]) return 3;
        NSCharacterSet *digits = [NSCharacterSet characterSetWithCharactersInString:@"0123456789"];
        NSArray *decimal = [[first stringByReplacingOccurrencesOfString:@"," withString:@"."]
                            componentsSeparatedByString:@"."];
        NSString *whole = decimal.firstObject;
        if (whole.length > 0 && whole.length <= 6 &&
            [whole rangeOfCharacterFromSet:digits.invertedSet].location == NSNotFound) {
            if (decimal.count == 1) return whole.integerValue * 2;
            if (decimal.count == 2 && [decimal[1] isEqual:@"5"]) return whole.integerValue * 2 + 1;
            return -1;
        }
    }
    NSInteger value = 0, ceiling = 1000;
    for (NSString *word in words) {
        NSNumber *number = Numbers()[word];
        if (!number) return -1;
        NSInteger n = number.integerValue;
        if (n >= ceiling || (n == 0 && words.count > 1)) return -1;
        value += n;
        ceiling = n >= 100 ? 100 : (n >= 20 ? 10 : 0);
    }
    return value * 2;
}

static NSInteger Seconds(NSArray<NSString *> *words) {
    if (words.count == 1 && [words.firstObject isEqual:@"kwadrans"]) return 900;
    NSInteger total = 0;
    NSMutableSet *seen = [NSMutableSet set];
    NSSet *singleUnits = [NSSet setWithArray:@[@"godzina", @"godzinę", @"minuta", @"minutę", @"sekunda", @"sekundę"]];
    for (NSUInteger pos = 0; pos < words.count;) {
        NSUInteger start = pos;
        while (pos < words.count && !Units()[words[pos]]) ++pos;
        if (pos == words.count) return -1;
        NSNumber *unit = Units()[words[pos]];
        if ([seen containsObject:unit]) return -1;
        [seen addObject:unit];
        NSInteger halves = pos == start && [singleUnits containsObject:words[pos]] ? 2 :
            HalfUnits([words subarrayWithRange:NSMakeRange(start, pos - start)]);
        if (halves < 0 || (halves * unit.integerValue) % 2) return -1;
        total += halves * unit.integerValue / 2;
        ++pos;
        if (pos < words.count && [words[pos] isEqual:@"i"] && ++pos == words.count) return -1;
    }
    return total;
}

static NSArray<NSString *> *Words(NSString *text) {
    if (![text isKindOfClass:NSString.class] || !text.length || text.length > 180) return nil;
    NSString *clean = [[text.lowercaseString precomposedStringWithCanonicalMapping]
                       stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if ([clean hasSuffix:@"."] || [clean hasSuffix:@"!"] || [clean hasSuffix:@"?"]) clean = [clean substringToIndex:clean.length-1];
    NSMutableArray *words = [NSMutableArray array];
    for (NSString *word in [clean componentsSeparatedByCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]) {
        if (word.length) [words addObject:word];
    }
    return words;
}

NSInteger SPLFollowupSeconds(NSString *text) {
    NSArray *words = Words(text);
    if ([words.firstObject isEqual:@"na"]) words = [words subarrayWithRange:NSMakeRange(1, words.count - 1)];
    NSInteger seconds = Seconds(words);
    return seconds > 0 ? seconds : -1;
}

NSInteger SPLTimerSeconds(NSString *text) {
    NSArray *words = Words(text);
    if (words.count < 2 || ![@[@"ustaw", @"nastaw", @"włącz", @"uruchom"] containsObject:words[0]] ||
        ![@[@"minutnik", @"odliczanie", @"timer"] containsObject:words[1]]) return -1;
    if (words.count == 2) return 0;
    if (![words[2] isEqual:@"na"] || words.count < 4) return -1;
    NSInteger seconds = Seconds([words subarrayWithRange:NSMakeRange(3, words.count - 3)]);
    return seconds > 0 ? seconds : -1;
}

NSString *SPLTimerInput(NSString *text) {
    NSInteger seconds = SPLTimerSeconds(text);
    if (seconds < 0) return text;
    if (seconds == 0) return @"Ustaw minutnik";
    NSInteger last = seconds % 10, lastTwo = seconds % 100;
    NSString *suffix = seconds == 1 ? @"sekundę" :
        (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14) ? @"sekundy" : @"sekund");
    return [NSString stringWithFormat:@"Ustaw minutnik na %ld %@", (long)seconds, suffix];
}
