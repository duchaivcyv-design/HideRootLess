#import "Kelen_MasterSync.h"
#import <objc/runtime.h>
#import <string.h>
#import <stdlib.h>

// ============================================================================
// MO-DUN MOI TRUONG (env): gan bien moi truong lo (DYLD_*, MHL_*, Substrate...)
// va lo bo chung khoi [NSProcessInfo environment]. Khong tac dong file tren dia.
// ============================================================================

extern char **environ;

static IMP orig_processInfo_env = NULL;

static BOOL kelen_env_active(void) {
    return Kelen_BypassActive() && Kelen_ModuleActive(@"KelenHookEnv");
}

static BOOL kelen_env_key_forbidden(NSString *key) {
    if (key.length == 0) return NO;
    NSString *s = key.lowercaseString;
    NSArray *prefixes = @[
        @"dyld_", @"mhl_", @"ms_safe", @"substrate", @"ellekit", @"libhooker",
        @"tweakinject", @"rocketbootstrap", @"substitute", @"cycript", @"frida"
    ];
    for (NSString *p in prefixes) {
        if ([s hasPrefix:p]) return YES;
    }
    return NO;
}

// Gan gia tri bien moi truong C thanh rong (giu lai ten bien, khong sua mang con tro)
static void kelen_scrub_c_environ(void) {
    if (!kelen_env_active()) return;
    for (int i = 0; environ && environ[i]; i++) {
        char *entry = environ[i];
        char *eq = strchr(entry, '=');
        if (!eq) continue;
        NSString *key = [[NSString alloc] initWithBytes:entry
                                                  length:(NSUInteger)(eq - entry)
                                                encoding:NSUTF8StringEncoding];
        if (kelen_env_key_forbidden(key)) {
            eq[1] = '\0';
        }
    }
}

static NSDictionary *kelen_processInfo_environment(id self, SEL _cmd) {
    typedef NSDictionary *(*F)(id, SEL);
    NSDictionary *env = ((F)orig_processInfo_env)(self, _cmd);
    if (!kelen_env_active() || env.count == 0) return env;
    NSMutableDictionary *m = [env mutableCopy];
    for (NSString *key in [m allKeys]) {
        if (kelen_env_key_forbidden(key)) {
            [m removeObjectForKey:key];
        }
    }
    return m;
}

void Init_KEnvShield(void) {
    kelen_scrub_c_environ();

    Class cls = objc_getClass("NSProcessInfo");
    if (!cls) return;
    Method m = class_getInstanceMethod(cls, @selector(environment));
    if (m) {
        orig_processInfo_env = method_getImplementation(m);
        method_setImplementation(m, (IMP)kelen_processInfo_environment);
    }
}
