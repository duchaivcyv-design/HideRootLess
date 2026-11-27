# HideRootLess Bypass 1.2.2

Bo qua phat hien jailbreak rootless theo **tung ung dung** (kiểu roothide) cho iOS 15.0 - 18.0, arm64, chay tren ElleKit / TweakInject. Song ngữ Việt / English (xem phần English phía dưới).

---

## Tiếng Việt

### 1. Vì sao các bản trước "bật tất cả mà ngân hàng/ZaloPay vẫn quét được" — 4 nguyên nhân đã sửa

1. **Filter plist rỗng khiến tweak không hề được nạp.**
   ElleKit (và libhooker/Substrate) chỉ `dlopen` tweak khi `Filter.Bundles`, `Filter.Classes` hoặc `Filter.Executables` khớp với tiến trình. File `KelenBypass.plist` trước đây để `Filter` rỗng -> không tiến trình nào nạp dylib -> không hook nào chạy.
   Sửa: `Filter.Classes = (UIApplication, UIResponder)` để dylib được nạp vào app UIKit; bên trong `Kelen_TweakShouldSkip()` + `Kelen_BypassActive()` tiếp tục lọc theo tiến trình và theo từng app đã bật.

2. **Sai thư mục cài trên rootless.**
   ElleKit rootless quét thư mục `/var/jb/usr/lib/TweakInject/`, không phải `/Library/MobileSubstrate/DynamicLibraries/`.
   Sửa: `KelenBypass_INSTALL_PATH = /usr/lib/TweakInject` trong `KelenCore/Makefile`.

3. **App cấu hình độc lập ghi không nổi file cấu hình chung.**
   `KelenApp/` trước đây bị sandbox nên `writeToFile:` vào `/var/mobile/Library/Preferences/com.kelen.deepbypass.plist` bị chặn âm thầm.
   Sửa: cấp entitlements `platform-application`, `no-sandbox`, `no-container`; `save` tự tạo thư mục trước khi ghi; khi ghi lỗi sẽ hiện cảnh báo trên app thay vì im lặng. Nếu thiết bị vẫn chặn, dùng tùy chọn trong Cài đặt khi có preference bundle.

4. **Thiếu hook cho kiểu quét sâu và một hook gây fingerprint lệch.**
   - Bổ sung: `readdir` (lọc tên entry khi app liệt kê thư mục `/var`...), `execvp`, alias `stat$INODE64/lstat$INODE64`, `dlsym` (chặn symbol hook framework), `proc_pidpath` (ẩn đường tiến trình jailbreak), `-[NSURL checkResourceIsReachableAndReturnError:]`, `contentsOfDirectoryAtURL:...` / `enumeratorAtURL:...`, và chặn `objc_getClass/objc_lookUpClass` của tên class hook (MSHook..., ElleKit, Substitute, Cycript, Frida...).
   - Gỡ giả lập `uname()`: trả kernel lệch đời (iOS 18 mà báo Darwin 23.6.0) tự thân là dấu vật lạ; nay gọi thẳng hốc gốc.
   - Tinh gọn bộ lọc chuỗi: bỏ các từ generic (`tweak`, `detected`, `hook`, `bootstrap`) dễ chặn nhầm chuỗi bình thường của app.

### 1b. Bản 1.2.2 — sửa văng SpringBoard / treo respring và app cấu hình thoát giữa chừng

Chập crash (`.ips`) ghi nhận `EXC_BAD_ACCESS (SIGSEGV, code=1)` tại `_rebind_symbols_for_image` → `rebind_symbols` → `Init_KFileSystem` trong **SpringBoard, assistivetouchd, UsageTrackingAgent, ospredictiond, UARPUpdaterServiceUSBPD**, lặp lại liên tục thành vòng respring.

Nguyên nhân:
1. `Filter.Classes` còn `NSObject` nên dylib bị nạp vào **mọi tiến trình hệ thống**, không chỉ app người dùng.
2. Fishhook ghi con trỏ symbol trong vùng `__DATA_CONST/__AUTH_CONST` của iOS 15–18 nhưng thiếu cờ `VM_PROT_COPY`; lệnh ghi bị kernel chặn (code=1 = write protection) ngay lúc đăng ký hook.
3. Constructor đăng ký hook ở cả tiến trình hệ thống và chính app cấu hình; `after-install` còn tự `killall -9 SpringBoard` biến lỗi nhỏ thành vòng khởi động lại.

Đã sửa:
- `fishhook.c`: dùng `VM_PROT_COPY`; bỏ qua ảnh thiếu symtab/dysymtab/indirect table và section rỗng; `vm_protect` lỗi thì bỏ qua không ghi; đăng ký callback cho ảnh nạp sau (`dyld_register_func_for_add_image`).
- `KelenBypass.plist`: chỉ còn `UIApplication`, `UIResponder`; bỏ `NSObject`.
- `TweakMain.m` + `KelenGate.m`: bỏ qua tiến trình `com.apple.*` và chính `com.kelen.deepbypass.app`; chỉ gọi `Init_*` khi master bật, app `Kelen_BypassActive()` và tương ứng `Kelen_ModuleActive()`.
- Bỏ `after-install` tự kill SpringBoard; sau khi cài, respring thủ công một lần.
- `KelenApp/KelenStore.m`: bọc `@try/@catch` khi liệt kê app, kiểm tra `respondsToSelector` trước mỗi `performSelector`; `save` tự tạo thư mục plist; chỉ phát thông báo reload khi ghi thành công.

Nếu gói gây lỗi boot: giữ âm lượng trong khi khởi động để vào safe mode, gỡ gói qua Sileo/Zebra rồi cài lại bản 1.2.2.

### 2. Cách dùng

1. Cài gói `.deb` bằng Sileo/Zebra (thiết bị đã jailbreak rootless và cài **ElleKit**), rồi respring thủ công một lần.
2. Mở ứng dụng độc lập **HideRootLess** (3 tab Blacklist / varClean / Setting).
3. Ở tab Setting: bật công tắc tổng (mặc định bật), chọn mức nhanh (Tiêu chuẩn / Cân bằng / Mạnh nhất / Tàng hình) nếu muốn.
4. Ở tab Blacklist: bật công tắc cho từng app cần ẩn (ZaloPay, app ngân hàng, game...); mặc định tất cả TẮT.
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

Gói `.deb` nằm trong `packages/`. GitHub Actions `.github/workflows/build.yml` tự build trên runner macOS. Bản nộp là mã nguồn; thiết bị cần ElleKit.

### 6. File thay đổi / thêm so với bản 1.1.4

- `KelenCore/KelenBypass.plist` — thêm `Filter.Classes` (sửa lỗi không nạp tweak).
- `KelenCore/Makefile` — `KelenBypass_INSTALL_PATH = /usr/lib/TweakInject`.
- `Makefile` gốc — gộp lại 3 subproject: `KelenCore`, `HideApp`, `KelenApp`.
- `control` — phiên bản 1.2.2, phụ thuộc `ellekit`.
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

1. **Empty Filter plist = tweak never loaded.** ElleKit/libhooker/Substrate `dlopen` a tweak only when `Filter.Bundles`, `Filter.Classes` or `Filter.Executables` matches the process. The empty `Filter` meant no process loaded the dylib. Fixed with `Filter.Classes = (UIApplication, UIResponder)`; `Kelen_TweakShouldSkip()` and `Kelen_BypassActive()` then filter by process and per-app state.
2. **Wrong install directory on rootless.** ElleKit scans `/var/jb/usr/lib/TweakInject/`. Fixed `KelenBypass_INSTALL_PATH = /usr/lib/TweakInject`.
3. **The standalone configurator app was sandboxed** and could not write the shared plist, so switches never persisted. It now ships as `KelenApp` with `entitlements.plist` (no-sandbox/no-container), creates the plist directory before saving, wraps app enumeration in try/catch, and shows a write-error alert when the device denies the plist.
4. **Missing deep-scan hooks + one inconsistent spoof.** Added `readdir`, `execvp`, `stat$INODE64/lstat$INODE64`, `dlsym`, `proc_pidpath`, `NSURL checkResourceIsReachableAndReturnError:`, URL-based `NSFileManager` enumeration, and `objc_getClass/objc_lookUpClass` blocking. Removed the `uname()` spoof (kernel version mismatch itself looks suspicious); trimmed the string filter to avoid false positives.

### 1b. 1.2.2 — SpringBoard crashes / respring loop fix

Crash reports show `EXC_BAD_ACCESS (SIGSEGV, code=1)` at `_rebind_symbols_for_image → rebind_symbols → Init_KFileSystem` in SpringBoard, assistivetouchd, UsageTrackingAgent, ospredictiond and other daemons, repeating into a respring loop. Causes and fixes:
- `NSObject` in `Filter.Classes` injected the dylib into every system daemon; removed, leaving only `UIApplication`/`UIResponder`.
- Fishhook wrote `__DATA_CONST/__AUTH_CONST` symbol pointers without `VM_PROT_COPY`; the kernel faulted writes on iOS 15–18. The shipped `fishhook.c` now uses `VM_PROT_COPY`, skips images lacking symbol tables/indirect tables and empty sections, ignores failed `vm_protect`, and registers an add-image callback for later `dlopen` images.
- Constructors now skip `com.apple.*` processes and `com.kelen.deepbypass.app`; modules initialize only when the master switch, `Kelen_BypassActive()` and `Kelen_ModuleActive()` all allow.
- Removed the automatic `killall -9 SpringBoard` after install; respring manually once after installing.
If a bad build boots-loops: hold volume up at boot to enter safe mode, uninstall in Sileo/Zebra, then install 1.2.2.

### 2. Usage

1. Install the `.deb` in Sileo/Zebra (device jailbroken rootless with **ElleKit**), then respring manually once.
2. Open the standalone **HideRootLess** app (Blacklist / varClean / Setting tabs).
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

Output `.deb` in `packages/`; `.github/workflows/build.yml` builds on a macOS runner. Source-only release; device needs ElleKit.

### 5. Changed files since 1.1.4

- `KelenCore/KelenBypass.plist` — `Filter.Classes` added.
- `KelenCore/Makefile` — TweakInject install path.
- Root `Makefile` — subprojects `KelenCore` and `KelenApp` (`HideApp/` source kept, not built).
- `control` — 1.2.2, depends `ellekit`.
- `KelenCore/fishhook.c` — `VM_PROT_COPY`, missing-table guards, add-image callback.
- `KelenCore/TweakMain.m`, `KelenCore/KelenGate.m` — skip system/configurator processes; module-level registration gates.
- `KelenCore/KelenBypass.plist` — `Filter.Classes` limited to `UIApplication`, `UIResponder`.

### 6. Limitations

Client-side hiding only; cannot defeat server-side attestation/TDS/Play Integrity or hardware-based checks. Does not resign IPAs, raise account limits, or touch payments. Requires a rootless jailbreak with ElleKit.
