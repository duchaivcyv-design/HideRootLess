#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import "../Kelen_MasterSync.h"
#import "KelenStrings.h"
#import "KelenAppDetailController.h"

// Danh sach ung dung nguoi dung cai (App Store / IPA) qua LaunchServices.
// Loai bo: app he thong (com.apple, /System), app khong co data container,
// app an, va cac kho tinh khai (Cydia/Sileo/Zebra/TrollStore...).
@interface LSApplicationWorkspace : NSObject
+ (id)defaultWorkspace;
- (NSArray *)allInstalledApplications;
@end

@interface LSApplicationProxy : NSObject
@property (nonatomic, readonly) NSString *applicationIdentifier;
@property (nonatomic, readonly) NSString *localizedName;
@property (nonatomic, readonly) NSURL *bundleURL;
@property (nonatomic, readonly) NSURL *dataContainerURL;
@end

// PSGroupCell / PSSwitchCell / PSLinkCell lay tu <Preferences/PSSpecifier.h> (PSCellType enum),
// khong khai bao lai o day de tranh loi "redeclared as different kind of symbol" tren Theos CI.

@interface HideAppController : PSListController
+ (NSArray *)presets;
@end

@interface HideAppController ()
@property (nonatomic, strong) NSMutableDictionary *prefs;
@property (nonatomic, strong) NSArray *userApps;
@property (nonatomic, strong) NSMutableArray *specifiers;
@end

@implementation HideAppController

#pragma mark - Prefs

- (NSMutableDictionary *)prefs {
    if (!_prefs) {
        _prefs = [[NSDictionary dictionaryWithContentsOfFile:KELEN_PREFS_PATH] mutableCopy] ?: [NSMutableDictionary dictionary];
    }
    return _prefs;
}

- (void)savePrefs {
    [self.prefs writeToFile:KELEN_PREFS_PATH atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         KELEN_RELOAD_NOTIFY, NULL, NULL, YES);
}

#pragma mark - Presets (shared)

+ (NSArray *)presets {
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

- (NSDictionary *)presetForId:(NSString *)pid {
    for (NSDictionary *p in [[self class] presets]) {
        if ([p[@"id"] isEqualToString:pid]) return p;
    }
    return nil;
}

#pragma mark - App list filter

- (NSSet *)storeBlocklist {
    return [NSSet setWithArray:@[
        @"com.saurik.Cydia", @"org.coolstar.Sileo", @"org.coolstar.SileoStore",
        @"com.zodttd.Zebra", @"com.abstrakt.Installer", @"com.doregon.Installer",
        @"com.opa3346.TrollStore", @"xyz.saily.store", @"com.feather.store"
    ]];
}

- (NSArray *)userApps {
    if (_userApps) return _userApps;
    NSMutableArray *apps = [NSMutableArray array];
    Class wsClass = objc_getClass("LSApplicationWorkspace");
    if (wsClass) {
        id ws = [wsClass performSelector:@selector(defaultWorkspace)];
        NSArray *list = [ws performSelector:@selector(allInstalledApplications)];
        for (id proxy in list) {
            NSString *bid = [proxy performSelector:@selector(applicationIdentifier)];
            NSString *name = [proxy performSelector:@selector(localizedName)];
            if (bid.length == 0 || name.length == 0) continue;
            if ([bid hasPrefix:@"com.apple."]) continue;                 // app he thong Apple
            if ([[self storeBlocklist] containsObject:bid]) continue;    // kho tinh khai

            if ([proxy respondsToSelector:@selector(isHidden)] && [proxy performSelector:@selector(isHidden)]) continue;

            NSURL *bundleURL = [proxy performSelector:@selector(bundleURL)];
            NSString *bpath = bundleURL.path.lowercaseString ?: @"";
            if ([bpath containsString:@"/system/"]) continue;            // bung he thong
            if ([bpath containsString:@"/var/jb"]) continue;              // app trong phan rootless
            if ([bpath containsString:@"plugins/"] || [bpath containsString:@"privateframeworks"]) continue;

            NSURL *dataURL = [proxy respondsToSelector:@selector(dataContainerURL)]
                           ? [proxy performSelector:@selector(dataContainerURL)] : nil;
            if (!dataURL) continue;                                       // khong co container du lieu => app he thong

            BOOL fromAppStore = NO;
            NSBundle *appBundle = [NSBundle bundleWithURL:bundleURL];
            NSURL *receipt = [appBundle performSelector:@selector(appStoreReceiptURL)];
            if (receipt && [[NSFileManager defaultManager] fileExistsAtPath:receipt.path]) {
                fromAppStore = YES;
            }

            [apps addObject:@{ @"id": bid, @"name": name, @"store": @(fromAppStore) }];
        }
        [apps sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
            return [a[@"name"] compare:b[@"name"] options:NSCaseInsensitiveSearch];
        }];
    }
    _userApps = apps;
    return _userApps;
}

- (NSString *)subtitleForApp:(NSDictionary *)app {
    id entry = self.prefs[app[@"id"]];
    BOOL enable = NO, clean = NO;
    if ([entry isKindOfClass:[NSDictionary class]]) {
        enable = [entry[@"Enable"] boolValue];
        clean = [entry[@"CleanResidue"] boolValue];
    } else if ([entry isKindOfClass:[NSNumber class]]) {
        enable = [entry boolValue];
    }
    NSMutableArray *parts = [NSMutableArray array];
    [parts addObject:enable ? [KelenStrings t:@"stateOn"] : [KelenStrings t:@"stateOff"]];
    [parts addObject:clean ? [KelenStrings t:@"cleanOn"] : [KelenStrings t:@"cleanOff"]];
    [parts addObject:[app[@"store"] boolValue] ? [KelenStrings t:@"sourceAppStore"] : [KelenStrings t:@"sourceSideload"]];
    return [parts componentsJoinedByString:@"  •  "];
}

#pragma mark - Specifiers

- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *specs = [NSMutableArray array];

    // 1) Cong tac tong
    PSSpecifier *masterGroup = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"masterLabel"]
                                                               target:self set:nil get:nil detail:Nil
                                                                cell:PSGroupCell edit:Nil];
    [masterGroup setProperty:[KelenStrings t:@"masterFooter"] forKey:@"footerText"];
    [specs addObject:masterGroup];

    PSSpecifier *master = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"masterLabel"]
                                                          target:self set:@selector(setMaster:specifier:) get:@selector(getMaster:) detail:Nil
                                                             cell:PSSwitchCell edit:Nil];
    [master setProperty:@"KelenMasterSwitch" forKey:@"key"];
    [specs addObject:master];

    // 2) Preset bao mat nhanh
    PSSpecifier *presetGroup = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"presetHeader"]
                                                               target:self set:nil get:nil detail:Nil
                                                                cell:PSGroupCell edit:Nil];
    [specs addObject:presetGroup];

    for (NSDictionary *p in [[self class] presets]) {
        PSSpecifier *sp = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:p[@"title"]]
                                                          target:self set:@selector(setPreset:specifier:) get:@selector(getPreset:) detail:Nil
                                                             cell:PSSwitchCell edit:Nil];
        [sp setProperty:p[@"id"] forKey:@"preset"];
        [specs addObject:sp];
    }

    // 3) Danh sach app nguoi dung: tung mot dong mo man hinh chi tiet 3 muc
    PSSpecifier *appGroup = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"appsHeader"]
                                                           target:self set:nil get:nil detail:Nil
                                                            cell:PSGroupCell edit:Nil];
    [appGroup setProperty:[KelenStrings t:@"appsFooter"] forKey:@"footerText"];
    [specs addObject:appGroup];

    for (NSDictionary *app in self.userApps) {
        PSSpecifier *as = [PSSpecifier preferenceSpecifierNamed:app[@"name"]
                                                         target:self set:nil get:nil
                                                          detail:[KelenAppDetailController class]
                                                            cell:PSLinkCell edit:Nil];
        [as setProperty:app[@"id"] forKey:@"identifier"];
        [as setProperty:app[@"name"] forKey:@"name"];
        [as setProperty:[self subtitleForApp:app] forKey:@"subtitleText"];
        [specs addObject:as];
    }

    PSSpecifier *hint = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"readyHint"]
                                                        target:self set:nil get:nil detail:Nil
                                                         cell:PSGroupCell edit:Nil];
    [specs addObject:hint];

    _specifiers = specs;
    return _specifiers;
}

#pragma mark - Master

- (id)getMaster:(PSSpecifier *)specifier {
    id v = self.prefs[@"KelenMasterSwitch"];
    return v ?: @YES;
}
- (void)setMaster:(id)value specifier:(PSSpecifier *)specifier {
    self.prefs[@"KelenMasterSwitch"] = value;
    [self savePrefs];
}

#pragma mark - Presets

- (id)getPreset:(PSSpecifier *)specifier {
    NSString *pid = [specifier propertyForKey:@"preset"];
    NSDictionary *cfg = [self presetForId:pid][@"keys"];
    for (NSString *key in cfg) {
        id v = self.prefs[key];
        BOOL expected = [cfg[key] boolValue];
        BOOL actual = v ? [v boolValue] : YES;
        if (expected != actual) return @NO;
    }
    return @YES;
}

- (void)setPreset:(id)value specifier:(PSSpecifier *)specifier {
    NSString *pid = [specifier propertyForKey:@"preset"];
    NSDictionary *cfg = [self presetForId:pid][@"keys"];
    BOOL on = [value boolValue];
    for (NSString *key in cfg) {
        BOOL expected = [cfg[key] boolValue];
        self.prefs[key] = @(on ? expected : NO);
    }
    [self savePrefs];
    [self reloadSpecifiers];
}

@end
