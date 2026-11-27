#import "KelenStrings.h"

@implementation KelenStrings

+ (BOOL)isVietnamese {
    NSString *lang = [[NSLocale preferredLanguages] firstObject] ?: @"en";
    return [lang hasPrefix:@"vi"];
}

+ (NSString *)t:(NSString *)key {
    NSDictionary *vi = @{
        @"title":            @"Ẩn Jailbreak theo từng app",
        @"masterLabel":      @"Công tắc tổng",
        @"masterFooter":     @"Tắt công tắc tổng sẽ tắt toàn bộ mô-đun cho mọi ứng dụng. Mặc định bật.",
        @"presetHeader":    @"Mức độ bảo mật nhanh",
        @"presetStandard":  @"Tiêu chuẩn (file + anti-debug + env)",
        @"presetBalanced":  @"Cân bằng (thêm dyld + sysctl)",
        @"presetMaximum":   @"Mạnh nhất (tất cả mô-đun)",
        @"presetStealth":   @"Tàng hình (thêm lọc chuỗi, ẩn log)",
        @"appsHeader":      @"Ứng dụng đã cài (App Store / IPA)",
        @"appsFooter":      @"Chỉ hiển thị app người dùng cài từ App Store hoặc IPA; ẩn app hệ thống, app ẩn và kho tinh chỉnh (Cydia/Sileo/Zebra...). Chạm vào từng app để mở 3 mục: Ẩn app, Dọn var, Cài đặt.",
        @"appsEnabled":     @"đang bật",
        @"readyHint":       @"Yêu cầu iOS 15.0 - 18.0 (rootless, arm64). Sau khi đổi, khởi động lại app mục tiêu.",
        @"filterPlaceholder": @"Tìm ứng dụng",
        @"off":             @"Tắt",
        @"on":              @"Bật",

        @"stateOn":         @"Đã bật ẩn",
        @"stateOff":        @"Chưa bật",
        @"cleanOn":         @"Tự dọn: bật",
        @"cleanOff":        @"Tự dọn: tắt",
        @"sourceAppStore":  @"App Store",
        @"sourceSideload":  @"IPA / sideloaded",

        @"detailBypassGroup":   @"Ẩn app này",
        @"detailBypassSwitch":  @"Bật ẩn jailbreak cho app",
        @"detailBypassFooter":  @"Khi bật, tweak mới chèn hook vào tiến trình app. App tắt sẽ không bị can thiệp gì.",

        @"detailCleanGroup":    @"Dọn dữ liệu dò quét (var)",
        @"cleanSwitch":         @"Tự dọn khi mở app",
        @"cleanButton":         @"Dọn ngay trong container của app",
        @"cleanFooter":         @"Chỉ xóa file cache tạm trùng từ khóa dò jailbreak và các khóa lưu dấu vết trong NSUserDefaults của chính app. TUYỆT ĐỐI không đụng tới /var/jb, tinh chỉnh (ElleKit, libhooker...), bundle app hay Documents, nên không gây lỗi máy.",

        @"detailModuleGroup":   @"Cài đặt mô-đun riêng cho app",
        @"moduleFooter":        @"Để công tắc ở trạng thái mặc định (theo toàn cục) bằng cách không ghi đè: khi tùy chỉnh, công tắc nào bật/tắt sẽ ghi đè mức toàn cục cho riêng app này.",
        @"modFilesystem":       @"Chặn quét đường dẫn tệp (filesystem)",
        @"modDyld":             @"Ẩn thư viện đã nạp (dyld)",
        @"modSysctl":           @"Lọc sysctl / bootargs",
        @"modAntidebug":        @"Chống gỡ lỗi (anti-debug)",
        @"modObjc":             @"Chặn NSFileManager (Obj-C)",
        @"modStrings":          @"Lọc chuỗi dò jailbreak",
        @"modEnv":              @"Dọn biến môi trường (env)",

        @"cleanDoneTitle":      @"Hoàn tất dọn dẹp",
        @"cleanFilesFormat":    @"Đã dọn %lu file cache và %lu khóa dữ liệu trong container của app.",
        @"cleanNothing":        @"Không tìm thấy rác dò quét trong container của app.",
        @"cleanNoContainer":    @"App này chưa có container dữ liệu (chưa mở lần nào).",
        @"cleanManualFooter":   @"Thao tác thủ công chạy ngay trong Cài đặt; lần mở app tiếp theo tự dọn nếu công tắc trên đang bật."
    };
    NSDictionary *en = @{
        @"title":            @"Per-App Jailbreak Bypass",
        @"masterLabel":      @"Master switch",
        @"masterFooter":     @"Turning the master switch off disables every module for all apps. On by default.",
        @"presetHeader":    @"Quick security presets",
        @"presetStandard":  @"Standard (filesystem + anti-debug + env)",
        @"presetBalanced":  @"Balanced (add dyld + sysctl)",
        @"presetMaximum":   @"Maximum (all modules)",
        @"presetStealth":   @"Stealth (add string filter, silence logs)",
        @"appsHeader":      @"Installed apps (App Store / IPA)",
        @"appsFooter":      @"Shows only user apps installed from the App Store or IPA; system apps, hidden apps and package managers (Cydia/Sileo/Zebra...) are excluded. Tap an app to open its three sections: Hide, Clean var, Settings.",
        @"appsEnabled":     @"enabled",
        @"readyHint":       @"Requires iOS 15.0 - 18.0 (rootless, arm64). Restart the target app after changing.",
        @"filterPlaceholder": @"Search apps",
        @"off":             @"Off",
        @"on":              @"On",

        @"stateOn":         @"Hiding on",
        @"stateOff":        @"Off",
        @"cleanOn":         @"Auto-clean: on",
        @"cleanOff":        @"Auto-clean: off",
        @"sourceAppStore":  @"App Store",
        @"sourceSideload":  @"IPA / sideloaded",

        @"detailBypassGroup":   @"Hide this app",
        @"detailBypassSwitch":  @"Enable jailbreak hiding for this app",
        @"detailBypassFooter":  @"When enabled the tweak injects hooks into this app's process. Disabled apps are left untouched.",

        @"detailCleanGroup":    @"Clean detection residue (var)",
        @"cleanSwitch":         @"Auto-clean when the app launches",
        @"cleanButton":         @"Clean now inside this app's container",
        @"cleanFooter":         @"Only removes temporary cache files matching detection keywords and flagged NSUserDefaults keys inside this app's own container. It NEVER touches /var/jb, tweaks (ElleKit, libhooker...), the app bundle or Documents, so it cannot break the jailbreak.",

        @"detailModuleGroup":   @"Per-app module settings",
        @"moduleFooter":        @"Customized switches override the global level only for this app; leave untouched to follow global settings.",
        @"modFilesystem":       @"Block filesystem path scans",
        @"modDyld":             @"Hide loaded libraries (dyld)",
        @"modSysctl":           @"Filter sysctl / bootargs",
        @"modAntidebug":        @"Anti-debug guards",
        @"modObjc":             @"Block NSFileManager (Obj-C)",
        @"modStrings":          @"Jailbreak string filter",
        @"modEnv":              @"Scrub environment variables",

        @"cleanDoneTitle":      @"Cleanup finished",
        @"cleanFilesFormat":    @"Removed %lu cache file(s) and %lu data key(s) inside the app container.",
        @"cleanNothing":        @"No detection residue found in the app container.",
        @"cleanNoContainer":    @"This app has no data container yet (never launched).",
        @"cleanManualFooter":   @"Manual action runs from Settings now; with the switch above on, the app also self-cleans on its next launch."
    };
    NSDictionary *dict = [self isVietnamese] ? vi : en;
    return dict[key] ?: key;
}

@end
