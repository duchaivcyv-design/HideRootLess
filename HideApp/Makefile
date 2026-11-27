TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME := HideRootLess
HideRootLess_FILES := main.m
HideRootLess_FRAMEWORKS := UIKit Foundation

# 1. Khai báo private framework chứa LSApplicationWorkspace và UIUtilities
HideRootLess_PRIVATE_FRAMEWORKS := MobileCoreServices UIUtilities

# 2. Bỏ qua lỗi undefined symbols (BẮT BUỘC khi dùng private framework)
HideRootLess_LDFLAGS := -undefined dynamic_lookup

HideRootLess_CFLAGS := -fobjc-arc
HideRootLess_INSTALL_PATH := /Applications
HideRootLess_INFO_PLIST := Resources/Info.plist
HideRootLess_CODESIGN_FLAGS := -Sentitlements.plist

include $(THEOS_MAKE_PATH)/application.mk
