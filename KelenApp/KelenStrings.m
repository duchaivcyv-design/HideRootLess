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
        @"doneMessage":     @"Cấu hình đã ghi; tweak sẽ áp dụng khi mở lại app.",

        @"tabBlacklist":    @"Blacklist",
        @"tabVarClean":     @"varClean",
        @"tabSetting":      @"Setting",
        @"searchPlaceholder": @"Tìm theo tên hoặc mã ứng dụng",
        @"blacklistFooter": @"Mặc định TẮT. Bật công tắc cho app nào thì tweak mới ẩn jailbreak cho riêng app đó; app tắt không bị can thiệp.",
        @"cleanSelectAll":  @"Chọn tất cả",
        @"cleanRun":        @"Dọn",
        @"cleanFooter":     @"Đánh dấu app cần dọn: khi app mở, tweak chỉ xóa file cache/tmp trùng từ khóa dò jailbreak và gỡ từng khóa nghi vấn trong NSUserDefaults, trong đúng container của app. Không đụng /var/jb, tinh chỉnh, bundle .app hay Documents.",
        @"cleanDoneTitle":  @"Đã ghi danh sách dọn",
        @"cleanDoneMessage": @"Các app được đánh dấu sẽ tự dọn ở lần mở tiếp theo. Việc dọn chạy trong tiến trình của chính app mục tiêu.",
        @"generalHeader":   @"CHUNG",
        @"whitelistLabel":  @"Chế độ Whitelist (chỉ app được bật mới ẩn)",
        @"whitelistFooter": @"Bật: chỉ app có công tắc bật mới được hook. Tắt (Blacklist): hook cho mọi app trừ app được tắt rõ ràng.",
        @"moduleGlobalHeader": @"Mô-đun toàn cục",
        @"rulesHeader":     @"Quy tắc varClean",
        @"rulesTitle":      @"Mở tệp quy tắc bằng Filza",
        @"rulesOpenMessage": @"Đường dẫn đã sao chép: /var/mobile/Library/Preferences/com.kelen.deepbypass.rules.plist. Hãy mở Filza để xem/chỉnh.",
        @"termsHeader":     @"Điều khoản",
        @"termsRowTitle":   @"Điều khoản & điều kiện sử dụng",
        @"termsFooter":     @"Đọc kỹ trước khi bật cho ứng dụng ngân hàng/thanh toán.",
        @"writeErrorTitle": @"Không ghi được cấu hình",
        @"writeErrorMessage": @"App chưa đủ quyền ghi file cấu hình chung. Hãy bật từ Cài đặt → HideRootLess Bypass, hoặc cài bản .deb qua Sileo/Zebra."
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
        @"doneMessage":     @"Configuration written; the tweak applies when the target app is reopened.",

        @"tabBlacklist":    @"Blacklist",
        @"tabVarClean":     @"varClean",
        @"tabSetting":      @"Setting",
        @"searchPlaceholder": @"Search by name or bundle identifier",
        @"blacklistFooter": @"OFF by default. Enable a switch to hide jailbreak only for that app; disabled apps are untouched.",
        @"cleanSelectAll":  @"Select all",
        @"cleanRun":        @"Clean",
        @"cleanFooter":     @"Mark apps to clean: on launch the tweak only removes detection-keyword cache/tmp files and flagged NSUserDefaults keys inside that app's own container. It never touches /var/jb, tweaks, the .app bundle or Documents.",
        @"cleanDoneTitle":  @"Clean list saved",
        @"cleanDoneMessage": @"Marked apps self-clean on their next launch; cleaning runs inside the target app's own process.",
        @"generalHeader":   @"GENERAL",
        @"whitelistLabel":  @"Whitelist mode (only enabled apps are hidden)",
        @"whitelistFooter": @"On: only switched-on apps are hooked. Off (Blacklist): hook every app except explicitly disabled ones.",
        @"moduleGlobalHeader": @"Global modules",
        @"rulesHeader":     @"varClean rules",
        @"rulesTitle":      @"Open rules file in Filza",
        @"rulesOpenMessage": @"Path copied: /var/mobile/Library/Preferences/com.kelen.deepbypass.rules.plist. Open Filza to view/edit.",
        @"termsHeader":     @"Terms",
        @"termsRowTitle":   @"Terms & conditions",
        @"termsFooter":     @"Read carefully before enabling banking or payment apps.",
        @"writeErrorTitle": @"Cannot write configuration",
        @"writeErrorMessage": @"This app lacks permission to write the shared plist. Enable apps from Settings → HideRootLess Bypass, or install the .deb via Sileo/Zebra."
    };
    NSDictionary *dict = [self isVietnamese] ? vi : en;
    return dict[key] ?: key;
}

@end
