#import <Foundation/Foundation.h>

// Returns the original text unless the entire input is a supported Polish
// timer command. No action takes place here. Siri receives one ordinary input.
NSString *SPLTimerInput(NSString *text);

// Returns a duration, zero for an open timer request, or -1 for unmatched input.
NSInteger SPLTimerSeconds(NSString *text);
NSInteger SPLFollowupSeconds(NSString *text);
