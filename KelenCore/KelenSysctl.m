#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <sys/sysctl.h>
#import <sys/proc.h>
#import <sys/types.h>
#import <libproc.h>
#import <string.h>
#import <stdlib.h>

// ============================================================================
// MO-DUN SYSCTL: lam sach co debug (P_TRACED), bo dau vet trong bootargs,
// va an duong dan tien trinh jailbreak qua proc_pidpath.
// (Khong gia lap uname: kernel version gia lap lech voi thiet bi that tu than
//  la dau vet bat thuong, nen goi thang ham goc.)
// ============================================================================

static int (*orig_sysctl)(int *, u_int, void *, size_t *, void *, size_t);
static int (*orig_sysctlbyname)(const char *, void *, size_t *, void *, size_t);
static int (*orig_proc_pidpath)(int, void *, uint32_t);

static BOOL kelen_sys_active(void) {
    return Kelen_BypassActive() && Kelen_ModuleActive(@"KelenHookSysctl");
}

static BOOL kelen_comm_suspicious(const char *comm) {
    if (!comm) return NO;
    NSString *s = [[NSString stringWithUTF8String:comm] lowercaseString];
    for (NSString *k in @[@"frida", @"cycript", @"debugserver", @"lldb", @"gdb",
                          @"sshd", @"dropbear", @"ellekit", @"substrate", @"sileo",
                          @"cydia", @"zebra", @"filza", @"newterm", @"bash"]) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

static int r_sysctl(int *name, u_int namelen, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    int ret = orig_sysctl(name, namelen, oldp, oldlenp, newp, newlen);
    if (!kelen_sys_active() || ret != 0 || !oldp || !oldlenp) return ret;

    if (namelen >= 2 && name[0] == CTL_KERN && name[1] == KERN_PROC) {
        size_t count = *oldlenp / sizeof(struct kinfo_proc);
        struct kinfo_proc *procs = (struct kinfo_proc *)oldp;
        for (size_t i = 0; i < count; i++) {
            procs[i].kp_proc.p_flag &= ~P_TRACED;                 // an co dang bi gỡ lỗi
            if (kelen_comm_suspicious(procs[i].kp_proc.p_comm)) {
                memset(procs[i].kp_proc.p_comm, 0, sizeof(procs[i].kp_proc.p_comm));
            }
        }
    }
    return ret;
}

static int r_sysctlbyname(const char *sname, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    int ret = orig_sysctlbyname(sname, oldp, oldlenp, newp, newlen);
    if (!kelen_sys_active() || ret != 0 || !sname || !oldp) return ret;

    if (strcmp(sname, "kern.bootargs") == 0 || strcmp(sname, "kern.boot-args") == 0) {
        NSString *raw = [NSString stringWithUTF8String:(const char *)oldp];
        if (raw.length == 0) return ret;
        NSArray *tokens = [raw componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        NSMutableArray *kept = [NSMutableArray array];
        for (NSString *tok in tokens) {
            NSString *t = tok.lowercaseString;
            BOOL bad = [t containsString:@"rootless"] || [t containsString:@"jailbreak"] ||
                       [t containsString:@"amfi"] || [t containsString:@"entitlement"] ||
                       [t containsString:@"boot-arg"] || [t containsString:@"substitute"];
            if (!bad && tok.length > 0) [kept addObject:tok];
        }
        NSString *clean = [kept componentsJoinedByString:@" "];
        strncpy((char *)oldp, clean.UTF8String, *oldlenp ? *oldlenp - 1 : 0);
        if (oldlenp && *oldlenp > 0) ((char *)oldp)[*oldlenp - 1] = '\0';
    }
    return ret;
}

// App liet ke tien trinh (proc_listpids) roi goi proc_pidpath de lay duong dan;
// tra ve rong cho duong dan thuoc tinh nang jailbreak.
static BOOL kelen_proc_path_forbidden(const char *path) {
    if (!path) return NO;
    NSString *s = [[NSString stringWithUTF8String:path] lowercaseString];
    for (NSString *k in @[@"/var/jb", @"/private/var/jb", @"ellekit", @"libhooker",
                          @"tweakinject", @"rocketbootstrap", @"substitute",
                          @"frida", @"cycript", @"dropbear", @"sshd", @"filza",
                          @"newterm", @"sileo", @"cydia", @"zebra", @"procursus"]) {
        if ([s containsString:k]) return YES;
    }
    return NO;
}

static int r_proc_pidpath(int pid, void *buffer, uint32_t buffersize) {
    int ret = orig_proc_pidpath(pid, buffer, buffersize);
    if (ret <= 0 || !kelen_sys_active() || !buffer) return ret;
    if (kelen_proc_path_forbidden((const char *)buffer)) {
        memset(buffer, 0, buffersize);
        return 0;
    }
    return ret;
}

void Init_KSysctl(void) {
    struct rebinding r[] = {
        {"sysctl",        (void *)r_sysctl,        (void **)&orig_sysctl},
        {"sysctlbyname",  (void *)r_sysctlbyname,  (void **)&orig_sysctlbyname},
        {"proc_pidpath",  (void *)r_proc_pidpath,  (void **)&orig_proc_pidpath}
    };
    rebind_symbols(r, sizeof(r) / sizeof(r[0]));
}
