# Ung dung cau hinh doc lap (SpringBoard icon): 3 tab Blacklist / varClean / Setting.
# Chi ghi file plist cau hinh chung; KHONG hook, KHONG nhat Preferences.framework.
# Cung dung /var/mobile/Library/Preferences/com.kelen.deepbypass.plist voi tweak dylib.

TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = KelenApp

KelenApp_FILES = \
    main.m \
    KelenStore.m \
    KelenStrings.m \
    KelenRootController.m \
    KelenVarCleanController.m \
    KelenSettingController.m \
    KelenTermsController.m

KelenApp_FRAMEWORKS = UIKit Foundation CoreFoundation
KelenApp_CFLAGS = -fobjc-arc -w
KelenApp_INFO_PLIST = KelenApp.plist
KelenApp_CODESIGN_FLAGS = -Sentitlements.plist

include $(THEOS_MAKE_PATH)/application.mk
