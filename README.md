# HideRootLess Bypass 1.0.0

Per-app rootless jailbreak detection bypass. Bo qua phat hien jailbreak theo tung ung dung, iOS 15.0 - 18.0 (arm64, rootless).

---

## Tieng Viet

### Moi o ban 1.0.0
- **Chon tung ung dung (kiểu roothide):** vào Cài đặt → HideRootLess Bypass, bật công tắc cạnh từng app cần ẩn (game, ngân hàng...). App không bật không bị chèn hook, không ảnh hưởng hiệu năng.
- **Mạnh hơn với quét sâu:** bổ sung hook cho đường dẫn, thư viện dyld, sysctl/bootargs, anti-debug, NSFileManager và lọc chuỗi; danh sách từ khóa mở rộng cho rootless (Dopamine, palera1n, ElleKit, libhooker, TweakInject, Substitute, Sileo/Zebra/Cydia, frida/cycript/sshd...).
- **Hỗ trợ iOS 15.0 - 18.0, arm64, rootless** (Dopamine, palera1n, roothide...), phụ thuộc `ellekit`.
- **Song ngữ Việt/Anh:** giao diện tự đổi theo ngôn ngữ máy.
- **4 mức bảo mật nhanh:** Tiêu chuẩn / Cân bằng / Mạnh nhất / Tàng hình.
- Cổng tổng (master switch) mặc định bật; tắt là tắt mọi mô-đun.

### Cơ chế
- Tweak dylib nạp vào tiến trình app; cổng `Kelen_BypassActive()` đọc `com.kelen.deepbypass.plist`, chỉ chạy hook khi app đang bật.
- Mỗi hook kiểm tra cổng trước khi can thiệp; nếu không kích hoạt thì gọi thẳng hàm gốc.
- Sau khi đổi công tắc, thông báo Darwin `com.kelen.deepbypass/ReloadPrefs` làm mới cache; khởi động lại app mục tiêu để áp dụng.

### Build (Theos, không cần Mac)
```
make package THEOS_PACKAGE_SCHEME=rootless
```
File `.deb` nằm trong `packages/`. Cài bằng Sileo/Zebra/Filza, sau đó respring.
Gói này chỉ gồm mã nguồn, không kèm `.deb`; cần macOS + Theos để build.

### File thay đổi / thêm mới
Thư mục `KelenCore/` là tweak dylib:
- Mới: `TweakMain.m`, `KelenGate.m`, `KelenFileSystem.m`, `KelenDyld.m`, `KelenSysctl.m`, `KelenAntiDebug.m`, `KelenObjC.m`, `KelenBypass.plist`
- Sửa: `Makefile` (library.mk → tweak.mk), `KelenSearchBypassEngine.m`, `KelenBridgeSync.m`, `fishhook.c/h` (copy vào)
- Sửa: `../Kelen_MasterSync.h` (đường dẫn prefs thống nhất, API cổng)

Thư mục `HideApp/` là preference bundle (giao diện Cài đặt):
- Mới: `KelenStrings.h`, `KelenStrings.m`, `entry.plist`
- Sửa: `Makefile`, `HideAppController.m`

Gốc: `Makefile`, `control` (metadata rootless).

Các file cũ không còn được build, nằm trong `reference/` (mod_*.m, app dashboard HideRL, controller thừa...).

### Giới hạn
- Chặn kiểm tra phía máy (client-side). Không vô hiệu hóa được remote attestation / Play Integrity / TDS server-side; game dùng những cơ chế này có thể vẫn phát hiện.
- Không tăng hạn mức tài khoản, không ký lại app, không bỏ qua kiểm tra phần cứng.

---

## English

### New in 1.0.0
- **Per-app selection (roothide-style):** Settings → HideRootLess Bypass, enable the switch next to each app that must hide jailbreak (games, banking apps...). Disabled apps receive no hooks.
- **Stronger against deep scans:** added filesystem, dyld-image, sysctl/bootargs, anti-debug, NSFileManager and string-filter hooks; expanded keyword list for rootless environments (Dopamine, palera1n, ElleKit, libhooker, TweakInject, Substitute, Sileo/Zebra/Cydia, frida/cycript/sshd...).
- **iOS 15.0 - 18.0, arm64, rootless** (Dopamine, palera1n, roothide...), depends on `ellekit`.
- **Bilingual UI:** Vietnamese / English follows system language.
- **Four quick presets:** Standard / Balanced / Maximum / Stealth.
- Master switch on by default; turning it off disables every module.

### How it works
- The dylib loads into the app process; `Kelen_BypassActive()` reads `com.kelen.deepbypass.plist` and only runs hooks when that app is enabled.
- Each hook calls the gate first; when inactive it forwards to the original function.
- A Darwin notification (`com.kelen.deepbypass/ReloadPrefs`) refreshes the cache; restart the target app after toggling.

### Build (Theos)
```
make package THEOS_PACKAGE_SCHEME=rootless
```
Install the `.deb` from `packages/`, then respring.
This archive contains source only (no prebuilt `.deb`); build on macOS with Theos.

### Changed / added files
`KelenCore/` (tweak dylib):
- New: `TweakMain.m`, `KelenGate.m`, `KelenFileSystem.m`, `KelenDyld.m`, `KelenSysctl.m`, `KelenAntiDebug.m`, `KelenObjC.m`, `KelenBypass.plist`
- Modified: `Makefile` (library.mk → tweak.mk), `KelenSearchBypassEngine.m`, `KelenBridgeSync.m`, `fishhook.c/h`
- Modified: `../Kelen_MasterSync.h`

`HideApp/` (Preferences bundle):
- New: `KelenStrings.h`, `KelenStrings.m`, `entry.plist`
- Modified: `Makefile`, `HideAppController.m`

Root: `Makefile`, `control`. Obsolete sources kept under `reference/` and are not compiled.

### Limitations
- Client-side hiding only; cannot bypass remote attestation, Play Integrity or server-side risk checks.
- Does not raise account quotas, resign apps, or bypass hardware checks.
