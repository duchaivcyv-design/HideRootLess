#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <sys/stat.h>
#import <sys/sysctl.h>
#import <mach-o/dyld.h>
#import <errno.h>
#import <objc/runtime.h>

// Duong dan cau hinh chung nhat nhat (rootless van dung /var/mobile/Library/Preferences)
#define KELEN_PREFS_PATH @"/var/mobile/Library/Preferences/com.kelen.deepbypass.plist"
#define KELEN_RELOAD_NOTIFY CFSTR("com.kelen.deepbypass/ReloadPrefs")
#define KELEN_LOG(fmt, ...) NSLog(@"[HideRootLess] " fmt, ##__VA_ARGS__)

#ifdef __cplusplus
extern "C" {
#endif

// Bundle ID cua tien trinh hien tai (dung de loc tung ung dung)
NSString *Kelen_CurrentBundleID(void);

// Cong tac tong: bat thi moi kich hoat mo-hinh (mac dinh BAT khi file cau hinh khong co khoa)
BOOL Kelen_MasterEnabled(void);

// Ung dung hien tai co duoc bat bo qua khong (doc ca dang NSNumber va dict {Enable})
BOOL Kelen_BypassActive(void);

// Cong tac module con theo khoa (mac dinh BAT): KelenHookFileSystem / KelenHookDyld /
// KelenHookSysctl / KelenHookAntiDebug / KelenHookObjC / KelenHookStrings / KelenHookEnv
BOOL Kelen_ModuleActive(NSString *key);

// Co "don du lieu do quan (var)" cho tung app: chi don file cache trung tu khoa trong
// container rieng cua app; KHONG dong /var/jb, KHONG dong tweak va KHONG dong bundle ung dung.
BOOL Kelen_CleanResidueActive(void);

// Thuc hien don an toan (goi mot lan trong constructor cua tweak khi co bat co nay)
void Kelen_RunResidueCleanup(void);

// Nap lai cache cau hinh khi Darwin Notification duoc phat
void Kelen_ReloadPreferences(void);

// Dang ky toan bo hook (goi mot lan trong constructor cua tweak)
void Kelen_RegisterAllHooks(void);

#ifdef __cplusplus
}
#endif
