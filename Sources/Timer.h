#import <Foundation/Foundation.h>

// Returns the original text unless the entire input is a supported Polish
// timer command. No action takes place here. Siri receives one ordinary input.
NSString *SPLTimerInput(NSString *text);
