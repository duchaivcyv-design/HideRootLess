#import "Kelen_MasterSync.h"

// Diem nap chinh cua tweak: dang ky hook ngay khi dylib duoc nap vao tien trinh.
// Hook chi thuc thi khi ung dung hien tai da duoc bat trong Cai dat (Kelen_BypassActive).

__attribute__((constructor)) static void KelenTweakBootstrap(void) {
    @autoreleasepool {
        Kelen_RegisterAllHooks();

        // Don rac phat hien (var) an toan: chay khi co bat co CleanResidue rieng cho app,
        // doc lap cong tac an (vi du app chua bật ẩn nhung vẫn muốn dọn cache dò quét).
        if (Kelen_CleanResidueActive()) {
            Kelen_RunResidueCleanup();
        }

        if (Kelen_BypassActive()) {
            KELEN_LOG(@"Kich hoat bo qua jailbreak cho [%@].", Kelen_CurrentBundleID());
        }
    }
}
