#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import "../Kelen_MasterSync.h"
#import "KelenStrings.h"

// Danh sach ung dung da cai (LaunchServices API, tu duy tren iOS 15-18)
@interface LSApplicationWorkspace : NSObject
+ (id)defaultWorkspace;
- (NSArray *)allInstalledApplications;
@end

@interface LSApplicationProxy : NSObject
@property (nonatomic, readonly) NSString *applicationIdentifier;
@property (nonatomic, readonly) NSString *localizedName;
@end

// Khai bao lop controller chinh truoc class extension.
@interface HideAppController : PSListController
@end

@interface HideAppController ()
@property (nonatomic, strong) NSMutableDictionary *prefs;
@property (nonatomic, strong) NSArray *installedApps;
@end

@implementation HideAppController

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

- (NSArray *)installedApps {
    if (_installedApps) return _installedApps;
    NSMutableArray *apps = [NSMutableArray array];
    Class wsClass = objc_getClass("LSApplicationWorkspace");
    if (wsClass) {
        id ws = [wsClass performSelector:@selector(defaultWorkspace)];
        NSArray *list = [ws performSelector:@selector(allInstalledApplications)];
        for (id proxy in list) {
            NSString *bid = [proxy performSelector:@selector(applicationIdentifier)];
            NSString *name = [proxy performSelector:@selector(localizedName)];
            if (bid && name && ![bid hasPrefix:@"com.apple."]) {
                [apps addObject:@{ @"id": bid, @"name": name }];
            }
        }
        [apps sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
            return [a[@"name"] compare:b[@"name"] options:NSCaseInsensitiveSearch];
        }];
    }
    _installedApps = apps;
    return _installedApps;
}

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

    NSArray *presets = @[
        @{ @"id": @"Standard", @"title": @"presetStandard", @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @NO, @"KelenHookSysctl": @NO, @"KelenHookObjC": @NO, @"KelenHookStrings": @NO } },
        @{ @"id": @"Balanced", @"title": @"presetBalanced", @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @NO, @"KelenHookStrings": @NO } },
        @{ @"id": @"Maximum",  @"title": @"presetMaximum",  @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @YES, @"KelenHookStrings": @YES } },
        @{ @"id": @"Stealth",  @"title": @"presetStealth",  @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @YES, @"KelenHookStrings": @YES, @"KelenEnableDebugLogs": @NO } }
    ];
    for (NSDictionary *p in presets) {
        PSSpecifier *sp = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:p[@"title"]]
                                                          target:self set:@selector(setPreset:specifier:) get:@selector(getPreset:) detail:Nil
                                                             cell:PSSwitchCell edit:Nil];
        [sp setProperty:p[@"id"] forKey:@"preset"];
        [specs addObject:sp];
    }

    // 3) Danh sach ung dung chon tung app
    PSSpecifier *appGroup = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"appsHeader"]
                                                           target:self set:nil get:nil detail:Nil
                                                            cell:PSGroupCell edit:Nil];
    [appGroup setProperty:[KelenStrings t:@"appsFooter"] forKey:@"footerText"];
    [specs addObject:appGroup];

    for (NSDictionary *app in self.installedApps) {
        PSSpecifier *as = [PSSpecifier preferenceSpecifierNamed:app[@"name"]
                                                         target:self set:@selector(setApp:specifier:) get:@selector(getApp:) detail:Nil
                                                            cell:PSSwitchCell edit:Nil];
        [as setProperty:app[@"id"] forKey:@"identifier"];
        [as setProperty:app[@"id"] forKey:@"key"];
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

- (NSDictionary *)presetForId:(NSString *)pid {
    for (NSDictionary *p in @[
        @{ @"id": @"Standard", @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @NO, @"KelenHookSysctl": @NO, @"KelenHookObjC": @NO, @"KelenHookStrings": @NO } },
        @{ @"id": @"Balanced", @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @NO, @"KelenHookStrings": @NO } },
        @{ @"id": @"Maximum",  @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @YES, @"KelenHookStrings": @YES } },
        @{ @"id": @"Stealth",  @"keys": @{ @"KelenHookAntiDebug": @YES, @"KelenHookFileSystem": @YES, @"KelenHookDyld": @YES, @"KelenHookSysctl": @YES, @"KelenHookObjC": @YES, @"KelenHookStrings": @YES, @"KelenEnableDebugLogs": @NO } }
    ]) {
        if ([p[@"id"] isEqualToString:pid]) return p;
    }
    return nil;
}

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

#pragma mark - Per-app switches

- (id)getApp:(PSSpecifier *)specifier {
    NSString *bid = [specifier propertyForKey:@"identifier"];
    id entry = self.prefs[bid];
    if ([entry isKindOfClass:[NSNumber class]]) return entry;
    if ([entry isKindOfClass:[NSDictionary class]]) return entry[@"Enable"] ?: @NO;
    return @NO;
}

- (void)setApp:(id)value specifier:(PSSpecifier *)specifier {
    NSString *bid = [specifier propertyForKey:@"identifier"];
    if (!bid) return;
    // Ghi dang dict {Enable}; tweak KelenGate doc ca NSNumber lan dict nay.
    NSMutableDictionary *detail = [NSMutableDictionary dictionary];
    if ([self.prefs[bid] isKindOfClass:[NSDictionary class]]) {
        [detail addEntriesFromDictionary:self.prefs[bid]];
    }
    detail[@"Enable"] = value;
    self.prefs[bid] = detail;
    [self savePrefs];
}

@end
