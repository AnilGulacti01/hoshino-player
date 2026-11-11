#import <UIKit/UIKit.h>

@interface FolderBrowserViewController : UITableViewController
@property (nonatomic, copy) NSString *folderPath;
@property (nonatomic, copy) NSString *destinationPath;
@property (nonatomic, copy) void (^completion)(NSUInteger imported, NSUInteger failed);
- (id)initWithFolder:(NSString *)folder destination:(NSString *)destination;
@end
