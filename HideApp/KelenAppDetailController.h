#import <Preferences/PSListController.h>

// Man hinh chi tiet tung ung dung (kiểu roothide).
// Khai bao o day de HideAppController tham chieu duoc class khi tao PSSpecifier link.
@interface KelenAppDetailController : PSListController
@property (nonatomic, copy) NSString *bundleID;
@end
