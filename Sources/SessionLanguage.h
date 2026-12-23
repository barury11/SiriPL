#import <Foundation/Foundation.h>

NSString *SPLSessionValue(NSString *domain);
NSString *SPLChangeSessionLanguage(NSString *domain, NSString *journal, NSString *phone, NSString *siri, BOOL restore);
BOOL SPLHasPreviousLanguage(NSString *journal);
