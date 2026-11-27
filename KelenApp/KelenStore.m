#import "KelenStore.h"
#import <objc/runtime.h>

static NSString * const KELEN_PREFS_PATH = @"/var/mobile/Library/Preferences/com.kelen.deepbypass.plist";
static NSString * const KELEN_RELOAD_NOTIFY = @"com.kelen.deepbypass/ReloadPrefs";

@interface KelenStore ()
@property (nonatomic, strong) NSMutableDictionary *prefs;
@property (nonatomic, strong) NSArray *appsCache;
@property (nonatomic, assign) BOOL lastWriteOK;
@end

@implementation KelenStore

+ (instancetype)shared {
    static KelenStore *instance;
    static dispatch_once_t token;
    dispatch_once(&token, ^{ instance = [[self alloc] init]; });
    return instance;
}

- (instancetype)init {
    if (self = [super init]) { [self reload]; }
    return self;
}

#pragma mark - I/O

- (void)reload {
    NSDictionary *saved = [NSDictionary dictionaryWithContentsOfFile:KELEN_PREFS_PATH];
    _prefs = [saved mutableCopy] ?: [NSMutableDictionary dictionary];
    _appsCache = nil;
}

- (BOOL)save {
    NSString *dir = [KELEN_PREFS_PATH stringByDeletingLastPathComponent];
    if (dir.length > 0) {
        [[NSFileManager defaultManager] createDirectoryAtPath:dir
                                  withIntermediateDirectories:YES
                                                   attributes:nil
                                                        error:nil];
    }
    BOOL ok = [self.prefs writeToFile:KELEN_PREFS_PATH atomically:YES];
    self.lastWriteOK = ok;
    if (ok) {
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                             (__bridge CFStringRef)KELEN_RELOAD_NOTIFY,
                                             NULL, NULL, YES);
    }
    return ok;
}

+ (NSString *)rulesFilePath {
    return @"/var/mobile/Library/Preferences/com.kelen.deepbypass.rules.plist";
}

#pragma mark - Master

- (BOOL)masterSwitch {
    id v = self.prefs[@"KelenMasterSwitch"];
    return (v == nil) ? YES : [v boolValue];   // mac dinh BAT
}

- (void)setMasterSwitch:(BOOL)value {
    self.prefs[@"KelenMasterSwitch"] = @(value);
}

#pragma mark - Locating mode

- (BOOL)whitelistMode {
    id v = self.prefs[@"KelenWhitelistMode"];
    return (v == nil) ? YES : [v boolValue];   // mac dinh Whitelist: chi bat app danh dau
}

- (void)setWhitelistMode:(BOOL)value {
    self.prefs[@"KelenWhitelistMode"] = @(value);
}

#pragma mark - Per-app convenience

- (void)setAppEnabled:(BOOL)on forBundleID:(NSString *)bundleID {
    NSMutableDictionary *e = [self entryForBundleID:bundleID];
    e[@"Enable"] = @(on);
    [self setEntry:e forBundleID:bundleID];
}

- (void)setAppClean:(BOOL)on forBundleID:(NSString *)bundleID {
    NSMutableDictionary *e = [self entryForBundleID:bundleID];
    e[@"CleanResidue"] = @(on);
    [self setEntry:e forBundleID:bundleID];
}

#pragma mark - Presets

- (NSArray<NSDictionary *> *)presets {
    return @[
        @{ @"id": @"Standard", @"title": @"presetStandard", @"keys": @{
            @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookEnv": @YES,
            @"KelenHookDyld": @NO, @"KelenHookSysctl": @NO, @"KelenHookObjC": @NO,
            @"KelenHookStrings": @NO } },
        @{ @"id": @"Balanced", @"title": @"presetBalanced", @"keys": @{
            @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookEnv": @YES,
            @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @NO,
            @"KelenHookStrings": @NO } },
        @{ @"id": @"Maximum", @"title": @"presetMaximum", @"keys": @{
            @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookEnv": @YES,
            @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @YES,
            @"KelenHookStrings": @YES } },
        @{ @"id": @"Stealth", @"title": @"presetStealth", @"keys": @{
            @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookEnv": @YES,
            @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @YES,
            @"KelenHookStrings": @YES, @"KelenEnableDebugLogs": @NO } }
    ];
}

- (NSDictionary *)presetWithId:(NSString *)pid {
    for (NSDictionary *p in self.presets) {
        if ([p[@"id"] isEqualToString:pid]) return p;
    }
    return nil;
}

- (BOOL)presetActive:(NSString *)pid {
    NSDictionary *cfg = [self presetWithId:pid][@"keys"];
    for (NSString *key in cfg) {
        id v = self.prefs[key];
        BOOL actual = v ? [v boolValue] : YES;      // thieu khoa mac dinh BAT
        if (actual != [cfg[key] boolValue]) return NO;
    }
    return YES;
}

- (void)applyPreset:(NSString *)pid on:(BOOL)on {
    NSDictionary *cfg = [self presetWithId:pid][@"keys"];
    for (NSString *key in cfg) {
        BOOL expected = [cfg[key] boolValue];
        self.prefs[key] = @(on ? expected : NO);
    }
}

#pragma mark - Modules

- (NSArray<NSDictionary *> *)moduleKeys {
    return @[
        @{ @"key": @"KelenHookFileSystem", @"title": @"modFilesystem" },
        @{ @"key": @"KelenHookDyld",       @"title": @"modDyld" },
        @{ @"key": @"KelenHookSysctl",     @"title": @"modSysctl" },
        @{ @"key": @"KelenHookAntiDebug",  @"title": @"modAntidebug" },
        @{ @"key": @"KelenHookObjC",       @"title": @"modObjc" },
        @{ @"key": @"KelenHookStrings",    @"title": @"modStrings" },
        @{ @"key": @"KelenHookEnv",        @"title": @"modEnv" }
    ];
}

- (id)globalValueForKey:(NSString *)key {
    id v = self.prefs[key];
    return v ?: @YES;
}

- (void)setGlobalValue:(BOOL)value forKey:(NSString *)key {
    self.prefs[key] = @(value);
}

#pragma mark - Per-app entries

- (NSMutableDictionary *)entryForBundleID:(NSString *)bundleID {
    id e = self.prefs[bundleID];
    if ([e isKindOfClass:[NSDictionary class]]) return [e mutableCopy];
    if ([e isKindOfClass:[NSNumber class]]) return [@{ @"Enable": e } mutableCopy];
    return [NSMutableDictionary dictionary];
}

- (void)setEntry:(NSDictionary *)entry forBundleID:(NSString *)bundleID {
    if (bundleID.length == 0) return;
    self.prefs[bundleID] = [entry copy];
}

#pragma mark - Installed apps (LaunchServices, khong khai bao header rieng)

- (NSArray<NSDictionary *> *)installedApps {
    if (_appsCache) return _appsCache;

    NSMutableArray *apps = [NSMutableArray array];
    @try {
        Class wsClass = objc_getClass("LSApplicationWorkspace");
        if (!wsClass) { _appsCache = apps; return apps; }

        id ws = [wsClass performSelector:@selector(defaultWorkspace)];
        NSArray *list = [ws performSelector:@selector(allInstalledApplications)];
        if (![list isKindOfClass:[NSArray class]]) { _appsCache = apps; return apps; }

        NSSet *blocklist = [NSSet setWithArray:@[
            @"com.saurik.Cydia", @"org.coolstar.Sileo", @"org.coolstar.SileoStore",
            @"com.zodttd.Zebra", @"com.abstrakt.Installer", @"com.doregon.Installer",
            @"com.opa3346.TrollStore", @"xyz.saily.store", @"com.feather.store"
        ]];

        for (id proxy in list) {
            @autoreleasepool {
                if (![proxy respondsToSelector:@selector(applicationIdentifier)]) continue;
                NSString *bid = [proxy performSelector:@selector(applicationIdentifier)];
                if (![bid isKindOfClass:[NSString class]] || bid.length == 0) continue;

                NSString *name = [proxy respondsToSelector:@selector(localizedName)]
                               ? [proxy performSelector:@selector(localizedName)] : bid;
                if (![name isKindOfClass:[NSString class]] || name.length == 0) name = bid;

                if ([bid hasPrefix:@"com.apple."]) continue;
                if ([blocklist containsObject:bid]) continue;
                if ([proxy respondsToSelector:@selector(isHidden)] &&
                    [[proxy performSelector:@selector(isHidden)] boolValue]) continue;

                NSURL *bundleURL = [proxy respondsToSelector:@selector(bundleURL)]
                                 ? [proxy performSelector:@selector(bundleURL)] : nil;
                NSString *bpath = bundleURL.path.lowercaseString ?: @"";
                if ([bpath containsString:@"/system/"]) continue;
                if ([bpath containsString:@"/var/jb"]) continue;
                if ([bpath containsString:@"plugins/"] || [bpath containsString:@"privateframeworks"]) continue;

                BOOL fromAppStore = NO;
                NSBundle *appBundle = bundleURL ? [NSBundle bundleWithURL:bundleURL] : nil;
                if ([appBundle respondsToSelector:@selector(appStoreReceiptURL)]) {
                    NSURL *receipt = [appBundle performSelector:@selector(appStoreReceiptURL)];
                    if (receipt && [[NSFileManager defaultManager] fileExistsAtPath:receipt.path]) {
                        fromAppStore = YES;
                    }
                }

                [apps addObject:@{ @"id": bid, @"name": name, @"store": @(fromAppStore) }];
            }
        }

        [apps sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
            return [a[@"name"] compare:b[@"name"] options:NSCaseInsensitiveSearch];
        }];
    } @catch (NSException *e) {
        // Liệt kê app hỏng không được làm văng app cấu hình; trả về danh sách rút gọn.
    }
    _appsCache = apps;
    return apps;
}

@end
