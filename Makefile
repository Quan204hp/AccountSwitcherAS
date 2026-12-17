ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES =

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AccountSwitcherAS
AccountSwitcherAS_FILES = Tweak.xm
AccountSwitcherAS_CFLAGS = -fobjc-arc
AccountSwitcherAS_FRAMEWORKS = UIKit Security
AccountSwitcherAS_EXTRA_FRAMEWORKS =

include $(THEOS_MAKE_PATH)/tweak.mk
