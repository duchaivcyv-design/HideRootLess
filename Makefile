# Aggregate:
#   KelenCore  - tweak dylib chen hook vao tien trinh ung dung dich
#   HideApp    - preference bundle (muc trong Cai dat, kieu roothide)
#   KelenApp   - ung dung cau hinh doc lap 3 tab: Blacklist / varClean / Setting
#                (entitlements no-sandbox de ghi plist chung; neu thieu quyen se bao loi)
# reference/ la ma nguon cu/tham khao, KHONG build.

TARGET := iphone:clang:latest:15.0
ARCHS := arm64
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += KelenCore
SUBPROJECTS += HideApp
SUBPROJECTS += KelenApp

include $(THEOS_MAKE_PATH)/aggregate.mk
