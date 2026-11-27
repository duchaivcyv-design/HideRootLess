#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <dirent.h>
#import <fcntl.h>
#import <unistd.h>
#import <stdarg.h>
#import <stdio.h>
#import <stdlib.h>
#import <string.h>
#import <errno.h>
#import <spawn.h>
#import <sys/types.h>
#import <sys/mount.h>
#import <sys/socket.h>
#import <netinet/in.h>
#import <arpa/inet.h>
#import <os/lock.h>

// ============================================================================
// MO-DUN HE THONG TEP: chan app quet duong dang / ten file jailbreak rootless.
// Tra ve "khong ton tai" (ENOENT) cho moi duong nhay cam khi app nay duoc bat.
// ============================================================================

static int     (*orig_stat)(const char *restrict, struct stat *restrict);
static int     (*orig_lstat)(const char *restrict, struct stat *restrict);
static int     (*orig_stat64)(const char *restrict, struct stat64 *restrict);
static int     (*orig_lstat64)(const char *restrict, struct stat64 *restrict);
static int     (*orig_stat_inode64)(const char *restrict, struct stat *restrict);
static int     (*orig_lstat_inode64)(const char *restrict, struct stat *restrict);
static int     (*orig_access)(const char *, int);
static int     (*orig_faccessat)(int, const char *, int, int);
static FILE    *(*orig_fopen)(const char *restrict, const char *restrict);
static int     (*orig_open)(const char *, int, ...);
static int     (*orig_openat)(int, const char *, int, ...);
static char    *(*orig_realpath)(const char *restrict, char *restrict);
static ssize_t (*orig_readlink)(const char *restrict, char *restrict, size_t);
static DIR     *(*orig_opendir)(const char *restrict);
static struct dirent *(*orig_readdir)(DIR *);
static int     (*orig_closedir)(DIR *);
static int     (*orig_statfs)(const char *, struct statfs *);
static int     (*orig_statfs_inode64)(const char *, struct statfs *);
static int     (*orig_system)(const char *);
static FILE    *(*orig_popen)(const char *, const char *);
static int     (*orig_execve)(const char *, char *const *, char *const *);
static int     (*orig_execvp)(const char *, char *const *);
static int     (*orig_posix_spawn)(pid_t *, const char *, const void *, const void *,
                                   char *const *, char *const *);
static int     (*orig_connect)(int, const struct sockaddr *, socklen_t);

// Map DIR* -> duong dan cha, de loc ten entry khi doc thu muc (readdir).
static CFMutableDictionaryRef gKelenOpenDirs = NULL;
static const CFDictionaryKeyCallBacks kKelenDirKeyCallbacks = {0, NULL, NULL, NULL, NULL, NULL};
static os_unfair_lock gKelenDirLock = OS_UNFAIR_LOCK_INIT;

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
            @"/var/jb/library", @"/var/jb/basebin", @"/var/jb/usr/bin",
            @"/var/jb/frameworks", @"tweakinject", @"libellekit", @"ellekit.dylib",
            @"cydia.app", @"sileo.app", @"zebra.app", @"installer.app", @"trollstore",
            @"/applications/cydia", @"/applications/sileo", @"/applications/zebra",
            @"mobilesubstrate", @"cydiasubstrate", @"/usr/lib/substrate", @"libsubstrate",
            @"substitute", @"libhooker", @"ellekit", @"rocketbootstrap",
            @"cephei", @"/library/sileo", @"/library/zebra", @"/library/cydia",
            @"palera1n", @"dopamine", @"checkra1n", @"unc0ver", @"taurine",
            @"chimera", @"electra", @"odyssey", @"fugu15", @"xina", @"rootless",
            @"roothide", @"boot-args", @"amfi_get_out", @"/var/stash",
            @"/private/var/stash", @"com.saurik", @"frida", @"cycript", @"dropbear",
            @"sshd", @"/usr/bin/bash", @"filza", @"newterm", @"bootstrap", @"jb/"
        ]];
    });
    for (NSString *k in keys) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

#define KELEN_DENY() do { errno = ENOENT; } while (0)

static int r_stat(const char *p, struct stat *b) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_stat ? orig_stat(p, b) : -1;
}

static int r_stat_inode64(const char *p, struct stat *b) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_stat_inode64 ? orig_stat_inode64(p, b) : -1;
}

static int r_lstat(const char *p, struct stat *b) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_lstat ? orig_lstat(p, b) : -1;
}

static int r_lstat_inode64(const char *p, struct stat *b) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_lstat_inode64 ? orig_lstat_inode64(p, b) : -1;
}

static int r_stat64(const char *p, struct stat64 *b) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_stat64 ? orig_stat64(p, b) : -1;
}

static int r_lstat64(const char *p, struct stat64 *b) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_lstat64 ? orig_lstat64(p, b) : -1;
}

static int r_access(const char *p, int m) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_access ? orig_access(p, m) : -1;
}

static int r_faccessat(int fd, const char *p, int m, int f) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_faccessat ? orig_faccessat(fd, p, m, f) : -1;
}

static FILE *r_fopen(const char *p, const char *m) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return NULL; }
    return orig_fopen ? orig_fopen(p, m) : NULL;
}

static int r_open(const char *p, int flags, ...) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    mode_t mode = 0;
    if (flags & O_CREAT) {
        va_list ap;
        va_start(ap, flags);
        mode = (mode_t)va_arg(ap, int);
        va_end(ap);
    }
    return orig_open ? orig_open(p, flags, mode) : -1;
}

static int r_openat(int fd, const char *p, int flags, ...) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    mode_t mode = 0;
    if (flags & O_CREAT) {
        va_list ap;
        va_start(ap, flags);
        mode = (mode_t)va_arg(ap, int);
        va_end(ap);
    }
    return orig_openat ? orig_openat(fd, p, flags, mode) : -1;
}

static char *r_realpath(const char *p, char *resolved) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return NULL; }
    return orig_realpath ? orig_realpath(p, resolved) : NULL;
}

static ssize_t r_readlink(const char *p, char *b, size_t n) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_readlink ? orig_readlink(p, b, n) : -1;
}

static DIR *r_opendir(const char *p) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return NULL; }
    DIR *d = orig_opendir ? orig_opendir(p) : NULL;
    if (d && p) {
        NSString *lowerPath = [[NSString stringWithUTF8String:p] lowercaseString];
        os_unfair_lock_lock(&gKelenDirLock);
        if (!gKelenOpenDirs) {
            gKelenOpenDirs = CFDictionaryCreateMutable(kCFAllocatorDefault, 0,
                                                       &kKelenDirKeyCallbacks,
                                                       &kCFTypeDictionaryValueCallBacks);
        }
        if (gKelenOpenDirs && lowerPath) {
            CFDictionarySetValue(gKelenOpenDirs, d, (__bridge const void *)lowerPath);
        }
        os_unfair_lock_unlock(&gKelenDirLock);
    }
    return d;
}

// Ten file/thu muc di truong dung khi liet ke (readdir), ke ca khi app quet ca thu muc cha.
static BOOL kelen_dir_entry_forbidden(NSString *parent, NSString *name) {
    if (name.length == 0) return NO;
    if (parent.length > 0 && kelen_path_forbidden(parent.UTF8String)) return YES;
    static NSSet *baseNames;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        baseNames = [NSSet setWithArray:@[
            @"jb", @"cydia", @"cydia.app", @"sileo", @"sileo.app", @"zebra", @"zebra.app",
            @"installer", @"installer.app", @"trollstore", @"filza", @"newterm",
            @"ellekit", @"libellekit", @"libhooker", @"tweakinject", @"rocketbootstrap",
            @"substitute", @"mobilesubstrate", @"cycript", @"frida", @"frida-server",
            @"dropbear", @"sshd", @"palera1n", @"dopamine", @"checkra1n", @"unc0ver",
            @"taurine", @"procursus", @"bootstrap", @"dpkg", @"apt", @"basebin",
            @"boot-args", @"amfi_get_out", @"safemode", @"cyder", @"cydia impactor"
        ]];
    });
    return [baseNames containsObject:name];
}

static struct dirent *r_readdir(DIR *d) {
    if (!orig_readdir) return NULL;
    while (1) {
        struct dirent *e = orig_readdir(d);
        if (!e) return NULL;
        if (!kelen_fs_active()) return e;

        NSString *parent = nil;
        os_unfair_lock_lock(&gKelenDirLock);
        if (gKelenOpenDirs && d) {
            parent = (__bridge NSString *)CFDictionaryGetValue(gKelenOpenDirs, d);
        }
        os_unfair_lock_unlock(&gKelenDirLock);

        NSString *name = [NSString stringWithUTF8String:e->d_name] ?: @"";
        if (kelen_dir_entry_forbidden(parent, name.lowercaseString)) continue;
        return e;
    }
}

static int r_closedir(DIR *d) {
    if (d) {
        os_unfair_lock_lock(&gKelenDirLock);
        if (gKelenOpenDirs) {
            CFDictionaryRemoveValue(gKelenOpenDirs, d);
        }
        os_unfair_lock_unlock(&gKelenDirLock);
    }
    return orig_closedir ? orig_closedir(d) : -1;
}

static int r_statfs(const char *p, struct statfs *buf) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_statfs ? orig_statfs(p, buf) : -1;
}

static int r_statfs_inode64(const char *p, struct statfs *buf) {
    if (kelen_fs_active() && kelen_path_forbidden(p)) { KELEN_DENY(); return -1; }
    return orig_statfs_inode64 ? orig_statfs_inode64(p, buf) : -1;
}

// Chan lenh shell do jailbreak: app hay goi system()/popen("ls /var/jb"...) de kiem tra.
static BOOL kelen_cmd_forbidden(const char *cmd) {
    if (!cmd) return NO;
    NSString *s = [[NSString stringWithUTF8String:cmd] lowercaseString];
    if (s.length == 0) return NO;
    for (NSString *k in @[
        @"/var/jb", @"/private/var/jb", @"jbroot", @"cydia", @"sileo", @"zebra",
        @"mobilesubstrate", @"cydiasubstrate", @"substrate", @"substitute",
        @"libhooker", @"ellekit", @"tweakinject", @"rocketbootstrap",
        @"frida", @"frida-server", @"cycript", @"dropbear", @"sshd",
        @"palera1n", @"dopamine", @"checkra1n", @"unc0ver", @"taurine",
        @"chimera", @"odyssey", @"electra", @"fugu15", @"xina",
        @"procursus", @"bootstrap", @"roothide", @"rootless",
        @"filza", @"newterm", @"trollstore", @"installer"
    ]) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

static int r_system(const char *cmd) {
    if (kelen_fs_active() && kelen_cmd_forbidden(cmd)) return 127; // mo phong lenh khong ton tai
    return orig_system ? orig_system(cmd) : 127;
}

static FILE *r_popen(const char *cmd, const char *mode) {
    if (kelen_fs_active() && kelen_cmd_forbidden(cmd)) return NULL;
    return orig_popen ? orig_popen(cmd, mode) : NULL;
}

// Chan chay truc tiep tien trinh kiem tra (frida, sshd, dropbear, filza...) qua execve/posix_spawn.
static int r_execve(const char *path, char *const argv[], char *const envp[]) {
    if (kelen_fs_active() && kelen_cmd_forbidden(path)) { errno = ENOENT; return -1; }
    return orig_execve ? orig_execve(path, argv, envp) : -1;
}

static int r_posix_spawn(pid_t *pid, const char *path, const void *fileActions,
                         const void *attr, char *const argv[], char *const envp[]) {
    if (kelen_fs_active() && path && kelen_cmd_forbidden(path)) { errno = ENOENT; return ENOENT; }
    return orig_posix_spawn ? orig_posix_spawn(pid, path, fileActions, attr, argv, envp) : ENOENT;
}

static int r_execvp(const char *path, char *const argv[]) {
    if (kelen_fs_active() && path && kelen_cmd_forbidden(path)) { errno = ENOENT; return -1; }
    return orig_execvp ? orig_execvp(path, argv) : -1;
}

// Chan ket noi toi cong local cua daemon jailbreak (SSH 22, VNC 5900, Frida 27042...).
static BOOL kelen_jb_local_port(const struct sockaddr *addr) {
    if (!addr || addr->sa_family != AF_INET) return NO;
    const struct sockaddr_in *sin = (const struct sockaddr_in *)addr;
    uint32_t a = ntohl(sin->sin_addr.s_addr);
    if ((a & 0xFF000000) != 0x7F000000) return NO; // chi 127.0.0.0/8
    in_port_t port = ntohs(sin->sin_port);
    switch (port) {
        case 22: case 2222: case 44: case 5900:
        case 27042: case 27043: case 31337: case 6666: case 5555:
            return YES;
        default:
            return NO;
    }
}

static int r_connect(int fd, const struct sockaddr *addr, socklen_t len) {
    if (kelen_fs_active() && kelen_jb_local_port(addr)) { errno = ECONNREFUSED; return -1; }
    return orig_connect ? orig_connect(fd, addr, len) : -1;
}

void Init_KFileSystem(void) {
    struct rebinding r[] = {
        {"stat",          (void *)r_stat,          (void **)&orig_stat},
        {"lstat",         (void *)r_lstat,         (void **)&orig_lstat},
        {"stat64",        (void *)r_stat64,        (void **)&orig_stat64},
        {"lstat64",       (void *)r_lstat64,       (void **)&orig_lstat64},
        {"stat$INODE64",  (void *)r_stat_inode64,  (void **)&orig_stat_inode64},
        {"lstat$INODE64", (void *)r_lstat_inode64, (void **)&orig_lstat_inode64},
        {"access",        (void *)r_access,        (void **)&orig_access},
        {"faccessat",     (void *)r_faccessat,     (void **)&orig_faccessat},
        {"fopen",         (void *)r_fopen,         (void **)&orig_fopen},
        {"open",          (void *)r_open,          (void **)&orig_open},
        {"openat",        (void *)r_openat,        (void **)&orig_openat},
        {"realpath",      (void *)r_realpath,      (void **)&orig_realpath},
        {"readlink",      (void *)r_readlink,      (void **)&orig_readlink},
        {"opendir",       (void *)r_opendir,       (void **)&orig_opendir},
        {"readdir",       (void *)r_readdir,       (void **)&orig_readdir},
        {"closedir",      (void *)r_closedir,      (void **)&orig_closedir},
        {"statfs",        (void *)r_statfs,        (void **)&orig_statfs},
        {"statfs$INODE64",(void *)r_statfs_inode64,(void **)&orig_statfs_inode64},
        {"system",        (void *)r_system,        (void **)&orig_system},
        {"popen",         (void *)r_popen,         (void **)&orig_popen},
        {"execve",        (void *)r_execve,        (void **)&orig_execve},
        {"execvp",        (void *)r_execvp,        (void **)&orig_execvp},
        {"posix_spawn",   (void *)r_posix_spawn,   (void **)&orig_posix_spawn},
        {"connect",       (void *)r_connect,       (void **)&orig_connect}
    };
    rebind_symbols(r, sizeof(r) / sizeof(r[0]));
}
