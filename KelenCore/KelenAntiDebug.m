#import "Kelen_MasterSync.h"
#import "fishhook.h"
#import <signal.h>
#import <dlfcn.h>
#import <sys/types.h>
#import <unistd.h>

// ============================================================================
// MO-DUN CHONG GỠ LỖI (anti-debug): tu chan debugger, chan tin hieu tu ket.
// ============================================================================

#ifndef PT_DENY_ATTACH
#define PT_DENY_ATTACH 31
#endif

typedef int (*ptrace_fn)(int request, pid_t pid, caddr_t addr, int data);
static ptrace_fn orig_ptrace_fn = NULL;

static int (*orig_raise)(int);
static int (*orig_kill)(pid_t, int);

static BOOL kelen_debug_active(void) {
    return Kelen_BypassActive() && Kelen_ModuleActive(@"KelenHookAntiDebug");
}

static int r_ptrace(int request, pid_t pid, caddr_t addr, int data) {
    if (kelen_debug_active() && request == PT_DENY_ATTACH) {
        return 0;   // da chan tu dong o Init; khong cho phep thao tac nap debug
    }
    if (!orig_ptrace_fn) return 0;
    return orig_ptrace_fn(request, pid, addr, data);
}

static int r_raise(int sig) {
    if (kelen_debug_active() && sig == SIGTRAP) {
        return 0;   // bo qua SIGTRAP do app tu kich hoat khi nghi co debugger
    }
    return orig_raise(sig);
}

static int r_kill(pid_t pid, int sig) {
    if (kelen_debug_active() && pid == getpid() && (sig == SIGKILL || sig == SIGTRAP)) {
        return 0;
    }
    return orig_kill(pid, sig);
}

void Init_KAntiDebug(void) {
    orig_ptrace_fn = (ptrace_fn)dlsym(RTLD_DEFAULT, "ptrace");

    struct rebinding r[] = {
        {"ptrace", (void *)r_ptrace, (void **)&orig_ptrace_fn},
        {"raise",  (void *)r_raise,  (void **)&orig_raise},
        {"kill",   (void *)r_kill,   (void **)&orig_kill}
    };
    rebind_symbols(r, sizeof(r) / sizeof(r[0]));

    // Tu dong phu debugger ra khoi tien trinh nay ngay khi bat bypass
    if (Kelen_BypassActive() && orig_ptrace_fn) {
        orig_ptrace_fn(PT_DENY_ATTACH, 0, 0, 0);
    }
}
