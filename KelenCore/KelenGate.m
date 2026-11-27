#import "Kelen_MasterSync.h"

// ============================================================================
// Cong trung tam doc cau hinh theo tung ung dung (roothide style).
// Moi hook chi thuc thi khi Kelen_BypassActive() == YES, neu khong goi ham goc.
// ============================================================================

static NSMutableDictionary *gKelenPrefsCache = nil;
static dispatch_queue_t gKelenPrefsQueue = NULL;
static NSString *gKelenBundleID = nil;

static NSDictionary *KelenReadPrefs(void) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:KELEN_PREFS_PATH];
    return prefs ?: @{};
}

static void KelenEnsureCache(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        gKelenPrefsQueue = dispatch_queue_create("com.kelen.deepbypass.gate", DISPATCH_QUEUE_SERIAL);
        gKelenPrefsCache = [KelenReadPrefs() mutableCopy];
        gKelenBundleID = [[[NSBundle mainBundle] bundleIdentifier] copy];
        if (gKelenBundleID.length == 0) {
            gKelenBundleID = [[[NSProcessInfo processInfo] processName] copy];
        }
    });
}

static void KelenPrefsChangedCallback(CFNotificationCenterRef center, void *observer,
                                       CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(gKelenPrefsQueue, ^{
        [gKelenPrefsCache setDictionary:KelenReadPrefs()];
    });
}

__attribute__((constructor)) static void KelenGateInit(void) {
    KelenEnsureCache();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                    NULL,
                                    (CFNotificationCallback)KelenPrefsChangedCallback,
                                    KELEN_RELOAD_NOTIFY,
                                    NULL,
                                    CFNotificationSuspensionBehaviorDeliverImmediately);
}

NSString *Kelen_CurrentBundleID(void) {
    KelenEnsureCache();
    return gKelenBundleID;
}

static id KelenAppEntry(void) {
    KelenEnsureCache();
    if (gKelenBundleID.length == 0) return nil;
    return gKelenPrefsCache[gKelenBundleID];
}

BOOL Kelen_MasterEnabled(void) {
    KelenEnsureCache();
    id v = gKelenPrefsCache[@"KelenMasterSwitch"];
    if (v == nil) return YES;            // mac dinh BAT
    return [v boolValue];
}

BOOL Kelen_BypassActive(void) {
    if (!Kelen_MasterEnabled()) return NO;
    id entry = KelenAppEntry();

    id w = gKelenPrefsCache[@"KelenWhitelistMode"];
    BOOL whitelist = (w == nil) ? YES : [w boolValue];

    // Che do Blacklist: bat moi app tru app danh dau tat; khong co cau hinh = BAT.
    if (!whitelist) {
        if (!entry) return YES;
        if ([entry isKindOfClass:[NSNumber class]]) return ![entry boolValue];
        if ([entry isKindOfClass:[NSDictionary class]]) {
            id enable = entry[@"Enable"];
            return enable ? ![enable boolValue] : YES;
        }
        return YES;
    }

    // Whitelist (mac dinh): chi bat app danh dau bat (cong tac mac dinh OFF).
    if (!entry) return NO;
    if ([entry isKindOfClass:[NSNumber class]]) return [entry boolValue];
    if ([entry isKindOfClass:[NSDictionary class]]) {
        id enable = entry[@"Enable"];
        return enable ? [enable boolValue] : NO;
    }
    return NO;
}

BOOL Kelen_ModuleActive(NSString *key) {
    KelenEnsureCache();
    id global = gKelenPrefsCache[key];
    BOOL on = (global == nil) ? YES : [global boolValue];

    // Cau hinh con cua tung app ghi de len global neu co
    id entry = KelenAppEntry();
    if ([entry isKindOfClass:[NSDictionary class]]) {
        id local = entry[key];
        if (local != nil) on = [local boolValue];
    }
    return on;
}

// Co don du lieu do quan (var) tung app: chi bat khi cong tong bat va dict app co CleanResidue=YES
BOOL Kelen_CleanResidueActive(void) {
    if (!Kelen_MasterEnabled()) return NO;
    id entry = KelenAppEntry();
    if ([entry isKindOfClass:[NSDictionary class]]) {
        id v = entry[@"CleanResidue"];
        return v ? [v boolValue] : NO;
    }
    return NO;
}

void Kelen_ReloadPreferences(void) {
    KelenEnsureCache();
    dispatch_async(gKelenPrefsQueue, ^{
        [gKelenPrefsCache setDictionary:KelenReadPrefs()];
    });
}

// Cac tien trinh he thong va chinh ung dung cau hinh: KHONG nap hook,
// tranh fishhook ghi vung __DATA_CONST gay vang SpringBoard/daemon.
static BOOL Kelen_SkipProcess(void) {
    NSString *bid = Kelen_CurrentBundleID();
    if (bid.length == 0) return YES;
    if ([bid hasPrefix:@"com.apple."]) return YES;
    if ([bid isEqualToString:@"com.kelen.deepbypass.app"]) return YES;
    return NO;
}

// Cau hinh cac module hook (dinh nghia trong tung file Kelen*.m)
extern void Init_KFileSystem(void);
extern void Init_KDyld(void);
extern void Init_KSysctl(void);
extern void Init_KAntiDebug(void);
extern void Init_KObjC(void);
extern void Init_KSearchStrings(void);
extern void Init_KEnvShield(void);

void Kelen_RegisterAllHooks(void) {
    if (!Kelen_MasterEnabled()) return;
    if (Kelen_SkipProcess()) return;
    if (!Kelen_BypassActive()) return;   // Whitelist OFF mac dinh: chi nap khi app duoc bat

    if (Kelen_ModuleActive(@"KelenHookFileSystem")) Init_KFileSystem();
    if (Kelen_ModuleActive(@"KelenHookDyld"))      Init_KDyld();
    if (Kelen_ModuleActive(@"KelenHookSysctl"))    Init_KSysctl();
    if (Kelen_ModuleActive(@"KelenHookAntiDebug")) Init_KAntiDebug();
    if (Kelen_ModuleActive(@"KelenHookObjC"))       Init_KObjC();
    if (Kelen_ModuleActive(@"KelenHookStrings"))   Init_KSearchStrings();
    if (Kelen_ModuleActive(@"KelenHookEnv"))       Init_KEnvShield();
}
