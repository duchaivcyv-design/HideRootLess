#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <objc/runtime.h>
#import <UIKit/UIKit.h>

// ============================================================================
// MO-DUN OBJ-C: chan NSFileManager kiem tra duong dan jailbreak (app quet bang
// [NSFileManager defaultManager] thay vi goi C API truc tiep); bo doc file duong
// cam qua NSData/NSString; chan mo URL scheme cua kho tinh khai (cydia://...);
// chan NSURL checkResourceIsReachable, liet ke thu muc kieu URL, va tra nil khi
// app tra cuu class cua hook framework qua objc_getClass.
// ============================================================================

static IMP imp_exists = NULL;
static IMP imp_existsDir = NULL;
static IMP imp_attrs = NULL;
static IMP imp_contents = NULL;
static IMP imp_enumerator = NULL;
static IMP imp_subpaths = NULL;
static IMP imp_dataFile = NULL;
static IMP imp_stringFile = NULL;
static IMP imp_canOpen = NULL;
static IMP imp_urlReach = NULL;
static IMP imp_contentsURL = NULL;
static IMP imp_enumURL = NULL;

static Class (*orig_objc_getClass)(const char *);
static Class (*orig_objc_lookUpClass)(const char *);

static BOOL kelen_objc_active(void) {
    return Kelen_BypassActive() && Kelen_ModuleActive(@"KelenHookObjC");
}

static BOOL kelen_objc_forbidden(NSString *path) {
    if (path.length == 0) return NO;
    NSString *s = path.lowercaseString;
    NSArray *keys = @[
        @"/var/jb", @"/private/var/jb", @"cydia.app", @"sileo.app", @"zebra.app",
        @"mobilesubstrate", @"cydiasubstrate", @"libhooker", @"ellekit", @"tweakinject",
        @"rocketbootstrap", @"cephei", @"palera1n", @"dopamine", @"frida", @"cycript",
        @"/var/lib/dpkg", @"/etc/apt", @"/library/sileo", @"/library/cydia", @"rootless"
    ];
    for (NSString *k in keys) { if ([s containsString:k]) return YES; }
    return NO;
}

static NSError *kNoSuchFile(void) {
    return [NSError errorWithDomain:NSCocoaErrorDomain
                               code:NSFileReadNoSuchFileError
                           userInfo:nil];
}

static BOOL k_exists(id self, SEL _cmd, NSString *p) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) return NO;
    typedef BOOL (*F)(id, SEL, NSString *);
    return ((F)imp_exists)(self, _cmd, p);
}

static BOOL k_existsDir(id self, SEL _cmd, NSString *p, BOOL *isDir) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) { if (isDir) *isDir = NO; return NO; }
    typedef BOOL (*F)(id, SEL, NSString *, BOOL *);
    return ((F)imp_existsDir)(self, _cmd, p, isDir);
}

static NSDictionary *k_attrs(id self, SEL _cmd, NSString *p, NSError **err) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) {
        if (err) *err = kNoSuchFile();
        return nil;
    }
    typedef NSDictionary *(*F)(id, SEL, NSString *, NSError **);
    return ((F)imp_attrs)(self, _cmd, p, err);
}

static NSArray *k_contents(id self, SEL _cmd, NSString *p, NSError **err) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) {
        if (err) *err = kNoSuchFile();
        return nil;
    }
    typedef NSArray *(*F)(id, SEL, NSString *, NSError **);
    return ((F)imp_contents)(self, _cmd, p, err);
}

static NSDirectoryEnumerator *k_enumerator(id self, SEL _cmd, NSString *p) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) return nil;
    typedef NSDirectoryEnumerator *(*F)(id, SEL, NSString *);
    return ((F)imp_enumerator)(self, _cmd, p);
}

// subpathsOfDirectoryAtPath: app liet ke de quet toan bo thu muc system/rootless.
static NSArray *k_subpaths(id self, SEL _cmd, NSString *p, NSError **err) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) {
        if (err) *err = kNoSuchFile();
        return nil;
    }
    typedef NSArray *(*F)(id, SEL, NSString *, NSError **);
    return ((F)imp_subpaths)(self, _cmd, p, err);
}

// Doc noi dung file qua NSData/NSString thay vi NSFileManager.
static NSData *k_dataFile(id self, SEL _cmd, NSString *p) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) return nil;
    typedef NSData *(*F)(id, SEL, NSString *);
    return ((F)imp_dataFile)(self, _cmd, p);
}

static NSString *k_stringFile(id self, SEL _cmd, NSString *p, NSStringEncoding enc, NSError **err) {
    if (kelen_objc_active() && kelen_objc_forbidden(p)) {
        if (err) *err = kNoSuchFile();
        return nil;
    }
    typedef NSString *(*F)(id, SEL, NSString *, NSStringEncoding, NSError **);
    return ((F)imp_stringFile)(self, _cmd, p, enc, err);
}

// canOpenURL: app thu mo scheme cydia://, sileo://, filza:// de xac nhan jailbreak.
static BOOL k_url_scheme_forbidden(NSString *scheme) {
    if (scheme.length == 0) return NO;
    NSString *s = scheme.lowercaseString;
    for (NSString *k in @[@"cydia", @"sileo", @"zebra", @"installer", @"trollstore",
                          @"filza", @"newterm", @"ssh", @"cycript", @"frida", @"undecimus"]) {
        if ([s isEqualToString:k]) return YES;
    }
    return NO;
}

static BOOL k_canOpen(id self, SEL _cmd, NSURL *url) {
    if (kelen_objc_active() && [url isKindOfClass:[NSURL class]] &&
        k_url_scheme_forbidden(url.scheme)) {
        return NO;
    }
    typedef BOOL (*F)(id, SEL, NSURL *);
    return ((F)imp_canOpen)(self, _cmd, url);
}

// -[NSURL checkResourceIsReachableAndReturnError:]: nhieu app nguan hang kiem tra
// ton tai file jailbreak qua NSURL thay vi NSFileManager.
static BOOL k_url_reachable(id self, SEL _cmd, NSError **error) {
    if (kelen_objc_active() && [self isKindOfClass:[NSURL class]]) {
        NSURL *url = (NSURL *)self;
        if (kelen_objc_forbidden(url.path)) {
            if (error) *error = kNoSuchFile();
            return NO;
        }
    }
    typedef BOOL (*F)(id, SEL, NSError **);
    return ((F)imp_urlReach)(self, _cmd, error);
}

// Liet ke thu muc kieu URL (contentsOfDirectoryAtURL: / enumeratorAtURL:).
static NSArray *k_contentsURL(id self, SEL _cmd, NSURL *url, NSArray *keys,
                              NSUInteger mask, NSError **error) {
    if (kelen_objc_active() && kelen_objc_forbidden(url.path)) {
        if (error) *error = kNoSuchFile();
        return nil;
    }
    typedef NSArray *(*F)(id, SEL, NSURL *, NSArray *, NSUInteger, NSError **);
    return ((F)imp_contentsURL)(self, _cmd, url, keys, mask, error);
}

static NSDirectoryEnumerator *k_enumURL(id self, SEL _cmd, NSURL *url, NSArray *keys,
                                        NSUInteger mask, id handler) {
    if (kelen_objc_active() && kelen_objc_forbidden(url.path)) return nil;
    typedef NSDirectoryEnumerator *(*F)(id, SEL, NSURL *, NSArray *, NSUInteger, id);
    return ((F)imp_enumURL)(self, _cmd, url, keys, mask, handler);
}

// objc_getClass / objc_lookUpClass: app quet ten class cua hook framework de nhan
// dau tweak; tra Nil khi gap ten thuoc thanh phan jailbreak.
static BOOL kelen_tweak_class_name_forbidden(const char *name) {
    if (!name) return NO;
    NSString *s = [[NSString stringWithUTF8String:name] lowercaseString];
    for (NSString *k in @[@"mshook", @"hookmessage", @"lhhook", @"ellekit",
                          @"libhooker", @"rocketbootstrap", @"substitute",
                          @"cycript", @"frida", @"logos", @"substrate"]) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

static Class r_objc_getClass(const char *name) {
    if (kelen_objc_active() && kelen_tweak_class_name_forbidden(name)) return Nil;
    return orig_objc_getClass(name);
}

static Class r_objc_lookUpClass(const char *name) {
    if (kelen_objc_active() && kelen_tweak_class_name_forbidden(name)) return Nil;
    return orig_objc_lookUpClass(name);
}

static void hook(Class cls, SEL sel, IMP newImp, IMP *store) {
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || !store) return;
    *store = method_getImplementation(m);
    method_setImplementation(m, newImp);
}

static void hookClass(Class cls, SEL sel, IMP newImp, IMP *store) {
    Method m = class_getClassMethod(cls, sel);
    if (!m || !store) return;
    *store = method_getImplementation(m);
    method_setImplementation(m, newImp);
}

void Init_KObjC(void) {
    Class cls = objc_getClass("NSFileManager");
    if (cls) {
        hook(cls, @selector(fileExistsAtPath:),                    (IMP)k_exists,      &imp_exists);
        hook(cls, @selector(fileExistsAtPath:isDirectory:),       (IMP)k_existsDir,   &imp_existsDir);
        hook(cls, @selector(attributesOfItemAtPath:error:),        (IMP)k_attrs,       &imp_attrs);
        hook(cls, @selector(contentsOfDirectoryAtPath:error:),     (IMP)k_contents,    &imp_contents);
        hook(cls, @selector(enumeratorAtPath:),                   (IMP)k_enumerator,  &imp_enumerator);
        hook(cls, @selector(subpathsOfDirectoryAtPath:error:),    (IMP)k_subpaths,    &imp_subpaths);
        hook(cls, @selector(contentsOfDirectoryAtURL:includingPropertiesForKeys:options:error:),
             (IMP)k_contentsURL, &imp_contentsURL);
        hook(cls, @selector(enumeratorAtURL:includingPropertiesForKeys:options:errorHandler:),
             (IMP)k_enumURL, &imp_enumURL);
    }

    hook(objc_getClass("NSURL"), @selector(checkResourceIsReachableAndReturnError:),
         (IMP)k_url_reachable, &imp_urlReach);

    hookClass(objc_getClass("NSData"),    @selector(dataWithContentsOfFile:),                 (IMP)k_dataFile,    &imp_dataFile);
    hookClass(objc_getClass("NSString"),  @selector(stringWithContentsOfFile:encoding:error:), (IMP)k_stringFile,  &imp_stringFile);

    Class appCls = objc_getClass("UIApplication");
    if (appCls) {
        hook(appCls, @selector(canOpenURL:), (IMP)k_canOpen, &imp_canOpen);
    }

    struct rebinding objc_r[] = {
        {"objc_getClass",    (void *)r_objc_getClass,    (void **)&orig_objc_getClass},
        {"objc_lookUpClass", (void *)r_objc_lookUpClass, (void **)&orig_objc_lookUpClass}
    };
    rebind_symbols(objc_r, sizeof(objc_r) / sizeof(objc_r[0]));
}
