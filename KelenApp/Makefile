# Ung dung doc lap (SpringBoard icon): giao dien bat/tat bypass theo tung app.
# Chi ghi file plist cau hinh; KHONG hook, KHONG nhat Preferences.framework.
# Cung dung chung /var/mobile/Library/Preferences/com.kelen.deepbypass.plist voi tweak.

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
    KelenDetailController.m

KelenApp_FRAMEWORKS = UIKit Foundation
KelenApp_CFLAGS = -fobjc-arc -w

include $(THEOS_MAKE_PATH)/application.mk
