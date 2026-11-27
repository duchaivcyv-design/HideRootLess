#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <mach-o/dyld.h>
#import <dlfcn.h>
#import <string.h>

// ============================================================================
// MO-DUN DYLD: an danh sach thu vien da nap (dylib tweak) khoi app quet hinh anh.
// ============================================================================

static const char *(*orig_dyld_image_name)(uint32_t);
static uint32_t   (*orig_dyld_image_count)(void);
static int        (*orig_NSIsSymbolNameDefined)(const char *);
static void      *(*orig_dlopen)(const char *, int);
static void      *(*orig_dlsym)(void *, const char *);
static int        (*orig_dladdr)(const void *, Dl_info *);

static BOOL kelen_dyld_active(void) {
    return Kelen_BypassActive() && Kelen_ModuleActive(@"KelenHookDyld");
}

static BOOL kelen_image_forbidden(const char *imageName) {
    if (!imageName) return NO;
    NSString *s = [[NSString stringWithUTF8String:imageName] lowercaseString];
    if (s.length == 0) return NO;
    NSArray *keys = @[
        @"mobilesubstrate", @"cydiasubstrate", @"substrate", @"ellekit", @"libhooker",
        @"tweakinject", @"rocketbootstrap", @"cephei", @"substitute",
        @"cydia", @"sileo", @"zebra", @"com.saurik", @"kelenbypass", @"deepbypass"
    ];
    for (NSString *k in keys) { if ([s containsString:k]) return YES; }
    return NO;
}

static const char *r_dyld_image_name(uint32_t idx) {
    const char *name = orig_dyld_image_name(idx);
    if (kelen_dyld_active() && kelen_image_forbidden(name)) {
        return "/usr/lib/system/libsystem_kernel.dylib";
    }
    return name;
}

static uint32_t r_dyld_image_count(void) {
    // Giu nguyen so luong de chi muc khong bi lech; ten anh da duoc loc o tren.
    return orig_dyld_image_count();
}

static int r_NSIsSymbolNameDefined(const char *symbol) {
    if (kelen_dyld_active() && symbol) {
        NSString *s = [[NSString stringWithUTF8String:symbol] lowercaseString];
        for (NSString *k in @[@"mshook", @"hookmessageex", @"lhhook", @"%", @"ellekit_", @"rocketbootstrap"]) {
            if ([s containsString:k]) return 0;
        }
    }
    return orig_NSIsSymbolNameDefined(symbol);
}

static void *r_dlopen(const char *path, int mode) {
    if (kelen_dyld_active() && kelen_image_forbidden(path)) {
        return NULL;
    }
    return orig_dlopen(path, mode);
}

// Chan dlsym() tra ve con tro cac symbol cua hook framework / cong cu jailbreak.
static BOOL kelen_symbol_forbidden(const char *symbol) {
    if (!symbol) return NO;
    NSString *s = [[NSString stringWithUTF8String:symbol] lowercaseString];
    for (NSString *k in @[@"mshook", @"hookmessage", @"lhhook", @"ellekit_",
                          @"rocketbootstrap", @"libhooker", @"substitute",
                          @"cycript", @"frida", @"%", @"_logos"]) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

static void *r_dlsym(void *handle, const char *symbol) {
    if (kelen_dyld_active() && kelen_symbol_forbidden(symbol)) {
        return NULL;
    }
    return orig_dlsym(handle, symbol);
}

static int r_dladdr(const void *addr, Dl_info *info) {
    int ret = orig_dladdr(addr, info);
    if (ret == 0 || !kelen_dyld_active()) return ret;
    if (info && kelen_image_forbidden(info->dli_fname)) {
        info->dli_fname = "/usr/lib/system/libsystem_kernel.dylib";
        info->dli_sname = NULL;
    }
    return ret;
}

void Init_KDyld(void) {
    struct rebinding r[] = {
        {"_dyld_get_image_name",   (void *)r_dyld_image_name,   (void **)&orig_dyld_image_name},
        {"_dyld_image_count",      (void *)r_dyld_image_count,    (void **)&orig_dyld_image_count},
        {"NSIsSymbolNameDefined",  (void *)r_NSIsSymbolNameDefined, (void **)&orig_NSIsSymbolNameDefined},
        {"dlopen",                 (void *)r_dlopen,            (void **)&orig_dlopen},
        {"dlsym",                  (void *)r_dlsym,             (void **)&orig_dlsym},
        {"dladdr",                 (void *)r_dladdr,            (void **)&orig_dladdr}
    };
    rebind_symbols(r, sizeof(r) / sizeof(r[0]));
}
