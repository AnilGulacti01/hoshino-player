#import <UIKit/UIKit.h>

@interface PlaylistViewController : UITableViewController
@property (nonatomic, strong) NSArray *allTracks;
@property (nonatomic, copy) void (^playPlaylist)(NSString *name, NSArray *filePaths);
- (id)initWithTracks:(NSArray *)tracks;
@end
