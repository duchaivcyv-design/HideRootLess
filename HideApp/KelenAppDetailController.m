#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import "../Kelen_MasterSync.h"
#import "KelenStrings.h"
#import "KelenAppDetailController.h"

// Man hinh chi tiet tung ung dung (kiểu roothide):
//   Muc 1 - Ẩn app (cong tac Enable)
//   Muc 2 - Dọn var an toan (tu dong khi mo + don ngay trong container)
//   Muc 3 - Cài đặt mô-đun riêng cho app (ghi đè cấp toàn cục)

@interface LSApplicationWorkspace : NSObject
+ (id)defaultWorkspace;
- (NSArray *)allInstalledApplications;
@end

@interface LSApplicationProxy : NSObject
@property (nonatomic, readonly) NSString *applicationIdentifier;
@property (nonatomic, readonly) NSString *localizedName;
@property (nonatomic, readonly) NSURL *dataContainerURL;
@end

// PSGroupCell / PSSwitchCell / PSButtonCell lay tu <Preferences/PSSpecifier.h> (PSCellType enum),
// khong khai bao lai o day de tranh loi redeclared tren Theos CI.

@interface KelenAppDetailController ()
@property (nonatomic, readwrite, copy) NSString *bundleID;
@property (nonatomic, strong) NSMutableDictionary *prefs;
@property (nonatomic, strong) NSMutableDictionary *appEntry;
@property (nonatomic, strong) NSMutableArray *specifiers;
@end

@implementation KelenAppDetailController

#pragma mark - Load config

- (NSMutableDictionary *)prefs {
    if (!_prefs) {
        _prefs = [[NSDictionary dictionaryWithContentsOfFile:KELEN_PREFS_PATH] mutableCopy] ?: [NSMutableDictionary dictionary];
    }
    return _prefs;
}

- (NSMutableDictionary *)appEntry {
    if (_appEntry) return _appEntry;
    id existing = self.prefs[self.bundleID];
    if ([existing isKindOfClass:[NSDictionary class]]) {
        _appEntry = [existing mutableCopy];
    } else if ([existing isKindOfClass:[NSNumber class]]) {
        _appEntry = [NSMutableDictionary dictionaryWithDictionary:@{ @"Enable": existing }];
    } else {
        _appEntry = [NSMutableDictionary dictionary];
    }
    return _appEntry;
}

- (void)savePrefs {
    if (self.bundleID) {
        self.prefs[self.bundleID] = [self.appEntry copy];
    }
    [self.prefs writeToFile:KELEN_PREFS_PATH atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         KELEN_RELOAD_NOTIFY, NULL, NULL, YES);
}

- (void)viewDidLoad {
    [super viewDidLoad];
    id spec = [self specifier];
    self.bundleID = [spec propertyForKey:@"identifier"];
    NSString *name = [spec propertyForKey:@"name"];
    self.title = name ?: self.bundleID;
}

#pragma mark - Module keys

- (NSArray *)moduleKeys {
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

#pragma mark - Specifiers

- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *specs = [NSMutableArray array];

    // Muc 1: An app
    PSSpecifier *bypassGroup = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"detailBypassGroup"]
                                                               target:self set:nil get:nil detail:Nil
                                                                cell:PSGroupCell edit:Nil];
    [bypassGroup setProperty:[KelenStrings t:@"detailBypassFooter"] forKey:@"footerText"];
    [specs addObject:bypassGroup];

    PSSpecifier *enable = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"detailBypassSwitch"]
                                                          target:self set:@selector(setEnable:specifier:) get:@selector(getEnable:) detail:Nil
                                                             cell:PSSwitchCell edit:Nil];
    [specs addObject:enable];

    // Muc 2: Don var an toan
    PSSpecifier *cleanGroup = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"detailCleanGroup"]
                                                               target:self set:nil get:nil detail:Nil
                                                                cell:PSGroupCell edit:Nil];
    [cleanGroup setProperty:[KelenStrings t:@"cleanFooter"] forKey:@"footerText"];
    [specs addObject:cleanGroup];

    PSSpecifier *cleanSwitch = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"cleanSwitch"]
                                                          target:self set:@selector(setClean:specifier:) get:@selector(getClean:) detail:Nil
                                                             cell:PSSwitchCell edit:Nil];
    [specs addObject:cleanSwitch];

    PSSpecifier *cleanButton = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"cleanButton"]
                                                               target:self set:@selector(cleanNow:) get:nil detail:Nil
                                                                cell:PSButtonCell edit:Nil];
    [cleanButton setProperty:[KelenStrings t:@"cleanManualFooter"] forKey:@"footerText"];
    [specs addObject:cleanButton];

    // Muc 3: Cai dat mo-dun
    PSSpecifier *moduleGroup = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:@"detailModuleGroup"]
                                                               target:self set:nil get:nil detail:Nil
                                                                cell:PSGroupCell edit:Nil];
    [moduleGroup setProperty:[KelenStrings t:@"moduleFooter"] forKey:@"footerText"];
    [specs addObject:moduleGroup];

    for (NSDictionary *m in [self moduleKeys]) {
        PSSpecifier *sp = [PSSpecifier preferenceSpecifierNamed:[KelenStrings t:m[@"title"]]
                                                          target:self set:@selector(setModule:specifier:) get:@selector(getModule:) detail:Nil
                                                             cell:PSSwitchCell edit:Nil];
        [sp setProperty:m[@"key"] forKey:@"key"];
        [specs addObject:sp];
    }

    _specifiers = specs;
    return _specifiers;
}

#pragma mark - Section 1: Enable

- (id)getEnable:(PSSpecifier *)specifier {
    id v = self.appEntry[@"Enable"];
    return v ?: @NO;
}

- (void)setEnable:(id)value specifier:(PSSpecifier *)specifier {
    self.appEntry[@"Enable"] = value;
    [self savePrefs];
}

#pragma mark - Section 2: Clean residue

- (id)getClean:(PSSpecifier *)specifier {
    id v = self.appEntry[@"CleanResidue"];
    return v ?: @NO;
}

- (void)setClean:(id)value specifier:(PSSpecifier *)specifier {
    self.appEntry[@"CleanResidue"] = value;
    [self savePrefs];
}

- (NSURL *)dataContainerForCurrentApp {
    Class wsClass = objc_getClass("LSApplicationWorkspace");
    if (!wsClass || self.bundleID.length == 0) return nil;
    id ws = [wsClass performSelector:@selector(defaultWorkspace)];
    for (id proxy in [ws performSelector:@selector(allInstalledApplications)]) {
        NSString *bid = [proxy performSelector:@selector(applicationIdentifier)];
        if ([bid isEqualToString:self.bundleID]) {
            if ([proxy respondsToSelector:@selector(dataContainerURL)]) {
                return [proxy performSelector:@selector(dataContainerURL)];
            }
            return nil;
        }
    }
    return nil;
}

- (NSArray<NSString *> *)cleanKeywords {
    return @[
        @"frida", @"cycript", @"jailbreak", @"jailbroken", @"rootless", @"jbroot",
        @"dopamine", @"palera1n", @"checkra1n", @"unc0ver", @"sileo", @"cydia",
        @"zebra", @"substrate", @"ellekit", @"libhooker", @"tweakinject",
        @"rocketbootstrap", @"substitute", @"debugger", @"lldb", @"gdb", @"sshd",
        @"detect", @"detected", @"tamper", @"suspect", @"emulator", @"roboto"
    ];
}

- (BOOL)nameMatchesResidue:(NSString *)name {
    NSString *s = name.lowercaseString;
    for (NSString *k in [self cleanKeywords]) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

- (BOOL)pathIsProtected:(NSString *)path container:(NSString *)container {
    if (![path hasPrefix:container]) return YES;              // thoat ra ngoai container: tu choi
    NSString *s = path.lowercaseString;
    NSArray *guards = @[
        @".app/", @"/plugins/", @"frameworks/", @"privateframeworks/",
        @"/library/preferences", @"/documents/", @"/var/jb", @"/bundle/",
        @"ellekit", @"libhooker", @"tweakinject"
    ];
    for (NSString *g in guards) {
        if ([s containsString:g]) return YES;
    }
    return NO;
}

- (void)cleanNow:(PSSpecifier *)specifier {
    NSURL *containerURL = [self dataContainerForCurrentApp];
    NSString *container = containerURL.path;
    if (container.length == 0) {
        [self showAlertTitle:[KelenStrings t:@"cleanDoneTitle"]
                      message:[KelenStrings t:@"cleanNoContainer"]];
        return;
    }

    NSFileManager *fm = [NSFileManager defaultManager];
    NSUInteger fileCount = 0;
    NSArray *dirs = @[
        [container stringByAppendingPathComponent:@"Library/Caches"],
        [container stringByAppendingPathComponent:@"tmp"]
    ];

    for (NSString *dir in dirs) {
        BOOL isDir = NO;
        if (![fm fileExistsAtPath:dir isDirectory:&isDir] || !isDir) continue;
        NSDirectoryEnumerator *enumerator = [fm enumeratorAtPath:dir];
        NSString *relative;
        while ((relative = [enumerator nextObject])) {
            NSString *full = [dir stringByAppendingPathComponent:relative];
            BOOL dirFlag = NO;
            if ([fm fileExistsAtPath:full isDirectory:&dirFlag] && dirFlag) continue; // chi xoa file
            if ([self pathIsProtected:full container:container]) continue;
            if (![self nameMatchesResidue:relative.lastPathComponent]) continue;
            NSError *err = nil;
            if ([fm removeItemAtPath:full error:&err]) fileCount++;
        }
    }

    // Don khoa nghi van trong NSUserDefaults plist (khong xoa ca file plist)
    NSUInteger keyCount = 0;
    NSString *plistPath = [container stringByAppendingPathComponent:
        [NSString stringWithFormat:@"Library/Preferences/%@.plist", self.bundleID]];
    NSMutableDictionary *plist = [NSMutableDictionary dictionaryWithContentsOfFile:plistPath];
    if (plist.count > 0) {
        NSMutableArray *toRemove = [NSMutableArray array];
        for (NSString *key in plist) {
            if ([self nameMatchesResidue:key]) [toRemove addObject:key];
        }
        for (NSString *key in toRemove) {
            [plist removeObjectForKey:key];
            keyCount++;
        }
        if (keyCount > 0) [plist writeToFile:plistPath atomically:YES];
    }

    NSString *message;
    if (fileCount == 0 && keyCount == 0) {
        message = [KelenStrings t:@"cleanNothing"];
    } else {
        message = [NSString stringWithFormat:[KelenStrings t:@"cleanFilesFormat"],
                   (unsigned long)fileCount, (unsigned long)keyCount];
    }
    [self showAlertTitle:[KelenStrings t:@"cleanDoneTitle"] message:message];
}

- (void)showAlertTitle:(NSString *)title message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - Section 3: Per-app module overrides

- (id)getModule:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    id local = self.appEntry[key];
    if (local != nil) return local;
    id global = self.prefs[key];
    return global ?: @YES;
}

- (void)setModule:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    self.appEntry[key] = value;
    [self savePrefs];
}

@end
