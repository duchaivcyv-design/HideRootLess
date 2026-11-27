# Preference bundle: danh sach ung dung bat/tat bypass tung app (giao dien cai dat).

TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless
SYSROOT = $(THEOS)/sdks/iPhoneOS16.5.sdk

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = HidePrefs

HidePrefs_FILES = HideAppController.m KelenAppDetailController.m KelenStrings.m
HidePrefs_INSTALL_PATH = /Library/PreferenceLoader/Preferences
HidePrefs_FRAMEWORKS = UIKit Foundation
HidePrefs_PRIVATE_FRAMEWORKS = Preferences
HidePrefs_LDFLAGS = -undefined dynamic_lookup
HidePrefs_CFLAGS = -fobjc-arc -w

include $(THEOS_MAKE_PATH)/bundle.mk
