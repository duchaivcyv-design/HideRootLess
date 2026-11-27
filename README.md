# HideRootLess Bypass 1.1.3

Bộ qua phát hiện jailbreak rootless theo **từng ứng dụng** (kiểu roothide), kèm dọn dữ liệu dò quét (var) an toàn. iOS 15.0 - 18.0, arm64, rootless (Dopamine / palera1n / roothide...).

---

## Tiếng Việt

### Mới ở bản 1.1.0

**1. Giao diện theo từng app, đúng kiểu roothide (3 mục cho mỗi app):**
Mở **Cài đặt → HideRootLess Bypass**. Danh sách chỉ liệt kê app người dùng cài từ **App Store hoặc IPA**; tự loại app hệ thống (com.apple, /System), app ẩn và kho tinh chỉnh (Cydia/Sileo/Zebra/TrollStore...). Chạm vào một app để mở màn hình chi tiết gồm:

- **Ẩn app** — công tắc bật/tắt bypass cho riêng app đó (không phải một nút toàn cục).
- **Dọn dữ liệu dò quét (var)** — công tắc tự dọn khi mở app + nút "Dọn ngay trong container của app".
- **Cài đặt** — bật/tắt riêng 7 mô-đun cho app đó (file, dyld, sysctl, anti-debug, Obj-C, chuỗi, môi trường); không chỉnh gì thì theo mức toàn cục.

**2. Dọn var an toàn, không làm hỏng jailbreak:**
- Chỉ thao tác trong **container riêng của app**: `Library/Caches`, `tmp`, và các khóa nghi vấn trong `NSUserDefaults` (gỡ từng khóa, không xóa file plist).
- Tuyệt đối không đụng `/var/jb`, thư mục tinh chỉnh (ElleKit, libhooker, TweakInject, RocketBootstrap...), bundle `.app`, `Documents`.
- Chỉ xóa **file** trùng từ khóa dò jailbreak; không xóa thư mục; không xóa cả thư mục cache lớn.

**3. Ẩn mạnh hơn cho quét sâu (game, app ngân hàng, anti-cheat):**
- Thêm hook `statfs`; mở rộng danh sách từ khóa rootless (Dopamine, palera1n, roothide, Fugu15, Xina, TrollStore, boot-args, amfi...).
- Mô-đun môi trường: gạt biến `DYLD_*`, `MHL_*`, substrate/ellekit khỏi `environ` và `-[NSProcessInfo environment]`.
- Chặn `-[NSProcessInfo isDebuggerAttached]` trả về NO khi anti-debug bật.
- Mô-đun hiện có: filesystem (stat/lstat/access/fopen/open/openat/realpath/readlink/opendir/statfs; chặn `system`/`popen`/`execve`/`posix_spawn` lệnh dò jailbreak; chặn `connect` tới cổng local daemon 22/5900/27042...), dyld (ảnh/dlopen/dladdr/NSIsSymbolNameDefined), sysctl (P_TRACED, comm, bootargs, `uname` giả lập kernel stock), anti-debug (ptrace/raise/kill/isDebuggerAttached), NSFileManager + đọc file qua NSData/NSString + `canOpenURL:` scheme kho tinh khai (Obj-C), lọc chuỗi strstr/strcmp/strcasecmp/strncmp, env (scrub environ + `getenv`).

**4. Vận hành:**
- Công tắc tổng mặc định bật; app nào không bật thì không nhận hook nào.
- 4 mức nhanh: Tiêu chuẩn / Cân bằng / Mạnh nhất / Tàng hình (đã thêm mô-đun env).
- Song ngữ Việt/Anh theo ngôn ngữ máy; sau khi đổi cần khởi động lại app mục tiêu.

**5. Tăng cường quét sâu (bản 1.1.1, mọi hook vẫn kiểm tra cổng bật/tắt từng app):**
- `uname()` trả chuỗi kernel Darwin stock, xóa dấu jailbreak trong release/version.
- Chặn `execve`/`posix_spawn` khi đường dẫn chứa công cụ JB (frida, sshd, dropbear, filza, sileo...); chặn `connect` tới cổng local daemon (SSH 22/2222, VNC 5900, Frida 27042/27043, Cycript 31337...).
- Bộ lọc chuỗi thêm `strcasecmp`/`strncmp`; env thêm `getenv()`.
- Obj-C thêm: `subpathsOfDirectoryAtPath:error:`, `+dataWithContentsOfFile:`, `+stringWithContentsOfFile:encoding:error:`, và `-[UIApplication canOpenURL:]` chặn scheme `cydia://`, `sileo://`, `zebra://`, `filza://`, `trollstore://`...

### Sửa lỗi biên dịch trên CI Theos (bản 1.1.2)

- `HideApp/HideAppController.m`: bổ sung `@interface HideAppController : PSListController` kèm khai báo `+ (NSArray *)presets`. Trước đây thiếu interface nên `_prefs`, `_userApps`, `_specifiers` không được synthesize và `[[self class] presets]` báo "no visible @interface"; khai báo thêm property `specifiers`.
- `HideApp/KelenAppDetailController.h` (mới): tách khai báo class ra header để controller cha tham chiếu `[KelenAppDetailController class]` (trước đây chỉ `@class` forward nên báo "receiver for class message is a forward declaration"); `KelenAppDetailController.m` chuyển sang class extension và thêm property `specifiers` cho màn hình chi tiết.
- `HideApp/Resources/entry.plist`: dùng `PSLinkCell` + `isController` + `viewController = HideAppController` để mục Cài đặt mở đúng màn hình danh sách app.
- `KelenCore/KelenSysctl.m`: bổ sung `#import <sys/types.h>` cho kiểu `u_int`/`pid_t`.
- Bản 1.1.3: `HideApp/HideAppController.m` và `HideApp/KelenAppDetailController.m` bỏ khai báo lại `static const int PSGroupCell/PSSwitchCell/PSLinkCell/PSButtonCell`; các hằng này do `<Preferences/PSSpecifier.h>` (enum `PSCellType`) định nghĩa, khai báo trùng gây lỗi "redeclared as different kind of symbol" sau khi các lỗi 1.1.2 được dọn.

### Cơ chế và hợp đồng cấu hình

- Tệp cấu hình: `/var/mobile/Library/Preferences/com.kelen.deepbypass.plist`
- Thông báo làm mới: Darwin `com.kelen.deepbypass/ReloadPrefs`
- Mỗi app là một dict trong plist:

```
<bundleID> = {
  "Enable": @(BOOL),
  "CleanResidue": @(BOOL),
  "KelenHookFileSystem": @(BOOL)   // ghi đè toàn cục nếu có
  ...
}
```

- Tweak dylib nạp vào tiến trình; mọi hook kiểm tra `Kelen_BypassActive()` trước khi can thiệp; app tắt gọi thẳng hàm gốc.

### Build (Theos)

```
make package THEOS_PACKAGE_SCHEME=rootless
```

File `.deb` trong `packages/`; cài bằng Sileo/Zebra, rồi respring. Bản nộp là mã nguồn, không kèm `.deb`; cần macOS + Theos để build (workflow GitHub Actions `.github/workflows/build.yml` tự build trên runner macOS).

### File thay đổi / thêm mới so với 1.0.0

**KelenCore/ (tweak dylib):**
- Mới: `KelenCleaner.m` (dọn var an toàn), `KelenEnvShield.m` (mô-đun env)
- Sửa: `KelenGate.m` (cổng `Kelen_CleanResidueActive`, đăng ký env), `TweakMain.m` (gọi dọn khi khởi động), `KelenObjC.m` (`Init_KObjC` ngoài linkage, sửa lỗi link), `KelenAntiDebug.m` (chặn `isDebuggerAttached`), `KelenFileSystem.m` (hook `statfs` + `system`/`popen` + từ khóa mở rộng), `KelenSearchBypassEngine.m` (từ khóa mở rộng), `Makefile` (+2 file nguồn), `Kelen_MasterSync.h` (API mới)
- Đồng bộ: `../Kelen_MasterSync.h`
- Bản 1.1.1: `KelenSysctl.m` (+`uname` spoof), `KelenFileSystem.m` (+`execve`/`posix_spawn`/`connect`), `KelenSearchBypassEngine.m` (+`strcasecmp`/`strncmp`), `KelenEnvShield.m` (+`getenv`), `KelenObjC.m` (+`subpaths`/`dataWithContentsOfFile:`/`stringWithContentsOfFile:encoding:error:`/`canOpenURL:`), `Makefile` (+UIKit), `fishhook.h` (gỡ khai báo thừa)
- Sửa lỗi biên dịch (CI Theos): `KelenDyld.m` dùng đúng typedef Darwin `Dl_info` (không khai báo `struct Dl_info`); `KelenFileSystem.m` rebind thêm symbol `statfs$INODE64` (SDK 64-bit đổi tên `statfs`)

**HideApp/ (preference bundle):**
- Mới: `KelenAppDetailController.m` (màn hình 3 mục cho từng app)
- Sửa: `HideAppController.m` (lọc chỉ app App Store/IPA, dòng dẫn vào màn hình chi tiết, preset thêm env), `KelenStrings.m` (thêm khóa song ngữ), `Makefile` (+detail controller)
- `entry.plist` chuyển vào `Resources/` (Theos `bundle.mk` chỉ copy tài nguyên trong thư mục `Resources/` hoặc `RESOURCE_FILES`; đặt ở gốc bundle sẽ không vào `.bundle`)

Gốc: `control` (1.1.1). File cũ không build nằm trong `reference/`.

### Giới hạn

- Chẩn đoán phía client; không vượt được remote attestation / Play Integrity / TDS server-side; app dùng các cơ chế này có thể vẫn phát hiện.
- Không ký lại app, không tăng hạn mức tài khoản, không vô hiệu hóa kiểm tra phần cứng.

---

## English

### New in 1.1.0

**1. Per-app UI, roothide-style (three sections per app):**
Open **Settings → HideRootLess Bypass**. The list contains only user apps installed from the **App Store or IPA**; system apps (com.apple, /System), hidden apps and package managers (Cydia/Sileo/Zebra/TrollStore...) are filtered out. Tap an app to open its detail screen with:

- **Hide app** — on/off bypass switch for that specific app (no global-only toggle).
- **Clean detection residue (var)** — auto-clean-on-launch switch plus a "Clean now inside this app's container" button.
- **Settings** — per-app toggles for the seven modules (filesystem, dyld, sysctl, anti-debug, Obj-C, strings, env); untouched switches follow the global level.

**2. Safe residue cleanup that cannot break the jailbreak:**
- Operates only inside the app's own container: `Library/Caches`, `tmp`, and flagged `NSUserDefaults` keys (keys removed individually; the plist file is never deleted).
- Never touches `/var/jb`, tweak directories (ElleKit, libhooker, TweakInject, RocketBootstrap...), the `.app` bundle, or `Documents`.
- Removes only files matching detection keywords; directories are never deleted.

**3. Stronger against deep scans (games, banking apps, anti-cheat):**
- Added `statfs` hook; expanded rootless keyword list (Dopamine, palera1n, roothide, Fugu15, Xina, TrollStore, boot-args, amfi...).
- Environment module: scrubs `DYLD_*`, `MHL_*`, substrate/ellekit entries from `environ` and `-[NSProcessInfo environment]`.
- `-[NSProcessInfo isDebuggerAttached]` returns NO when anti-debug is on.
- Modules: filesystem (stat/lstat/access/fopen/open/openat/realpath/readlink/opendir/statfs; blocks `system`/`popen`/`execve`/`posix_spawn` probing commands; blocks `connect` to local daemon ports 22/5900/27042...), dyld (image names/dlopen/dladdr/NSIsSymbolNameDefined), sysctl (P_TRACED, comm, bootargs, `uname` spoofed to stock kernel), anti-debug (ptrace/raise/kill/isDebuggerAttached), NSFileManager + NSData/NSString file reads + `canOpenURL:` package-manager schemes (Obj-C), strstr/strcmp/strcasecmp/strncmp filter, env (environ scrub + `getenv`).

**4. Behavior:**
- Master switch on by default; disabled apps receive no hooks.
- Four presets: Standard / Balanced / Maximum / Stealth (env module included).
- Bilingual VI/EN; restart the target app after changing settings.

**5. Deep-scan hardening (1.1.1; every hook still gates on the per-app switch):**
- `uname()` returns a stock Darwin kernel string, removing jailbreak markers from release/version.
- Blocks `execve`/`posix_spawn` for jailbreak tool paths (frida, sshd, dropbear, filza, sileo...); blocks `connect` to local daemon ports (SSH 22/2222, VNC 5900, Frida 27042/27043, Cycript 31337...).
- String filter adds `strcasecmp`/`strncmp`; env module adds `getenv()`.
- Obj-C adds: `subpathsOfDirectoryAtPath:error:`, `+dataWithContentsOfFile:`, `+stringWithContentsOfFile:encoding:error:`, and `-[UIApplication canOpenURL:]` blocking `cydia://`, `sileo://`, `zebra://`, `filza://`, `trollstore://` schemes.

### Theos CI build fixes (1.1.2)

- `HideApp/HideAppController.m`: added `@interface HideAppController : PSListController` and the `+presets` declaration. Without an interface the `_prefs`, `_userApps` and `_specifiers` ivars were never synthesized and `[[self class] presets]` failed with "no visible @interface"; the `specifiers` property is now declared.
- `HideApp/KelenAppDetailController.h` (new): the class moved to a header so the parent controller can reference `[KelenAppDetailController class]` (a bare `@class` forward declaration produced "receiver for class message is a forward declaration"); the .m now uses a class extension and declares `specifiers` for the detail screen.
- `HideApp/Resources/entry.plist`: `PSLinkCell` with `isController` and `viewController = HideAppController` so the Settings entry opens the app list.
- `KelenCore/KelenSysctl.m`: added `<sys/types.h>` for the `u_int`/`pid_t` types.
- 1.1.3: `HideApp/HideAppController.m` and `HideApp/KelenAppDetailController.m` removed the local `static const int PSGroupCell/PSSwitchCell/PSLinkCell/PSButtonCell` copies; these constants are defined by `<Preferences/PSSpecifier.h>` (enum `PSCellType`), and redeclaring them produced "redeclared as different kind of symbol" errors once the earlier 1.1.2 errors were cleared.

### Configuration contract

- Prefs file: `/var/mobile/Library/Preferences/com.kelen.deepbypass.plist`
- Darwin refresh notification: `com.kelen.deepbypass/ReloadPrefs`
- Per-app entry: `{ "Enable": Bool, "CleanResidue": Bool, "<ModuleKey>": Bool (optional override) }`.

### Build (Theos)

```
make package THEOS_PACKAGE_SCHEME=rootless
```

Install the `.deb` from `packages/` with Sileo/Zebra, then respring. Source only; build on macOS with Theos (the GitHub Action builds on a macOS runner).

### Changed / added files since 1.0.0

**KelenCore/ (tweak dylib):**
- New: `KelenCleaner.m`, `KelenEnvShield.m`
- Modified: `KelenGate.m`, `TweakMain.m`, `KelenObjC.m` (link fix), `KelenAntiDebug.m`, `KelenFileSystem.m`, `KelenSearchBypassEngine.m`, `Makefile`, `Kelen_MasterSync.h`, `../Kelen_MasterSync.h`
- 1.1.1 additions: `KelenSysctl.m` (+`uname`), `KelenFileSystem.m` (+`execve`/`posix_spawn`/`connect`), `KelenSearchBypassEngine.m` (+`strcasecmp`/`strncmp`), `KelenEnvShield.m` (+`getenv`), `KelenObjC.m` (+`subpaths`/`dataWithContentsOfFile:`/`stringWithContentsOfFile:encoding:error:`/`canOpenURL:`), `Makefile` (+UIKit), `fishhook.h` (removed stale declaration)
- Build fixes (Theos CI): `KelenDyld.m` uses the Darwin typedef `Dl_info` (no `struct Dl_info`); `KelenFileSystem.m` also rebinds `statfs$INODE64` (64-bit SDK renames `statfs`)

**HideApp/ (preference bundle):**
- New: `KelenAppDetailController.m`
- Modified: `HideAppController.m`, `KelenStrings.m`, `Makefile`
- `entry.plist` moved under `Resources/` (Theos `bundle.mk` only copies resources from `Resources/` or `RESOURCE_FILES`; a plist at the bundle source root never reaches the `.bundle`)

Root: `control` (1.1.1). Legacy sources stay under `reference/` and are not compiled.

### Limitations

- Client-side hiding only; cannot bypass remote attestation, Play Integrity or server-side risk checks.
- Does not resign apps, raise quotas, or disable hardware checks.
