# 패키지 및 타겟 설정
THEOS_PACKAGE_DIR_NAME = debs
ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:14.0
TARGET_IPHONEOS_DEPLOYMENT_VERSION = 14.0
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = aooni

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ModMenu

# 소스 파일 목록
ModMenu_FILES = Tweak.x ModMenuUI.mm XigncodePatcher.mm XigncodePatcherAdvanced.mm DummyXigncode.mm fishhook.c

# 프레임워크 설정
ModMenu_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore

# 컴파일러 옵션
# -I./include: 헤더 파일(dobby.h)이 있는 폴더 지정
ModMenu_CFLAGS = -fobjc-arc -I./include
ModMenu_CFLAGS += -Wno-error=deprecated-declarations

# 링커 옵션
# -L./lib: 라이브러리 파일(libdobby.a)이 있는 폴더 지정
# -ldobby: libdobby.a 파일을 링크
ModMenu_LDFLAGS = -L./lib -ldobby

include $(THEOS_MAKE_PATH)/tweak.mk
