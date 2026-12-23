#import <Foundation/Foundation.h>

NSString *SPLSessionValue(NSString *domain);
NSString *SPLChangeSessionLanguage(NSString *domain, NSString *journal, NSString *phone, NSString *siri, BOOL restore);
BOOL SPLHasPreviousLanguage(NSString *journal);

typedef NS_ENUM(NSInteger, SPLRecoveryState) {
    SPLRecoveryNoBackup, SPLRecoveryUnavailable, SPLRecoveryOtherSelection,
    SPLRecoveryWroteKey, SPLRecoveryWaitingForSiri, SPLRecoveryConfirmed
};

SPLRecoveryState SPLRecoverPreviousLanguage(NSString *domain, NSString *journal, NSString *reported, NSString **restored);
