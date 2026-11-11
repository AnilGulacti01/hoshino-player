#import <UIKit/UIKit.h>
@class SenceTrack;

@interface SongBrowserViewController : UITableViewController <UISearchBarDelegate>
@property(nonatomic,strong) NSArray *allTracks;
@property(nonatomic,copy) void (^playTrack)(SenceTrack *track);
@property(nonatomic,copy) void (^addTrack)(SenceTrack *track);
- (id)initWithTracks:(NSArray *)tracks;
@end
