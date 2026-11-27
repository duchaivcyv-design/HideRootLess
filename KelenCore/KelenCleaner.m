#import "Kelen_MasterSync.h"
#import <Foundation/Foundation.h>

// ============================================================================
// MO-DUN "DON VAR" AN TOAN (per-app CleanResidue):
// Chi don rac phat hien (cache trung tu khoa + khoa NSUserDefaults nghi van)
// NGAY TRONG container rieng cua ung dung hien tai.
// Tuyet doi KHONG dong: /var/jb, thu muc tweak (ellekit/libhooker/...), bundle .app,
// Library/Preferences (chi xoa tung khoa nghi van), Documents.
// ============================================================================

static NSArray<NSString *> *kelen_residue_keywords(void) {
    static NSArray *keys;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        keys = @[
            @"frida", @"cycript", @"jailbreak", @"jailbroken", @"rootless", @"jbroot",
            @"dopamine", @"palera1n", @"checkra1n", @"unc0ver", @"taurine", @"chimera",
            @"odyssey", @"electra", @"fugu15", @"xina", @"sileo", @"cydia", @"zebra",
            @"substrate", @"ellekit", @"libhooker", @"tweakinject", @"rocketbootstrap",
            @"substitute", @"dpkg", @"apt.", @"detect", @"detected", @"isrooted",
            @"rooted", @"debug", @"debugger", @"lldb", @"gdb", @"sshd", @"dropbear",
            @"suspect", @"suspicious", @"emulator", @"tamper", @"hook", @"bypass",
            @"roboto", @"safetycheck", @"integrity"
        ];
    });
    return keys;
}

static BOOL kelen_string_residue(NSString *text) {
    if (text.length == 0) return NO;
    NSString *s = text.lowercaseString;
    for (NSString *k in kelen_residue_keywords()) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

// Cac thu muc DUOC QUET (chan toi 2 cap). Khong quet Documents, khong quet Preferences.
static NSArray<NSString *> *kelen_scan_dirs(void) {
    NSString *home = NSHomeDirectory();
    return @[
        [home stringByAppendingPathComponent:@"Library/Caches"],
        NSTemporaryDirectory() ?: [home stringByAppendingPathComponent:@"tmp"]
    ];
}

// Duong dan bi cam tuyet doi (khong bao gio xoa, ke ca khi trung tu khoa)
static BOOL kelen_path_protected(NSString *path) {
    NSString *s = path.lowercaseString;
    NSArray *guards = @[
        @"/var/jb", @"/private/var/jb", @"/var/containers/bundle", @".app/",
        @"plugins/", @"frameworks/", @"privateframeworks/",
        @"/library/preferences", @"/documents/", @"/desktop", @"/var/lib/dpkg",
        @"/etc/apt", @"ellekit", @"libhooker", @"tweakinject", @"rocketbootstrap"
    ];
    for (NSString *g in guards) {
        if ([s containsString:g]) return YES;
    }
    return NO;
}

static void kelen_clean_files_in_dir(NSString *dir, NSUInteger *fileCount) {
    NSFileManager *fm = [NSFileManager defaultManager];
    BOOL isDir = NO;
    if (![fm fileExistsAtPath:dir isDirectory:&isDir] || !isDir) return;

    NSDirectoryEnumerator *enumerator = [fm enumeratorAtURL:[NSURL fileURLWithPath:dir]
                                   includingPropertiesForKeys:@[ NSURLIsDirectoryKey ]
                                                      options:NSDirectoryEnumerationSkipsHiddenFiles
                                                 errorHandler:nil];
    for (NSURL *url in enumerator) {
        // Chi xoa file; khong bao gio xoa thu muc
        NSNumber *isDirValue = nil;
        [url getResourceValue:&isDirValue forKey:NSURLIsDirectoryKey error:nil];
        if (isDirValue.boolValue) {
            [enumerator skipDescendants];
            continue;
        }
        NSString *path = url.path;
        if (kelen_path_protected(path)) continue;
        if (!kelen_string_residue(url.lastPathComponent)) continue;

        NSError *err = nil;
        if ([fm removeItemAtPath:path error:&err]) {
            (*fileCount)++;
            KELEN_LOG(@"Da xoa file rac: %@", path.lastPathComponent);
        } else {
            KELEN_LOG(@"Bo qua khong xoa duoc (an toan giu lai): %@", path);
        }
    }
}

static NSUInteger kelen_clean_userdefaults(void) {
    NSString *bid = [[NSBundle mainBundle] bundleIdentifier];
    if (bid.length == 0) return 0;
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSDictionary *domain = [ud persistentDomainForName:bid];
    if (domain.count == 0) return 0;

    NSMutableDictionary *kept = [NSMutableDictionary dictionary];
    NSUInteger removed = 0;
    for (NSString *key in domain) {
        if (kelen_string_residue(key)) {
            removed++;
            KELEN_LOG(@"Xoa khoa NSUserDefaults nghi van: %@", key);
        } else {
            kept[key] = domain[key];
        }
    }
    if (removed > 0) {
        [ud setPersistentDomain:kept forName:bid];
    }
    return removed;
}

void Kelen_RunResidueCleanup(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        @autoreleasepool {
            NSUInteger files = 0;
            for (NSString *dir in kelen_scan_dirs()) {
                kelen_clean_files_in_dir(dir, &files);
            }
            NSUInteger keys = kelen_clean_userdefaults();
            KELEN_LOG(@"Don var an toan hoan tat: %lu file cache, %lu khoa du lieu.",
                      (unsigned long)files, (unsigned long)keys);
        }
    });
}
