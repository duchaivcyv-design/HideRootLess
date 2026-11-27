# Aggregate: tweak dylib (KelenCore) + preference bundle (HideApp).
# HideRL/ la app dashboard tham khao, KHONG build ban nay (khong inject duoc vao app khac).

TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += KelenCore
SUBPROJECTS += HideApp
SUBPROJECTS += HideRootLessApp

include $(THEOS_MAKE_PATH)/aggregate.mk
