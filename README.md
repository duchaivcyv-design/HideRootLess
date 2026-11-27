# HideRootLess Bypass 1.2.1

Bo qua phat hien jailbreak rootless theo **tung ung dung** (kiểu roothide) cho iOS 15.0 - 18.0, arm64, chay tren ElleKit / TweakInject. Song ngữ Việt / English (xem phần English phía dưới).

---

## Tiếng Việt

### 1. Vì sao các bản trước "bật tất cả mà ngân hàng/ZaloPay vẫn quét được" — 4 nguyên nhân đã sửa

1. **Filter plist rỗng khiến tweak không hề được nạp.**
   ElleKit (và libhooker/Substrate) chỉ `dlopen` tweak khi `Filter.Bundles`, `Filter.Classes` hoặc `Filter.Executables` khớp với tiến trình. File `KelenBypass.plist` trước đây để `Filter` rỗng -> không tiến trình nào nạp dylib -> không hook nào chạy.
   Sửa: `Filter.Classes = (UIApplication, UIResponder, NSObject)` để dylib được nạp vào mọi app UIKit; việc bật/tắt theo từng app vẫn do cổng `Kelen_BypassActive()` bên trong quyết định.

2. **Sai thư mục cài trên rootless.**
   ElleKit rootless quét thư mục `/var/jb/usr/lib/TweakInject/`, không phải `/Library/MobileSubstrate/DynamicLibraries/`.
   Sửa: `KelenBypass_INSTALL_PATH = /usr/lib/TweakInject` trong `KelenCore/Makefile`.

3. **App cấu hình độc lập bị sandbox, không ghi được file cấu hình chung.**
   `KelenApp/` chạy như app thường nên `writeToFile:` vào `/var/mobile/Library/Preferences/com.kelen.deepbypass.plist` bị sandbox chặn âm thầm -> công tắc không lưu, tweak đọc plist rỗng -> coi như app chưa bật.
   Sửa: bỏ `KelenApp` khỏi `SUBPROJECTS` (nguồn vẫn giữ thư mục để tham khảo). Cấu hình thực hiện trong **Cài đặt → HideRootLess Bypass** (preference bundle chạy trong Preferences, ghi được plist chung).

4. **Thiếu hook cho kiểu quét sâu và một hook gây fingerprint lệch.**
   - Bổ sung: `readdir` (lọc tên entry khi app liệt kê thư mục `/var`...), `execvp`, alias `stat$INODE64/lstat$INODE64`, `dlsym` (chặn symbol hook framework), `proc_pidpath` (ẩn đường tiến trình jailbreak), `-[NSURL checkResourceIsReachableAndReturnError:]`, `contentsOfDirectoryAtURL:...` / `enumeratorAtURL:...`, và chặn `objc_getClass/objc_lookUpClass` của tên class hook (MSHook..., ElleKit, Substitute, Cycript, Frida...).
   - Gỡ giả lập `uname()`: trả kernel lệch đời (iOS 18 mà báo Darwin 23.6.0) tự thân là dấu vật lạ; nay gọi thẳng hốc gốc.
   - Tinh gọn bộ lọc chuỗi: bỏ các từ generic (`tweak`, `detected`, `hook`, `bootstrap`) dễ chặn nhầm chuỗi bình thường của app.

### 2. Cách dùng

1. Cài gói `.deb` bằng Sileo/Zebra (thiết bị đã cài **ElleKit** và **PreferenceLoader**), rồi respring.
2. Mở **Cài đặt → HideRootLess Bypass**.
3. Bật công tắc tổng (mặc định bật), chọn mức nhanh (Tiêu chuẩn / Cân bằng / Mạnh nhất / Tàng hình) nếu muốn.
4. Chạm vào từng app cần ẩn (ZaloPay, app ngân hàng, game...), bật **"Bật ẩn jailbreak cho app"**. Tùy chọn bật/tắt từng mô-đun riêng cho app đó; không chỉnh gì thì theo mức toàn cục.
5. **Đóng hẳn app mục tiêu** (vuốt khỏi App Switcher) rồi mở lại; tweak chỉ gắn hook khi tiến trình khởi động.

Gói còn kèm ứng dụng độc lập **HideRootLess** trên SpringBoard với 3 tab kiểu roothide:
- **Blacklist**: ô tìm kiếm + danh sách app, mỗi app một công tắc; **mặc định TẮT**, chỉ app được bật mới bị ẩn jailbreak (ví dụ ZaloPay `vn.com.vng.zalopay`, TPBank `com.fpt.tpb.emobile`, VCB Digibank `com.tumadam.VCBMorde`).
- **varClean**: chọn app cần dọn tạm trùng từ khóa dò jailbreak; nút Chọn tất cả / Dọn; việc dọn thật chạy trong tiến trình của app khi mở lại.
- **Setting**: công tắc tổng, chế độ Whitelist (mặc định bật), preset nhanh, 7 mô-đun toàn cục, mở tệp quy tắc bằng Filza, và màn hình **Điều khoản & điều kiện** song ngữ VI/EN (phạm vi, giới hạn kỹ thuật, rủi ro jailbreak, an toàn dữ liệu, giấy phép). Nếu app chưa ghi được plist chung, màn hình Blacklist sẽ báo cảnh báo thay vì im lặng.

### 3. Kiến trúc và hợp đồng cấu hình

- File plist: `/var/mobile/Library/Preferences/com.kelen.deepbypass.plist`
- Darwin notification làm mới: `com.kelen.deepbypass/ReloadPrefs`
- Mỗi app là một dict:

```
<bundleID> = {
  "Enable": @(BOOL),
  "CleanResidue": @(BOOL),
  "KelenHookFileSystem": @(BOOL)   // tùy chọn, ghi đè toàn cục
  ...
}
```

- Mọi hook đều kiểm tra `Kelen_BypassActive()` (tổng + per-app) trước khi can thiệp; app chưa bật gọi thẳng hàm gốc, không tác động.
- Khóa mô-đun toàn cục: `KelenHookFileSystem`, `KelenHookDyld`, `KelenHookSysctl`, `KelenHookAntiDebug`, `KelenHookObjC`, `KelenHookStrings`, `KelenHookEnv` (thiếu khóa = mặc định bật).

### 4. Phạm vi hook hiện có (KelenCore)

- **Filesystem**: `stat/lstat/stat64/lstat64/stat$INODE64/lstat$INODE64`, `access/faccessat`, `fopen`, `open/openat`, `realpath`, `readlink`, `opendir/readdir/closedir`, `statfs`, `system/popen`, `execve/execvp/posix_spawn`, `connect` (cổng local daemon 22/2222/5900/27042/27043/31337/6666/5555).
- **Dyld**: `_dyld_get_image_name`, `_dyld_image_count`, `NSIsSymbolNameDefined`, `dlopen`, `dlsym`, `dladdr`.
- **Sysctl**: `sysctl` (xóa cờ `P_TRACED`, làm sạch tên tiến trình khả nghi), `sysctlbyname` (lọc `kern.bootargs`), `proc_pidpath`.
- **Anti-debug**: `ptrace(PT_DENY_ATTACH)` tự bám, `raise/kill` chặn `SIGTRAP`, `-[NSProcessInfo isDebuggerAttached]` trả NO.
- **Obj-C**: `NSFileManager` (exists/attributes/contents/enumerator/subpaths, cả biến thể URL), `NSData/NSString` đọc file, `-[UIApplication canOpenURL:]` chặn scheme kho tinh khai, `NSURL checkResourceIsReachable...`, `objc_getClass/objc_lookUpClass` chặn class hook framework.
- **Strings**: `strstr/strcmp/strcasecmp/strncmp` lọc từ khóa rootless (dopamine, palera1n, /var/jb, ellekit, libhooker, TweakInject, rocketbootstrap, frida, cycript, sileo, cydia...).
- **Env**: gạt biến `DYLD_*`, `MHL_*`, substrate/ellekit/... trong `environ`, `getenv()`, `-[NSProcessInfo environment]`.
- **Cleaner**: chỉ dọn file cache/tmp trùng từ khóa và xóa từng khóa nghi vấn trong `NSUserDefaults` ngay trong container app; không đụng `/var/jb`, tinh chỉnh, bundle `.app` hay Documents.

### 5. Build (Theos, macOS)

```
make package THEOS_PACKAGE_SCHEME=rootless
```

Gói `.deb` nằm trong `packages/`. GitHub Actions `.github/workflows/build.yml` tự build trên runner macOS (có vá `Preferences.tbd` cho SDK). Bản nộp là mã nguồn; thiết bị cần ElleKit + PreferenceLoader.

### 6. File thay đổi / thêm so với bản 1.1.4

- `KelenCore/KelenBypass.plist` — thêm `Filter.Classes` (sửa lỗi không nạp tweak).
- `KelenCore/Makefile` — `KelenBypass_INSTALL_PATH = /usr/lib/TweakInject`.
- `Makefile` gốc — gộp lại 3 subproject: `KelenCore`, `HideApp`, `KelenApp`.
- `control` — phiên bản 1.2.0, phụ thuộc `ellekit, preferenceloader`.
- `KelenCore/KelenFileSystem.m` — `readdir/closedir/execvp`, alias `stat$INODE64/lstat$INODE64`, mở rộng từ khóa và danh sách tên entry liệt kê thư mục.
- `KelenCore/KelenDyld.m` — thêm hook `dlsym`.
- `KelenCore/KelenSysctl.m` — gỡ giả lập `uname()`, thêm `proc_pidpath`.
- `KelenCore/KelenObjC.m` — `NSURL checkResourceIsReachable...`, hai hook NSFileManager biến thể URL, chặn `objc_getClass/objc_lookUpClass`.
- `KelenCore/KelenSearchBypassEngine.m` — tinh gọn từ khóa tránh false-positive.
- `KelenApp/` — app cấu hình 3 tab (Blacklist / varClean / Setting) + màn hình Điều khoản; ký bằng `entitlements.plist` (no-sandbox/no-container); `HideApp/` là bundle cấu hình dự phòng trong Cài đặt.

### 7. Giới hạn

- Chỉ ẩn dấu vết phía client; không vượt được remote attestation, Play Integrity, TDS/check phía server của ngân hàng; app nào kiểm tra phần cứng/quyền riêng tư sâu có thể vẫn cảnh báo.
- Không ký lại IPA, không nâng hạn mức tài khoản, không can thiệp thanh toán.
- Thiết bị phải đã rootless jailbreak (Dopamine/palera1n/roothide...) và cài ElleKit.

---

## English

### 1. Why previous builds did not hide anything (root causes fixed)

1. **Empty Filter plist = tweak never loaded.** ElleKit/libhooker/Substrate `dlopen` a tweak only when `Filter.Bundles`, `Filter.Classes` or `Filter.Executables` matches the process. The empty `Filter` meant no process loaded the dylib. Fixed with `Filter.Classes = (UIApplication, UIResponder, NSObject)`; per-app enable/disable still enforced inside via `Kelen_BypassActive()`.
2. **Wrong install directory on rootless.** ElleKit scans `/var/jb/usr/lib/TweakInject/`. Fixed `KelenBypass_INSTALL_PATH = /usr/lib/TweakInject`.
3. **The standalone configurator app was sandboxed** and could not write the shared plist, so switches never persisted. It now ships as `KelenApp` with `entitlements.plist` (no-sandbox/no-container) and shows a write-error alert when the device denies the plist; the PreferenceLoader bundle `HideApp/` remains as a fallback.
4. **Missing deep-scan hooks + one inconsistent spoof.** Added `readdir`, `execvp`, `stat$INODE64/lstat$INODE64`, `dlsym`, `proc_pidpath`, `NSURL checkResourceIsReachableAndReturnError:`, URL-based `NSFileManager` enumeration, and `objc_getClass/objc_lookUpClass` blocking. Removed the `uname()` spoof (kernel version mismatch itself looks suspicious); trimmed the string filter to avoid false positives.

### 2. Usage

1. Install the `.deb` in Sileo/Zebra (requires **ElleKit** and **PreferenceLoader**), then respring.
2. Open **Settings → HideRootLess Bypass**.
3. Keep the master switch on (default on); pick a preset if desired.
4. Tap each target app (ZaloPay, banking apps, games...) and enable **"Enable jailbreak hiding for this app"**; optional per-app module overrides.
5. **Force-quit the target app** and relaunch; hooks attach at process launch only.

The package also installs the standalone **HideRootLess** SpringBoard app with three roothide-style tabs:
- **Blacklist**: search field plus app list, one switch per app; **OFF by default**, only switched-on apps are hidden (e.g. ZaloPay `vn.com.vng.zalopay`, TPBank `com.fpt.tpb.emobile`, VCB Digibank `com.tumadam.VCBMorde`).
- **varClean**: mark apps for detection-keyword residue cleanup; Select All / Clean buttons; real cleanup runs inside that app's process on its next launch.
- **Setting**: master switch, Whitelist mode (default on), presets, seven global modules, Filza rules-file row, and a bilingual VI/EN **Terms & conditions** screen (scope, technical limits, jailbreak risks, data safety, license). A write-failure alert appears if the app cannot persist the shared plist.

### 3. Configuration contract

- Plist: `/var/mobile/Library/Preferences/com.kelen.deepbypass.plist`
- Darwin notification: `com.kelen.deepbypass/ReloadPrefs`
- Per-app entry: `{ "Enable": Bool, "CleanResidue": Bool, "<ModuleKey>": Bool (optional override) }`.
- Every hook checks `Kelen_BypassActive()` before acting; disabled apps call the original function untouched.

### 4. Build (Theos, macOS)

```
make package THEOS_PACKAGE_SCHEME=rootless
```

Output `.deb` in `packages/`; `.github/workflows/build.yml` builds on a macOS runner. Source-only release; device needs ElleKit + PreferenceLoader.

### 5. Changed files since 1.1.4

- `KelenCore/KelenBypass.plist` — `Filter.Classes` added.
- `KelenCore/Makefile` — TweakInject install path.
- Root `Makefile` — three subprojects: `KelenCore`, `HideApp`, `KelenApp`.
- `control` — 1.2.0, depends `ellekit, preferenceloader`.
- `KelenCore/KelenFileSystem.m`, `KelenDyld.m`, `KelenSysctl.m`, `KelenObjC.m`, `KelenSearchBypassEngine.m` — hooks and keywords as listed above.
- `KelenApp/` — three-tab configurator (Blacklist / varClean / Setting) plus the bilingual Terms screen, signed with `entitlements.plist`; `HideApp/` remains the PreferenceLoader fallback bundle.

### 6. Limitations

Client-side hiding only; cannot defeat server-side attestation/TDS/Play Integrity or hardware-based checks. Does not resign IPAs, raise account limits, or touch payments. Requires a rootless jailbreak with ElleKit.
