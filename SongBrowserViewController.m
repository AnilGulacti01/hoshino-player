#import "SongBrowserViewController.h"
#import "MusicTrack.h"

@interface SongBrowserViewController ()
@property(nonatomic,strong) NSArray *results;
@property(nonatomic,strong) UISearchBar *searchBar;
@end

@implementation SongBrowserViewController
- (id)initWithTracks:(NSArray *)tracks { if((self=[super initWithStyle:UITableViewStylePlain])){self.allTracks=tracks;self.results=tracks;}return self; }
- (void)viewDidLoad {
    [super viewDidLoad];self.title=@"Tüm şarkılar";self.tableView.backgroundColor=[UIColor colorWithRed:.055 green:.067 blue:.11 alpha:1];
    self.tableView.separatorColor=[UIColor colorWithRed:.18 green:.20 blue:.29 alpha:1];
    self.searchBar=[[UISearchBar alloc] initWithFrame:CGRectMake(0,0,self.view.bounds.size.width,44)];self.searchBar.delegate=self;
    self.searchBar.placeholder=@"Şarkı adıyla ara";self.searchBar.barStyle=UIBarStyleBlack;self.tableView.tableHeaderView=self.searchBar;
    self.navigationItem.leftBarButtonItem=[[UIBarButtonItem alloc] initWithTitle:@"Kapat" style:UIBarButtonItemStylePlain target:self action:@selector(close)];
}
- (void)close {[self.navigationController dismissViewControllerAnimated:YES completion:nil];}
- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)text {
    if(!text.length)self.results=self.allTracks;
    else {NSMutableArray *matches=[NSMutableArray array];for(SenceTrack *track in self.allTracks)
        if([track.title rangeOfString:text options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location!=NSNotFound ||
           [track.artist rangeOfString:text options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location!=NSNotFound ||
           [[track.filePath lastPathComponent] rangeOfString:text options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location!=NSNotFound) [matches addObject:track];
        self.results=matches;}
    [self.tableView reloadData];
}
- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {[searchBar resignFirstResponder];}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{return self.results.count;}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *ID=@"AllSong";UITableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:ID];
    if(!cell){cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:ID];
        UIButton *add=[UIButton buttonWithType:UIButtonTypeCustom];add.frame=CGRectMake(0,0,42,42);
        [add setTitle:@"+" forState:UIControlStateNormal];[add setTitleColor:[UIColor colorWithRed:.80 green:.82 blue:1 alpha:1] forState:UIControlStateNormal];
        add.titleLabel.font=[UIFont systemFontOfSize:29];[add addTarget:self action:@selector(addTapped:) forControlEvents:UIControlEventTouchUpInside];cell.accessoryView=add;}
    SenceTrack *track=self.results[indexPath.row];cell.textLabel.text=track.title;cell.detailTextLabel.text=track.artist;
    cell.textLabel.textColor=[UIColor whiteColor];cell.detailTextLabel.textColor=[UIColor colorWithWhite:.60 alpha:1];
    cell.backgroundColor=[UIColor colorWithRed:.055 green:.067 blue:.11 alpha:1];cell.textLabel.backgroundColor=[UIColor clearColor];cell.detailTextLabel.backgroundColor=[UIColor clearColor];
    cell.accessoryView.tag=indexPath.row;return cell;
}
- (void)addTapped:(UIButton *)button {if(button.tag>=0 && button.tag<(NSInteger)self.results.count && self.addTrack)self.addTrack(self.results[button.tag]);
    [button setTitle:@"✓" forState:UIControlStateNormal];[self performSelector:@selector(resetAddButton:) withObject:button afterDelay:1.0];}
- (void)resetAddButton:(UIButton *)button {[button setTitle:@"+" forState:UIControlStateNormal];}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];if(self.playTrack)self.playTrack(self.results[indexPath.row]);[self close];
}
@end
