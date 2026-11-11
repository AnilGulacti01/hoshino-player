#import "PlaylistViewController.h"
#import "MusicTrack.h"

@class PlaylistEditorViewController;
@interface PlaylistViewController () <UIAlertViewDelegate>
@property (nonatomic, strong) NSMutableArray *records;
- (NSString *)recordsPath;
- (void)saveRecords;
- (void)playRecordAtIndex:(NSInteger)index;
- (void)renameRecordAtIndex:(NSInteger)index;
@end

@interface PlaylistEditorViewController : UITableViewController <UIAlertViewDelegate, UISearchBarDelegate>
@property (nonatomic, weak) PlaylistViewController *owner;
@property (nonatomic, assign) NSInteger recordIndex;
@property (nonatomic, strong) NSArray *filteredTracks;
@property (nonatomic, strong) UISearchBar *searchBar;
- (id)initWithOwner:(PlaylistViewController *)owner index:(NSInteger)index;
@end

@implementation PlaylistViewController

- (id)initWithTracks:(NSArray *)tracks {
    self = [super initWithStyle:UITableViewStyleGrouped];
    if (self) {
        self.allTracks = tracks;
        NSString *path = [self recordsPath];
        NSArray *saved = [NSArray arrayWithContentsOfFile:path];
        self.records = saved ? [saved mutableCopy] : [NSMutableArray array];
    }
    return self;
}

- (NSString *)recordsPath {
    NSString *documents = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    return [documents stringByAppendingPathComponent:@"Playlists.plist"];
}

- (void)viewDidLoad {
    [super viewDidLoad]; self.title = @"Çalma listeleri";
    self.tableView.backgroundColor = [UIColor colorWithRed:.055 green:.067 blue:.11 alpha:1];
    self.tableView.separatorColor = [UIColor colorWithRed:.18 green:.20 blue:.29 alpha:1];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(createPlaylist)];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Kapat" style:UIBarButtonItemStylePlain target:self action:@selector(close)];
}
- (void)close { [self.navigationController dismissViewControllerAnimated:YES completion:nil]; }
- (void)saveRecords { [self.records writeToFile:[self recordsPath] atomically:YES]; [self.tableView reloadData]; }
- (void)createPlaylist {
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Yeni çalma listesi" message:@"Bir ad ver" delegate:self cancelButtonTitle:@"Vazgeç" otherButtonTitles:@"Oluştur", nil];
    alert.alertViewStyle = UIAlertViewStylePlainTextInput; alert.tag = 1; [alert show];
}
- (void)renameRecordAtIndex:(NSInteger)index {
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Liste adını değiştir" message:nil delegate:self cancelButtonTitle:@"Vazgeç" otherButtonTitles:@"Kaydet", nil];
    alert.alertViewStyle = UIAlertViewStylePlainTextInput; alert.tag = index + 100;
    [alert textFieldAtIndex:0].text = self.records[index][@"name"]; [alert show];
}
- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex != 1) return;
    NSString *name = [[[alertView textFieldAtIndex:0].text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] copy];
    if (!name.length) return;
    if (alertView.tag == 1) {
        [self.records addObject:@{ @"name": name, @"paths": @[] }]; [self saveRecords];
        PlaylistEditorViewController *editor = [[PlaylistEditorViewController alloc] initWithOwner:self index:self.records.count - 1];
        [self.navigationController pushViewController:editor animated:YES];
    } else {
        NSInteger index = alertView.tag - 100;
        if (index >= 0 && index < (NSInteger)self.records.count) {
            NSMutableDictionary *record = [self.records[index] mutableCopy]; record[@"name"] = name; self.records[index] = record; [self saveRecords];
            self.navigationController.topViewController.title = name;
        }
    }
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.records.count; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"Playlist"; UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
    NSDictionary *record = self.records[indexPath.row]; cell.textLabel.text = record[@"name"];
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu şarkı", (unsigned long)[record[@"paths"] count]];
    cell.backgroundColor = [UIColor colorWithRed:.10 green:.12 blue:.19 alpha:1];
    cell.textLabel.textColor = [UIColor whiteColor]; cell.detailTextLabel.textColor = [UIColor colorWithWhite:.65 alpha:1];
    cell.textLabel.backgroundColor = [UIColor clearColor]; cell.detailTextLabel.backgroundColor = [UIColor clearColor];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator; return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [self.navigationController pushViewController:[[PlaylistEditorViewController alloc] initWithOwner:self index:indexPath.row] animated:YES];
}
- (void)playRecordAtIndex:(NSInteger)index {
    NSDictionary *record = self.records[index]; NSArray *paths = record[@"paths"];
    if (!paths.count) {
        [[[UIAlertView alloc] initWithTitle:@"Liste boş" message:@"Önce bu listeye şarkı ekle." delegate:nil cancelButtonTitle:@"Tamam" otherButtonTitles:nil] show]; return;
    }
    if (self.playPlaylist) self.playPlaylist(record[@"name"], paths);
    [self.navigationController dismissViewControllerAnimated:YES completion:nil];
}
@end

@implementation PlaylistEditorViewController
- (id)initWithOwner:(PlaylistViewController *)owner index:(NSInteger)index {
    self = [super initWithStyle:UITableViewStyleGrouped];
    if (self) { self.owner = owner; self.recordIndex = index; }
    return self;
}
- (void)viewDidLoad {
    [super viewDidLoad]; self.title = self.owner.records[self.recordIndex][@"name"];
    self.tableView.backgroundColor = [UIColor colorWithRed:.055 green:.067 blue:.11 alpha:1];
    self.tableView.separatorColor = [UIColor colorWithRed:.18 green:.20 blue:.29 alpha:1];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Ad değiştir" style:UIBarButtonItemStylePlain target:self action:@selector(rename)];
    self.filteredTracks = self.owner.allTracks;
    self.searchBar = [[UISearchBar alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 44)];
    self.searchBar.delegate = self; self.searchBar.placeholder = @"Listeye şarkı ara"; self.searchBar.barStyle = UIBarStyleBlack;
    self.tableView.tableHeaderView = self.searchBar;
}
- (void)rename { [self.owner renameRecordAtIndex:self.recordIndex]; }
- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)text {
    if (!text.length) self.filteredTracks = self.owner.allTracks;
    else {
        NSMutableArray *matches = [NSMutableArray array];
        for (SenceTrack *track in self.owner.allTracks) {
            if ([track.title rangeOfString:text options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location != NSNotFound ||
                [track.artist rangeOfString:text options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location != NSNotFound ||
                [[track.filePath lastPathComponent] rangeOfString:text options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location != NSNotFound) [matches addObject:track];
        }
        self.filteredTracks = matches;
    }
    [self.tableView reloadData];
}
- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar { [searchBar resignFirstResponder]; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return section ? @"Listeye eklenecek şarkılar" : nil; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return section ? self.filteredTracks.count : 1; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"Song"; UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
    if (indexPath.section == 0) { cell.textLabel.text = @"Bu listeyi çal"; cell.detailTextLabel.text = nil; cell.accessoryType = UITableViewCellAccessoryNone; }
    else {
        SenceTrack *track = self.filteredTracks[indexPath.row]; cell.textLabel.text = track.title; cell.detailTextLabel.text = track.artist;
        NSArray *selected = self.owner.records[self.recordIndex][@"paths"];
        cell.accessoryType = [selected containsObject:track.filePath] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    }
    cell.backgroundColor = [UIColor colorWithRed:.10 green:.12 blue:.19 alpha:1];
    cell.textLabel.textColor = [UIColor whiteColor]; cell.detailTextLabel.textColor = [UIColor colorWithWhite:.65 alpha:1];
    cell.textLabel.backgroundColor = [UIColor clearColor]; cell.detailTextLabel.backgroundColor = [UIColor clearColor];
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0) { [self.owner playRecordAtIndex:self.recordIndex]; return; }
    SenceTrack *track = self.filteredTracks[indexPath.row];
    NSMutableDictionary *record = [self.owner.records[self.recordIndex] mutableCopy];
    NSMutableArray *paths = [record[@"paths"] mutableCopy];
    if ([paths containsObject:track.filePath]) [paths removeObject:track.filePath]; else [paths addObject:track.filePath];
    record[@"paths"] = paths; self.owner.records[self.recordIndex] = record; [self.owner saveRecords];
    [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
}
@end
