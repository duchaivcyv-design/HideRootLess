#import "Kelen_MasterSync.h"

// Diem nap chinh cua tweak: dang ky hook ngay khi dylib duoc nap vao tien trinh.
// Noi dung chi thuc thi khi ung dung hien tai da duoc bat trong Cai dat (Kelen_BypassActive).

__attribute__((constructor)) static void KelenTweakBootstrap(void) {
    @autoreleasepool {
        Kelen_RegisterAllHooks();
        if (Kelen_BypassActive()) {
            KELEN_LOG(@"Kich hoat bo qua jailbreak cho [%@].", Kelen_CurrentBundleID());
        }
    }
}
