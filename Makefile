include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = Hoshino

Hoshino_FILES = main.m AppDelegate.m MusicTrack.m HoshinoPlayer.m HoshinoControls.m FolderBrowserViewController.m PlaylistViewController.m SongBrowserViewController.m
Hoshino_FRAMEWORKS = UIKit AVFoundation MediaPlayer QuartzCore CoreGraphics AssetsLibrary
Hoshino_RESOURCE_DIRS = resources
Hoshino_CFLAGS = -fobjc-arc
Hoshino_LDFLAGS = -miphoneos-version-min=6.0

include $(THEOS_MAKE_PATH)/application.mk

