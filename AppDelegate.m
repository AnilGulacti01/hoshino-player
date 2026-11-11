#import "AppDelegate.h"
#import "PlayerViewController.h"
#import <AssetsLibrary/AssetsLibrary.h>

@interface AppDelegate ()
@property (nonatomic, strong) ALAssetsLibrary *photoLibrary;
@property (nonatomic, assign) BOOL photoImportStarted;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor blackColor];
    self.window.rootViewController = [[PlayerViewController alloc] init];
    [self.window makeKeyAndVisible];
    NSURL *url = [launchOptions objectForKey:UIApplicationLaunchOptionsURLKey];
    if ([[url host] isEqualToString:@"save-wallpaper"]) [self performSelector:@selector(saveWallpaperToCameraRoll) withObject:nil afterDelay:1.0];
    return YES;
}

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(NSString *)sourceApplication annotation:(id)annotation {
    if (![[url scheme] isEqualToString:@"hoshinoplayer"] || ![[url host] isEqualToString:@"save-wallpaper"]) return NO;
    [self saveWallpaperToCameraRoll]; return YES;
}

- (void)saveWallpaperToCameraRoll {
    if (self.photoImportStarted) return;
    self.photoImportStarted = YES;
    NSString *statusPath = @"/var/mobile/Media/Hoshino-Photo-Import.txt";
    NSData *data = [NSData dataWithContentsOfFile:@"/var/mobile/Media/Hoshino-Wallpaper.png"];
    if (!data.length) { [@"ERROR: image file not found" writeToFile:statusPath atomically:YES encoding:NSUTF8StringEncoding error:nil]; return; }
    self.photoLibrary = [[ALAssetsLibrary alloc] init];
    [self.photoLibrary writeImageDataToSavedPhotosAlbum:data metadata:nil completionBlock:^(NSURL *assetURL, NSError *error) {
        NSString *result = error ? [NSString stringWithFormat:@"ERROR: %@", [error localizedDescription]] : [NSString stringWithFormat:@"OK: %@", [assetURL absoluteString]];
        [result writeToFile:statusPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
        self.photoLibrary = nil;
    }];
}

- (void)applicationDidEnterBackground:(UIApplication *)application { }
- (void)applicationWillEnterForeground:(UIApplication *)application { }

@end
