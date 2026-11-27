#import <Foundation/Foundation.h>

// Tang du lieu dung chung cho ung doc lap: doc/ghi cung file plist voi tweak dylib.
// Hop dong: /var/mobile/Library/Preferences/com.kelen.deepbypass.plist
//   <bundleID> = { "Enable": Bool, "CleanResidue": Bool, "<ModuleKey>": Bool (ghi de) }
// Sau khi ghi phat Darwin notification "com.kelen.deepbypass/ReloadPrefs" de tweak nap lai.

@interface KelenStore : NSObject

+ (instancetype)shared;

- (void)reload;
- (void)save;

// Cong tac toan cuc
- (BOOL)masterSwitch;
- (void)setMasterSwitch:(BOOL)value;

// Preset bao mat nhanh: Standard / Balanced / Maximum / Stealth
- (NSArray<NSDictionary *> *)presets;
- (BOOL)presetActive:(NSString *)presetId;
- (void)applyPreset:(NSString *)presetId on:(BOOL)on;

// Danh sach app nguoi dung (App Store / IPA)
- (NSArray<NSDictionary *> *)installedApps;

// Chuoi module (key plist + tieu doi song ngu)
- (NSArray<NSDictionary *> *)moduleKeys;

// Ghi de tung app
- (NSMutableDictionary *)entryForBundleID:(NSString *)bundleID;
- (void)setEntry:(NSDictionary *)entry forBundleID:(NSString *)bundleID;
- (id)globalValueForKey:(NSString *)key;

@end
