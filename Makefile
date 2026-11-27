# Aggregate:
#   KelenCore  - tweak dylib chen hook vao tien trinh ung dung dich
#   HideApp    - preference bundle (muc trong Cai dat, kieu roothide)
# KelenApp/ la ung dung doc lap: bi sandbox nen khong ghi duoc file plist chung,
#             KHONG dua vao ban build nay (chi giu lai tham khao).
# reference/ la ma nguon cu/tham khao, KHONG build.

TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += KelenCore
SUBPROJECTS += HideApp

include $(THEOS_MAKE_PATH)/aggregate.mk
