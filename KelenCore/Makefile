# Tweak chinh: nap vao tien trinh ung dung, bo qua phat hien jailbreak rootless.
# Build rootless (ElleKit / TweakInject), iOS 15.0 - 18.0, arm64.

TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = KelenBypass

# ElleKit rootless quet /var/jb/usr/lib/TweakInject/ de nap tweak.
# Dat dylib + plist canh nhau tai day; Theos rootless tu nop duong /_var/jb/...
KelenBypass_INSTALL_PATH = /usr/lib/TweakInject

KelenBypass_FILES = \
    TweakMain.m \
    KelenGate.m \
    KelenBridgeSync.m \
    KelenSearchBypassEngine.m \
    KelenFileSystem.m \
    KelenDyld.m \
    KelenSysctl.m \
    KelenAntiDebug.m \
    KelenObjC.m \
    KelenEnvShield.m \
    KelenCleaner.m \
    fishhook.c

KelenBypass_FRAMEWORKS = Foundation CoreFoundation UIKit
KelenBypass_CFLAGS = -w

include $(THEOS_MAKE_PATH)/tweak.mk

# Khong tu killall SpringBoard sau cai: tranh respring lap neu gap xung dot.
# Sau khi cai xong, user respring tay (hoac reboot) mot lan.
