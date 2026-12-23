#import <Foundation/Foundation.h>

BOOL SPLCommandsAvailable(NSString *language, BOOL enabled);

// One instance per input session. The caller supplies system uptime in seconds.
@interface SPLCommandSession : NSObject
- (NSString *)submit:(NSString *)text at:(NSTimeInterval)now;
@end
