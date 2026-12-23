#import <AVFoundation/AVFoundation.h>

NSString *SPLSiriLanguage(void);
AVSpeechSynthesisVoice *SPLInstalledZosia(void);
NSString *SPLCurrentSiriVoiceName(void);
BOOL SPLApplySiriVoice(void);
void SPLPrepareSpokenReply(id request);

NSString *SPLPhonePreferenceLanguage(void);
BOOL SPLSelectPhonePolish(void);
