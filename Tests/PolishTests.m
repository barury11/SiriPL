#import "../Sources/Polish.h"
#import "../Sources/Timer.h"
#include <stdio.h>

@interface TestChoice : NSObject <SPLLanguageSpecifier>
@property (nonatomic, retain) NSArray *values;
@property (nonatomic, retain) NSDictionary *titleDictionary, *shortTitleDictionary;
@end
@implementation TestChoice
@end

static unsigned checks;
static void check(BOOL condition, const char *expression, int line) {
    ++checks;
    if (condition) return;
    fprintf(stderr, "line %d failed: %s\n", line, expression);
    exit(EXIT_FAILURE);
}
#define CHECK(expr) check((expr), #expr, __LINE__)

int main(void) {
    @autoreleasepool {
        CHECK(SPLIsPolish(@"pl"));
        CHECK(SPLIsPolish(@"PL_pl"));
        CHECK(!SPLIsPolish(@"en-PL"));
        CHECK(!SPLIsPolish(NSNull.null));
        CHECK(SPLIsZosia(@"com.apple.voice.compact.pl-PL.Zosia"));
        CHECK(!SPLIsZosia(@"Zosia2"));
        CHECK(!SPLIsZosia(@"Ewa"));
        TestChoice *row = [TestChoice new];
        row.values = @[@"en_US", @"de_DE"];
        row.titleDictionary = @{@"en_US": @"English", @"de_DE": @"Deutsch"};
        row.shortTitleDictionary = @{@"en_US": @"EN", @"de_DE": @"DE"};
        CHECK(SPLAddPolishChoice(row));
        CHECK([row.values.lastObject isEqual:@"pl_PL"]);
        CHECK([row.titleDictionary[@"de_DE"] isEqual:@"Deutsch"]);
        CHECK([row.shortTitleDictionary[@"en_US"] isEqual:@"EN"]);
        CHECK([row.shortTitleDictionary[@"pl_PL"] isEqual:@"Polski"]);
        CHECK(!SPLAddPolishChoice(row));
        CHECK(row.values.count == 3);
        row.values = @[@"en-US"];
        row.titleDictionary = @{@"en-US": @"English"};
        row.shortTitleDictionary = nil;
        CHECK(SPLAddPolishChoice(row));
        CHECK([row.values.lastObject isEqual:@"pl-PL"]);
        CHECK(!row.shortTitleDictionary);
        row.values = @[@"en-US", @"pl"];
        row.titleDictionary = @{@"en-US": @"English", @"pl": @"polski"};
        CHECK(!SPLAddPolishChoice(row));
        CHECK(row.values.count == 2);
        row.values = @[@"unexpected"];
        CHECK(!SPLAddPolishChoice(row));
        CHECK(row.values.count == 1);
        CHECK([SPLPolishReply(@"For how long?", @"Timer#Duration") isEqual:@"Na jak długo?"]);
        CHECK([SPLPolishReply(@"For how long?", @"Weather") isEqual:@"For how long?"]);
        CHECK([SPLPolishReply(@"Your timer is set for 1 minute and 30 seconds.", nil)
               isEqual:@"Minutnik ustawiony na 1 minutę i 30 sekund."]);
        CHECK([SPLPolishReply(@"Timer set for 22 minutes.", nil) isEqual:@"Minutnik ustawiony na 22 minuty."]);
        CHECK([SPLPolishReply(@"Timer set for 12 seconds.", nil) isEqual:@"Minutnik ustawiony na 12 sekund."]);
        CHECK([SPLPolishReply(@"Your timer is set for 1 hour, 2 minutes and 3 seconds.", nil)
               isEqual:@"Minutnik ustawiony na 1 godzinę, 2 minuty i 3 sekundy."]);
        CHECK([SPLPolishReply(@"Timer set for 1 minute to call Ewa.", nil) isEqual:@"Timer set for 1 minute to call Ewa."]);
        CHECK([SPLPolishReply(@"<speak>Your timer is paused.</speak>", nil) isEqual:@"<speak>Your timer is paused.</speak>"]);
        CHECK([SPLPolishReply(@"Minutnik został anulowany.", nil) isEqual:@"Minutnik został anulowany."]);
        CHECK(SPLPolishReply(nil, nil) == nil);
        CHECK([SPLTimerInput(@"Nastaw minutnik") isEqual:@"Ustaw minutnik"]);
        CHECK([SPLTimerInput(@"Nastaw odliczanie na półtorej minuty!") isEqual:@"Ustaw minutnik na 90 sekund"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na dziewięćdziesiąt sekund") isEqual:@"Ustaw minutnik na 90 sekund"]);
        CHECK([SPLTimerInput(@"włącz timer na 1,5 godziny") isEqual:@"Ustaw minutnik na 5400 sekund"]);
        CHECK([SPLTimerInput(@"Nastaw minutnik na minutę i trzydzieści sekund") isEqual:@"Ustaw minutnik na 90 sekund"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na dwieście trzydzieści dwie sekundy") isEqual:@"Ustaw minutnik na 232 sekundy"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na kwadrans") isEqual:@"Ustaw minutnik na 900 sekund"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na pół sekundy") isEqual:@"Ustaw minutnik na pół sekundy"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na dwie trzy minuty") isEqual:@"Ustaw minutnik na dwie trzy minuty"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na pięć minut o nazwie Ewa") isEqual:@"Ustaw minutnik na pięć minut o nazwie Ewa"]);
        CHECK([SPLTimerInput(@"Przypomnij mi: nastaw minutnik na pół godziny") isEqual:@"Przypomnij mi: nastaw minutnik na pół godziny"]);
        CHECK([SPLTimerInput(@"Na półtorej minuty") isEqual:@"Na półtorej minuty"]);
        CHECK([SPLTimerInput(@"Ustaw minutnik na 0 sekund") isEqual:@"Ustaw minutnik na 0 sekund"]);
        CHECK(SPLTimerInput(nil) == nil);
        printf("%u checks passed\n", checks);
    }
    return 0;
}
