#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <string.h>

// ============================================================================
// MO-DUN LOC TREN CHUOI: chan app quet strstr/strcmp tim tu khoa jailbreak trong bo nho.
// ============================================================================

static char * (*orig_strstr)(const char *big, const char *little);
static int    (*orig_strcmp)(const char *s1, const char *s2);
static int    (*orig_strcasecmp)(const char *s1, const char *s2);
static int    (*orig_strncmp)(const char *s1, const char *s2, size_t n);

static BOOL kelen_str_active(void) {
    return Kelen_BypassActive() && Kelen_ModuleActive(@"KelenHookStrings");
}

static NSArray<NSString *> *kelen_forbidden_keywords(void) {
    static NSArray *keys;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        keys = [[NSArray alloc] initWithArray:@[
            @"/var/jb", @"/private/var/jb", @"jbroot", @"rootless", @"roothide",
            @"jailbreak", @"jailbroken", @"cydia", @"sileo", @"zebra", @"installer",
            @"substitute", @"ellekit", @"libellekit", @"libhooker", @"tweakinject",
            @"mobilesubstrate", @"cydiasubstrate", @"rocketbootstrap", @"cephei",
            @"/usr/bin/apt", @"dpkg", @"basebin",
            @"sshd", @"dropbear", @"palera1n", @"dopamine", @"checkra1n", @"unc0ver",
            @"taurine", @"chimera", @"odyssey", @"electra", @"fugu15", @"xina",
            @"frida", @"cycript", @"chomper", @"procursus", @"filza", @"newterm",
            @"debugserver", @"lldb", @"gdb", @"amfi_get_out", @"boot-args",
            @"trollstore", @"safemode", @"substrate"
        ]];
    });
    return keys;
}

static BOOL kelen_text_forbidden(const char *text) {
    if (!text) return NO;
    NSString *s = [[NSString stringWithUTF8String:text] lowercaseString];
    for (NSString *k in kelen_forbidden_keywords()) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

static char *r_strstr(const char *big, const char *little) {
    if (kelen_str_active() && kelen_text_forbidden(little)) return NULL;
    return orig_strstr(big, little);
}

static int r_strcmp(const char *s1, const char *s2) {
    if (kelen_str_active() && (kelen_text_forbidden(s1) || kelen_text_forbidden(s2))) {
        return -1;
    }
    return orig_strcmp(s1, s2);
}

static int r_strcasecmp(const char *s1, const char *s2) {
    if (kelen_str_active() && (kelen_text_forbidden(s1) || kelen_text_forbidden(s2))) {
        return -1;
    }
    return orig_strcasecmp(s1, s2);
}

static int r_strncmp(const char *s1, const char *s2, size_t n) {
    if (kelen_str_active() && (kelen_text_forbidden(s1) || kelen_text_forbidden(s2))) {
        return -1;
    }
    return orig_strncmp(s1, s2, n);
}

void Init_KSearchStrings(void) {
    struct rebinding r[] = {
        {"strstr",    (void *)r_strstr,    (void **)&orig_strstr},
        {"strcmp",    (void *)r_strcmp,    (void **)&orig_strcmp},
        {"strcasecmp",(void *)r_strcasecmp,(void **)&orig_strcasecmp},
        {"strncmp",   (void *)r_strncmp,   (void **)&orig_strncmp}
    };
    rebind_symbols(r, sizeof(r) / sizeof(r[0]));
}
