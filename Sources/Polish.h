#import <Foundation/Foundation.h>

BOOL SPLIsPolish(id language);
BOOL SPLIsZosia(id name);
NSString *SPLPolishReply(NSString *text, NSString *dialogIdentifier);

@protocol SPLLanguageSpecifier <NSObject>
@property (nonatomic, retain) NSArray *values;
@property (nonatomic, retain) NSDictionary *titleDictionary;
@property (nonatomic, retain) NSDictionary *shortTitleDictionary;
@end

BOOL SPLAddPolishChoice(id<SPLLanguageSpecifier> specifier);
