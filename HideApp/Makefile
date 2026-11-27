TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME := HideRootLess
HideRootLess_FILES := main.m
HideRootLess_FRAMEWORKS := UIKit Foundation

# Chỉ giữ lại MobileCoreServices (để lấy LSApplicationWorkspace)
HideRootLess_PRIVATE_FRAMEWORKS := MobileCoreServices

# Bắt buộc phải có để bỏ qua các symbol private
HideRootLess_LDFLAGS := -undefined dynamic_lookup

HideRootLess_CFLAGS := -fobjc-arc
HideRootLess_INSTALL_PATH := /Applications
HideRootLess_INFO_PLIST := Resources/Info.plist

include $(THEOS_MAKE_PATH)/application.mk
