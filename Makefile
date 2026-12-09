ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = FreeFireVN

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MizzeMenu

MizzeMenu_FILES = Tweak.xm \
	UI/MZTheme.m \
	UI/MZConfig.m \
	UI/MZSwitchRow.m \
	UI/MZSliderRow.m \
	UI/MZColorRow.m \
	UI/MZStatusPill.m \
	UI/MZFloatButton.m \
	UI/MZOverlayHUD.m \
	UI/MZMenuController.m \
	Bridge/MZBridge.m

MizzeMenu_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -IBridge -IUI
MizzeMenu_FRAMEWORKS = UIKit QuartzCore CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk
