#import <Foundation/Foundation.h>

// Chuoi song ngu Viet Nam / English, tu doi theo ngon ngu may.
@interface KelenStrings : NSObject
+ (BOOL)isVietnamese;
+ (NSString *)t:(NSString *)key;
@end
