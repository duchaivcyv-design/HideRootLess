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
        @"presetStandard":  @"Tiêu chuẩn (file + anti-debug)",
        @"presetBalanced":  @"Cân bằng (thêm dyld + sysctl)",
        @"presetMaximum":   @"Mạnh nhất (tất cả mô-đun)",
        @"presetStealth":   @"Tàng hình (thêm lọc chuỗi, ẩn log)",
        @"appsHeader":      @"Ứng dụng áp dụng (chọn từng app)",
        @"appsFooter":      @"Bật công tắc cạnh ứng dụng cần ẩn dấu jailbreak (game, ngân hàng...). App không bật sẽ không bị chèn hook.",
        @"appsEnabled":     @"đang bật",
        @"readyHint":       @"Yêu cầu iOS 15.0 - 18.0 (rootless, arm64). Sau khi đổi, khởi động lại app mục tiêu.",
        @"filterPlaceholder": @"Tìm ứng dụng",
        @"off":             @"Tắt",
        @"on":              @"Bật"
    };
    NSDictionary *en = @{
        @"title":            @"Per-App Jailbreak Bypass",
        @"masterLabel":      @"Master switch",
        @"masterFooter":     @"Turning the master switch off disables every module for all apps. On by default.",
        @"presetHeader":    @"Quick security presets",
        @"presetStandard":  @"Standard (filesystem + anti-debug)",
        @"presetBalanced":  @"Balanced (add dyld + sysctl)",
        @"presetMaximum":   @"Maximum (all modules)",
        @"presetStealth":   @"Stealth (add string filter, silence logs)",
        @"appsHeader":      @"Target applications (pick per app)",
        @"appsFooter":      @"Enable the switch next to an app that must hide jailbreak (games, banking apps...). Apps left off receive no hooks.",
        @"appsEnabled":     @"enabled",
        @"readyHint":       @"Requires iOS 15.0 - 18.0 (rootless, arm64). Restart the target app after changing.",
        @"filterPlaceholder": @"Search apps",
        @"off":             @"Off",
        @"on":              @"On"
    };
    NSDictionary *dict = [self isVietnamese] ? vi : en;
    return dict[key] ?: key;
}

@end
