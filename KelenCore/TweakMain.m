#import "Kelen_MasterSync.h"

// Diem nap chinh cua tweak: dang ky hook ngay khi dylib duoc nap vao tien trinh.
// Hook chi thuc thi khi ung dung hien tai da duoc bat (Kelen_BypassActive).
// Tien trinh he thong (com.apple.*) va chinh app cau hinh KHONG duoc nap hook,
// tranh fishhook ghi vung __DATA_CONST gay vang SpringBoard / respring lap.

static BOOL Kelen_TweakShouldSkip(void) {
    NSString *bid = Kelen_CurrentBundleID();
    if (bid.length == 0) return YES;
    if ([bid hasPrefix:@"com.apple."]) return YES;
    if ([bid isEqualToString:@"com.kelen.deepbypass.app"]) return YES;
    return NO;
}

__attribute__((constructor)) static void KelenTweakBootstrap(void) {
    @autoreleasepool {
        if (!Kelen_MasterEnabled()) return;
        if (Kelen_TweakShouldSkip()) return;

        Kelen_RegisterAllHooks();

        // Don rac phat hien (var) an toan: chi chay trong app duoc danh dau,
        // doc lap cong tac an nhung van duoc phep don cache.
        if (Kelen_CleanResidueActive()) {
            Kelen_RunResidueCleanup();
        }

        if (Kelen_BypassActive()) {
            KELEN_LOG(@"Kich hoat bo qua jailbreak cho [%@].", Kelen_CurrentBundleID());
        }
    }
}
