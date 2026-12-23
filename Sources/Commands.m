#import "Commands.h"
#import "Timer.h"

BOOL SPLCommandsAvailable(NSString *language, BOOL enabled) {
    if (!enabled || ![language isKindOfClass:NSString.class]) return NO;
    NSString *code = [[language stringByReplacingOccurrencesOfString:@"_" withString:@"-"] lowercaseString];
    return [code isEqual:@"en"] || [code hasPrefix:@"en-"];
}

static NSString *SecondsInEnglish(NSInteger value) {
    return [NSString stringWithFormat:@"%ld %@", (long)value, value == 1 ? @"second" : @"seconds"];
}

@implementation SPLCommandSession {
    BOOL _seenInput;
    NSTimeInterval _timerDeadline;
}
- (NSString *)submit:(NSString *)text at:(NSTimeInterval)now {
    if (![text isKindOfClass:NSString.class] || !text.length) return text;
    BOOL first = !_seenInput, awaitingDuration = _timerDeadline > now;
    _seenInput = YES;
    _timerDeadline = 0;
    if (text.length > 200) return text;
    NSMutableArray *words = [NSMutableArray array];
    NSString *clean = [[text lowercaseString] precomposedStringWithCanonicalMapping];
    for (NSString *w in [clean componentsSeparatedByCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet])
        if (w.length) [words addObject:w];
    BOOL explicit = [words.firstObject isEqual:@"polecenie"] || [words.firstObject isEqual:@"polecenie:"];
    if (explicit) [words removeObjectAtIndex:0];
    NSString *command = [words componentsJoinedByString:@" "];
    if (awaitingDuration && !explicit) {
        NSInteger duration = SPLFollowupSeconds(command);
        if (duration > 0) return SecondsInEnglish(duration);
        if ([command isEqual:@"anuluj"] || [command isEqual:@"anuluj."]) return @"Cancel";
    }
    // A follow-up may be a message body or a person's name. Outside timer
    // duration, translate a later turn only on the explicit command prefix.
    if (!first && !explicit) return text;
    NSInteger seconds = SPLTimerSeconds(command);
    if (seconds == 0) {
        _timerDeadline = now + 60;
        return @"Set a timer";
    }
    if (seconds > 0) return [@"Set a timer for " stringByAppendingString:SecondsInEnglish(seconds)];
    if ([command hasSuffix:@"?"] || [command hasSuffix:@"."] || [command hasSuffix:@"!"])
        command = [command substringToIndex:command.length - 1];
    static NSDictionary *phrases;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        phrases = @{
            @"która godzina": @"What time is it?", @"która jest godzina": @"What time is it?",
            @"jaka jest dzisiaj data": @"What is today's date?", @"jaki dziś dzień": @"What day is it today?",
            @"jaka jest pogoda": @"What is the weather today?", @"jaka jest dziś pogoda": @"What is the weather today?",
            @"jaka jutro będzie pogoda": @"What is the weather tomorrow?", @"jaka będzie jutro pogoda": @"What is the weather tomorrow?",
            @"ile zostało na minutniku": @"How much time is left on my timer?",
            @"wstrzymaj minutnik": @"Pause my timer", @"wznów minutnik": @"Resume my timer",
            @"anuluj minutnik": @"Cancel my timer"
        };
    });
    return phrases[command] ?: text;
}
@end
