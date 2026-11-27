#import "KelenStrings.h"

@implementation KelenStrings

+ (BOOL)isVietnamese {
    NSString *lang = [[NSLocale preferredLanguages] firstObject] ?: @"en";
    return [lang hasPrefix:@"vi"];
}

+ (NSString *)t:(NSString *)key {
    NSDictionary *vi = @{
        @"appTitle":         @"HideRootLess Bypass",
        @"masterLabel":      @"Công tắc tổng",
        @"masterFooter":     @"Tắt công tắc tổng sẽ tắt toàn bộ mô-đun cho mọi ứng dụng. Mặc định bật.",
        @"presetHeader":    @"Mức độ bảo mật nhanh",
        @"presetStandard":  @"Tiêu chuẩn (file + anti-debug + env)",
        @"presetBalanced":  @"Cân bằng (thêm dyld + sysctl)",
        @"presetMaximum":   @"Mạnh nhất (tất cả mô-đun)",
        @"presetStealth":   @"Tàng hình (thêm lọc chuỗi, ẩn log)",
        @"appsHeader":      @"Ứng dụng đã cài (App Store / IPA)",
        @"appsFooter":      @"Chỉ liệt kê app người dùng cài từ App Store hoặc IPA; ẩn app hệ thống, app ẩn và kho tinh chỉnh. Chạm vào app để bật ẩn jailbreak cho riêng app đó.",
        @"stateOn":         @"Đã bật ẩn",
        @"stateOff":        @"Chưa bật",
        @"sourceAppStore":  @"App Store",
        @"sourceSideload":  @"IPA / sideloaded",

        @"detailBypassGroup":   @"Ẩn app này",
        @"detailBypassSwitch":  @"Bật ẩn jailbreak cho app",
        @"detailBypassFooter":  @"Khi bật tweak mới chèn hook vào tiến trình app; app tắt không bị can thiệp.",

        @"detailCleanGroup":    @"Dọn dữ liệu dò quét (var)",
        @"cleanSwitch":         @"Đánh dấu tự dọn khi mở app",
        @"cleanFooter":         @"Khi mở app, tweak chỉ dọn file cache trùng từ khóa dò jailbreak và khóa nghi vấn trong container riêng của app; không đụng /var/jb, tinh chỉnh hay bundle app.",

        @"detailModuleGroup":   @"Cài đặt mô-đun riêng cho app",
        @"moduleFooter":        @"Chưa chỉnh công tắc nào sẽ theo mức toàn cục; bật/tắt ở đây sẽ ghi đè mức toàn cục cho riêng app này.",
        @"modFilesystem":       @"Chặn quét đường dẫn tệp (filesystem)",
        @"modDyld":             @"Ẩn thư viện đã nạp (dyld)",
        @"modSysctl":           @"Lọc sysctl / bootargs",
        @"modAntidebug":        @"Chống gỡ lỗi (anti-debug)",
        @"modObjc":             @"Chặn NSFileManager (Obj-C)",
        @"modStrings":          @"Lọc chuỗi dò jailbreak",
        @"modEnv":              @"Dọn biến môi trường (env)",

        @"readyHint":       @"iOS 15.0 - 18.0 (rootless, arm64). Sau khi đổi, khởi động lại app mục tiêu.",
        @"doneTitle":       @"Đã lưu",
        @"doneMessage":     @"Cấu hình đã ghi; tweak sẽ áp dụng khi mở lại app."
    };
    NSDictionary *en = @{
        @"appTitle":         @"HideRootLess Bypass",
        @"masterLabel":      @"Master switch",
        @"masterFooter":     @"Turning the master switch off disables every module for all apps. On by default.",
        @"presetHeader":    @"Quick security presets",
        @"presetStandard":  @"Standard (filesystem + anti-debug + env)",
        @"presetBalanced":  @"Balanced (add dyld + sysctl)",
        @"presetMaximum":   @"Maximum (all modules)",
        @"presetStealth":   @"Stealth (add string filter, silence logs)",
        @"appsHeader":      @"Installed apps (App Store / IPA)",
        @"appsFooter":      @"Shows only user apps installed from the App Store or IPA; system apps, hidden apps and package managers are excluded. Tap an app to enable hiding for it.",
        @"stateOn":         @"Hiding on",
        @"stateOff":        @"Off",
        @"sourceAppStore":  @"App Store",
        @"sourceSideload":  @"IPA / sideloaded",

        @"detailBypassGroup":   @"Hide this app",
        @"detailBypassSwitch":  @"Enable jailbreak hiding for this app",
        @"detailBypassFooter":  @"When enabled the tweak injects hooks into this app's process. Disabled apps are left untouched.",

        @"detailCleanGroup":    @"Clean detection residue (var)",
        @"cleanSwitch":         @"Mark for auto-clean on app launch",
        @"cleanFooter":         @"On launch the tweak only removes detection-keyword cache files and flagged keys inside this app's own container; it never touches /var/jb, tweaks or the app bundle.",

        @"detailModuleGroup":   @"Per-app module settings",
        @"moduleFooter":        @"Untouched switches follow the global level; toggles here override the global level for this app only.",
        @"modFilesystem":       @"Block filesystem path scans",
        @"modDyld":             @"Hide loaded libraries (dyld)",
        @"modSysctl":           @"Filter sysctl / bootargs",
        @"modAntidebug":        @"Anti-debug guards",
        @"modObjc":             @"Block NSFileManager (Obj-C)",
        @"modStrings":          @"Jailbreak string filter",
        @"modEnv":              @"Scrub environment variables",

        @"readyHint":       @"iOS 15.0 - 18.0 (rootless, arm64). Restart the target app after changing.",
        @"doneTitle":       @"Saved",
        @"doneMessage":     @"Configuration written; the tweak applies when the target app is reopened."
    };
    NSDictionary *dict = [self isVietnamese] ? vi : en;
    return dict[key] ?: key;
}

@end
