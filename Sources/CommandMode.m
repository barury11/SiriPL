#import "CommandMode.h"
#import <CoreFoundation/CoreFoundation.h>

static CFStringRef const Domain = CFSTR("pl.siripl.commands");
static CFStringRef const Enabled = CFSTR("PolishCommandsEnabled");

BOOL SPLCommandModeEnabled(void) {
    if (!CFPreferencesSynchronize(Domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)) return NO;
    id flag = CFBridgingRelease(CFPreferencesCopyValue(Enabled, Domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
    return [flag isEqual:@YES];
}

BOOL SPLSetCommandMode(BOOL enabled) {
    CFPreferencesSetValue(Enabled, enabled ? kCFBooleanTrue : kCFBooleanFalse, Domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    return CFPreferencesSynchronize(Domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) && SPLCommandModeEnabled() == enabled;
}
