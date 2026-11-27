#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <dirent.h>
#import <fcntl.h>
#import <unistd.h>
#import <stdarg.h>
#import <string.h>
#import <errno.h>
#import <sys/mount.h>

// ============================================================================
// MO-DUN HE THONG TEP: chan app quet duong dang / ten file jailbreak rootless.
// Tra ve "khong ton tai" (ENOENT) cho moi duong nhay nhay cam khi app nay duoc bat.
// ============================================================================

static int  (*orig_stat)(const char *restrict, struct stat *restrict);
static int  (*orig_lstat)(const char *restrict, struct stat *restrict);
static int  (*orig_stat64)(const char *restrict, struct stat64 *restrict);
static int  (*orig_lstat64)(const char *restrict, struct stat64 *restrict);
static int  (*orig_access)(const char *, int);
static int  (*orig_faccessat)(int, const char *, int, int);
static FILE *(*orig_fopen)(const char *restrict, const char *restrict);
static int  (*orig_open)(const char *, int, ...);
static int  (*orig_openat)(int, const char *, int, ...);
static char *(*orig_realpath)(const char *restrict, char *restrict);
static ssize_t (*orig_readlink)(const char *restrict, char *restrict, size_t);
static DIR *(*orig_opendir)(const char *restrict);
static int (*orig_statfs)(const char *, struct statfs *);

static BOOL kelen_fs_active(void) {
    return Kelen_BypassActive() && Kelen_ModuleActive(@"KelenHookFileSystem");
}

static BOOL kelen_path_forbidden(const char *path) {
    if (!path) return NO;
    NSString *s = [[NSString stringWithUTF8String:path] lowercaseString];
    if (s.length == 0) return NO;
    static NSArray<NSString *> *keys;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        keys = [[NSArray alloc] initWithArray:@[
            @"/var/jb", @"/private/var/jb", @"jbroot", @"/.procursus", @"procursus",
            @"/basebin", @"/var/lib/dpkg", @"/etc/apt", @"/usr/bin/apt",
            @"/usr/bin/dpkg", @"/var/apt", @"/var/jb/applications", @"/var/jb/usr",
            @"cydia.app", @"sileo.app", @"zebra.app", @"installer.app", @"trollstore",
            @"/applications/cydia", @"/applications/sileo", @"/applications/zebra",
            @"mobilesubstrate", @"cydiasubstrate", @"/usr/lib/substrate", @"libsubstrate",
            @"substitute", @"libhooker", @"ellekit", @"tweakinject", @"rocketbootstrap",
            @"cephei", @"/library/sileo", @"/library/zebra", @"/library/cydia",
            @"palera1n", @"dopamine", @"checkra1n", @"unc0ver", @"taurine",
            @"chimera", @"electra", @"odyssey", @"fugu15", @"xina", @"rootless",
            @"roothide", @"boot-args", @"amfi_get_out", @"/var/stash",
            @"/private/var/stash", @"com.saurik", @"frida", @"cycript", @"dropbear",
            @"sshd", @"/usr/bin/bash", @"newt", @"bootstrap", @"jb/"
        ]];
    });
    for (NSString *k in keys) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

#define KELEN_DENY() do { errno = ENOENT; } while (0)

static int r_stat(const char *p, struct stat *b)            { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_stat(p, b); }
static int r_lstat(const char *p, struct stat *b)           { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_lstat(p, b); }
static int r_stat64(const char *p, struct stat64 *b)        { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_stat64(p, b); }
static int r_lstat64(const char *p, struct stat64 *b)       { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_lstat64(p, b); }
static int r_access(const char *p, int m)                   { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_access(p, m); }
static int r_faccessat(int fd, const char *p, int m, int f) { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_faccessat(fd, p, m, f); }
static FILE *r_fopen(const char *p, const char *m)          { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return NULL; } return orig_fopen(p, m); }

static int r_open(const char *p, int flags, ...) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    mode_t mode = 0;
    if (flags & O_CREAT) { va_list ap; va_start(ap, flags); mode = (mode_t)va_arg(ap, int); va_end(ap); }
    return orig_open(p, flags, mode);
}
static int r_openat(int fd, const char *p, int flags, ...) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    mode_t mode = 0;
    if (flags & O_CREAT) { va_list ap; va_start(ap, flags); mode = (mode_t)va_arg(ap, int); va_end(ap); }
    return orig_openat(fd, p, flags, mode);
}
static char *r_realpath(const char *p, char *resolved)      { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return NULL; } return orig_realpath(p, resolved); }
static ssize_t r_readlink(const char *p, char *b, size_t n)  { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_readlink(p, b, n); }
static DIR *r_opendir(const char *p)                        { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return NULL; } return orig_opendir(p); }

static int r_statfs(const char *p, struct statfs *buf)      { if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; } return orig_statfs(p, buf); }

void Init_KFileSystem(void) {
    struct rebinding r[] = {
        {"stat",        (void *)r_stat,        (void **)&orig_stat},
        {"lstat",       (void *)r_lstat,       (void **)&orig_lstat},
        {"stat64",      (void *)r_stat64,      (void **)&orig_stat64},
        {"lstat64",     (void *)r_lstat64,     (void **)&orig_lstat64},
        {"access",      (void *)r_access,      (void **)&orig_access},
        {"faccessat",   (void *)r_faccessat,   (void **)&orig_faccessat},
        {"fopen",       (void *)r_fopen,       (void **)&orig_fopen},
        {"open",        (void *)r_open,        (void **)&orig_open},
        {"openat",      (void *)r_openat,      (void **)&orig_openat},
        {"realpath",    (void *)r_realpath,    (void **)&orig_realpath},
        {"readlink",    (void *)r_readlink,    (void **)&orig_readlink},
        {"opendir",     (void *)r_opendir,     (void **)&orig_opendir},
        {"statfs",      (void *)r_statfs,      (void **)&orig_statfs}
    };
    rebind_symbols(r, sizeof(r) / sizeof(r[0]));
}
