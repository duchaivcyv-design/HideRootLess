#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <objc/runtime.h>
#import <string.h>
#import <stdlib.h>

// ============================================================================
// MO-DUN MOI TRUONG (env): gan bien moi truong lo (DYLD_*, MHL_*, Substrate...)
// va lo bo chung khoi [NSProcessInfo environment]. Khong tac dong file tren dia.
// ============================================================================

extern char **environ;

static IMP orig_processInfo_env = NULL;
static char *(*orig_getenv)(const char *);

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

// getenv(): app con doc tung bien moi truong qua API nay sau khi environ da gan rong.
static char *r_getenv(const char *name) {
    if (kelen_env_active() && name &&
        kelen_env_key_forbidden([NSString stringWithUTF8String:name])) {
        return NULL;
    }
    return orig_getenv(name);
}

void Init_KEnvShield(void) {
    kelen_scrub_c_environ();

    struct rebinding env_reb[] = {
        {"getenv", (void *)r_getenv, (void **)&orig_getenv}
    };
    rebind_symbols(env_reb, sizeof(env_reb) / sizeof(env_reb[0]));

    Class cls = objc_getClass("NSProcessInfo");
    if (!cls) return;
    Method m = class_getInstanceMethod(cls, @selector(environment));
    if (m) {
        orig_processInfo_env = method_getImplementation(m);
        method_setImplementation(m, (IMP)kelen_processInfo_environment);
    }
}
