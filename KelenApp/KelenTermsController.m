#import "KelenTermsController.h"
#import "KelenStrings.h"

@implementation KelenTermsController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;
    self.title = [KelenStrings t:@"termsRowTitle"];
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                      target:self action:@selector(doneTapped)];

    UITextView *textView = [[UITextView alloc] initWithFrame:self.view.bounds];
    textView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    textView.editable = NO;
    textView.font = [UIFont systemFontOfSize:15];
    textView.textContainerInset = UIEdgeInsetsMake(16, 16, 16, 16);
    textView.text = [self termsText];
    [self.view addSubview:textView];
}

- (void)doneTapped {
    [self.navigationController popViewControllerAnimated:YES];
}

- (NSString *)termsText {
    if ([KelenStrings isVietnamese]) {
        return @""
        "ĐIỀU KHOẢN VÀ ĐIỀU KIỆN SỬ DỤNG HIDEROOTLESS BYPASS (phiên bản 1.2.2)\n\n"
        "1. GIỚI THIỆU\n"
        "HideRootLess Bypass là tinh chỉnh (tweak) dùng cho thiết bị đã jailbreak rootless trên iOS 15.0–18.0 (arm64). Mục đích duy nhất: ẩn dấu vết jailbreak theo từng ứng dụng, giúp ứng dụng không nhận diện sai thiết bị đã được sửa đổi khi người dùng bật công tắc cho riêng ứng dụng đó. Phần mềm được cung cấp NGUYÊN TRẠNG (AS IS), không kèm bảo hành dưới bất kỳ hình thức nào, dù rõ ràng hay ngầm định.\n\n"
        "2. CÁCH HOẠT ĐỘNG CƠ BẢN\n"
        "- Công tắc tổng bật/tắt toàn bộ mô-đun; mặc định bật.\n"
        "- Chế độ Whitelist (mặc định): chỉ ứng dụng được bật công tắc mới được can thiệp; mọi công tắc ứng dụng ở mặc định TẮT.\n"
        "- Chế độ Blacklist: áp dụng cho mọi ứng dụng trừ ứng dụng được tắt rõ ràng.\n"
        "- Bảy mô-đun: Filesystem (chặn quét đường dẫn tệp), Dyld (ẩn thư viện đã nạp), Sysctl (lọc thông tin hệ thống và bootargs), Anti-Debug (chống gỡ lỗi), Objective-C (chặn NSFileManager và truy vấn class), Strings (lọc chuỗi dò jailbreak), Environment (dọn biến môi trường).\n"
        "- Tính năng dọn var chỉ thao tác trong container của chính ứng dụng mục tiêu.\n\n"
        "3. PHẠM VI KỸ THUẬT VÀ GIỚI HẠN\n"
        "- Chỉ ẩn dấu vết phía client trên máy: đường dẫn tệp khả nghi, tên thư viện đã nạp, biến môi trường, cờ trạng thái gỡ lỗi, tên tiến trình khả nghi, chuỗi dò trong bộ nhớ và vài API kiểm tra phổ biến.\n"
        "- KHÔNG thể vượt kiểm tra phía máy chủ: chứng thực từ xa (remote attestation), Play Integrity, TDS/RASP của ngân hàng, sơ đồ ký lại ứng dụng hay các kiểm tra phần cứng/bảo mật sâu.\n"
        "- Ứng dụng ngân hàng, ví điện tử và game chống gian lận có thể vẫn cảnh báo hoặc từ chối giao dịch nếu chính sách phía máy chủ yêu cầu thiết bị nguyên bản. Phần mềm không đọc, không sửa, không gửi số dư, lịch sử giao dịch, mật khẩu, mã OTP hay thông tin định danh.\n"
        "- Không ký lại (resign) IPA, không cấp chứng ký, không mở khóa tài khoản, không nâng hạn mức, không bỏ giới hạn độ tuổi hay khu vực.\n"
        "- Một số thư mục hệ thống và dấu vết của chính trình jailbreak (ví dụ thư mục gốc /var/jb) không bị xóa, vì xóa sẽ làm hỏng jailbreak và toàn bộ tinh chỉnh.\n\n"
        "4. RỦI RO KHI SỬ DỤNG JAILBREAK\n"
        "- Jailbreak làm giảm mức bảo mật của thiết bị, có thể vô hiệu hóa một số cơ chế bảo vệ của Apple và của ứng dụng tài chính.\n"
        "- Cài tinh chỉnh không tương thích có thể gây xung đột, khởi động lặp vào chế độ an toàn (safe mode) hoặc mất dữ liệu. Nên sao lưu đầy đủ (backup) trước khi cài gói tinh chỉnh.\n"
        "- Việc bật tinh chỉnh cho ứng dụng ngân hàng có thể vi phạm điều khoản sử dụng (EULA) của nhà phát hành ứng dụng; người dùng hoàn toàn chịu trách nhiệm pháp lý và hậu quả sử dụng.\n"
        "- Thiết bị jailbreak có thể không được bảo hành chính hãng, không nhận bản cập nhật OTA thông thường và rủi ro lộ dữ liệu cá nhân cao hơn khi cài nguồn lạ.\n\n"
        "5. AN TOÀN DỮ LIỆU\n"
        "- Tính năng dọn var chỉ xóa file tạm trùng từ khóa dò jailbreak trong Caches/tmp và gỡ từng khóa nghi vấn trong NSUserDefaults của container ứng dụng; KHÔNG xóa Documents, KHÔNG đụng /var/jb, KHÔNG xóa tinh chỉnh (ElleKit, libhooker, TweakInject...), KHÔNG xóa bundle .app của ứng dụng.\n"
        "- Phần mềm không thu thập, không truyền và không phân tích dữ liệu cá nhân; không yêu cầu nhập tài khoản, mật khẩu hay OTP ở bất kỳ màn hình nào.\n"
        "- File cấu hình nằm ngay trên thiết bị tại: /var/mobile/Library/Preferences/com.kelen.deepbypass.plist. Người dùng có thể xóa file này để khôi phục cấu hình mặc định.\n\n"
        "6. CÀI ĐẶT VÀ VẬN HÀNH\n"
        "- Yêu cầu: iOS 15.0–18.0 arm64, jailbreak rootless (Dopamine, palera1n, roothide...), đã cài ElleKit và PreferenceLoader.\n"
        "- Sau khi thay đổi công tắc, đóng hẳn ứng dụng mục tiêu (vuốt khỏi App Switcher) rồi mở lại; hook chỉ được gắn khi tiến trình khởi động.\n"
        "- Nếu ứng dụng lỗi hoặc bất ổn: tắt công tắc của ứng dụng đó, respring (khởi động lại SpringBoard) hoặc khởi động lại máy.\n"
        "- Nút dọn var chỉ đánh dấu ứng dụng; việc dọn thực sự do tweak thực hiện trong tiến trình của ứng dụng khi nó được mở lần tới.\n\n"
        "7. GIẤY PHÉP VÀ SỬ DỤNG\n"
        "- Chỉ sử dụng cho mục đích cá nhân và nghiên cứu học tập.\n"
        "- Cấm bán lại, đóng gói thương mại, gắn vào gói trả phí hoặc tuyên bố là sản phẩm chính thức của Apple, ngân hàng, ZaloPay hay bất kỳ nhà phát hành nào khi chưa được cho phép bằng văn bản.\n"
        "- Tên gọi sản phẩm chỉ mang tính mô tả kỹ thuật; phần mềm độc lập với tất cả thương hiệu được nhắc tới.\n\n"
        "8. ĐIỀU KHOẢN CUỐI\n"
        "- Người dùng xác nhận đã đọc, hiểu và đồng ý với toàn bộ nội dung trên trước khi bật công tắc cho bất kỳ ứng dụng nào.\n"
        "- Tác giả không chịu trách nhiệm cho thiệt hại trực tiếp hay gián tiếp (mất dữ liệu, khóa ứng dụng, hạn chế tài khoản, lỗi máy) phát sinh từ việc sử dụng tinh chỉnh này.\n"
        "- Các bản cập nhật sau có thể thay đổi phạm vi hook; danh sách chi tiết được ghi trong README đi kèm mã nguồn.";
    }
    return @""
    "HIDEROOTLESS BYPASS TERMS AND CONDITIONS (version 1.2.2)\n\n"
    "1. INTRODUCTION\n"
    "HideRootLess Bypass is a tweak for rootless-jailbroken devices on iOS 15.0-18.0 (arm64). Its sole purpose is to hide jailbreak traces per app when the user enables the switch for that app. The software is provided AS IS, without warranty of any kind, express or implied.\n\n"
    "2. BASIC BEHAVIOUR\n"
    "- The master switch enables/disables all modules; on by default.\n"
    "- Whitelist mode (default): only apps with their switch enabled are hooked; every app switch defaults to OFF.\n"
    "- Blacklist mode: applies to all apps except those explicitly turned off.\n"
    "- Seven modules: Filesystem, Dyld, Sysctl, Anti-Debug, Objective-C, Strings, Environment.\n"
    "- Residue cleaning operates only inside the target app's own container.\n\n"
    "3. TECHNICAL SCOPE AND LIMITATIONS\n"
    "- Hides client-side traces only: suspicious file paths, loaded library names, environment variables, debugger flags, suspicious process names, memory scan strings and several common check APIs.\n"
    "- Cannot bypass server-side checks: remote attestation, Play Integrity, banking TDS/RASP, app resigning or deep hardware/security checks.\n"
    "- Banking, e-wallet and anti-cheat apps may still warn or refuse transactions when their server policy requires a stock device. This software never reads, modifies or transmits balances, transactions, passwords, OTPs or identifiers.\n"
    "- Does not resign IPAs, provide signing certificates, unlock accounts, raise limits or bypass region/age restrictions.\n"
    "- System jailbreak locations such as /var/jb are never deleted; doing so would break the jailbreak and all tweaks.\n\n"
    "4. JAILBREAK RISKS\n"
    "- Jailbreaking reduces device security and may disable protections used by Apple and financial apps.\n"
    "- Incompatible tweaks may cause conflicts, safe-mode loops or data loss. Back up before installing tweaks.\n"
    "- Enabling this tweak for banking apps may violate the app vendor's EULA; the user bears full responsibility.\n"
    "- Jailbroken devices may lose official warranty, normal OTA updates and face higher personal-data risk from untrusted sources.\n\n"
    "5. DATA SAFETY\n"
    "- Residue cleaning only removes temporary files matching detection keywords in Caches/tmp and flagged NSUserDefaults keys inside the app container; it never touches Documents, /var/jb, tweaks (ElleKit, libhooker, TweakInject...) or the .app bundle.\n"
    "- The software collects, transmits and analyzes no personal data and never asks for credentials or OTP.\n"
    "- The configuration file lives on device at /var/mobile/Library/Preferences/com.kelen.deepbypass.plist; delete it to reset.\n\n"
    "6. INSTALLATION AND OPERATION\n"
    "- Requires iOS 15.0-18.0 arm64, rootless jailbreak (Dopamine, palera1n, roothide...), ElleKit and PreferenceLoader installed.\n"
    "- After changing switches, force-quit the target app and reopen it; hooks attach at process launch.\n"
    "- If an app misbehaves, disable its switch, respring or reboot.\n"
    "- The clean switch only marks the app; actual cleaning runs inside that app's process on its next launch.\n\n"
    "7. LICENSE AND USE\n"
    "- For personal use and educational research only.\n"
    "- Resale, commercial repackaging, bundling into paid packages or impersonating an official product of Apple, banks, ZaloPay or any vendor is prohibited without written permission.\n"
    "- Product names are descriptive only; the software is independent of every trademark mentioned.\n\n"
    "8. FINAL TERMS\n"
    "- By enabling a switch for any app you confirm that you have read, understood and accepted these terms.\n"
    "- The author is not liable for direct or indirect damage (data loss, app lockout, account restrictions, device faults) arising from use of this tweak.\n"
    "- Future updates may change hook coverage; see the README shipped with the source for details.";
}

@end
