#import "PlayerViewController.h"
#import "MusicTrack.h"
#import "FolderBrowserViewController.h"
#import "PlaylistViewController.h"
#import "HoshinoControls.h"
#import "SongBrowserViewController.h"
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>
#import <QuartzCore/QuartzCore.h>

static UIColor *HC(CGFloat r,CGFloat g,CGFloat b){return [UIColor colorWithRed:r green:g blue:b alpha:1];}

@interface PlayerViewController () <AVAudioPlayerDelegate,UITableViewDataSource,UITableViewDelegate,UISearchBarDelegate>
@property(nonatomic,strong) NSArray *tracks,*allTracks;
@property(nonatomic,strong) AVAudioPlayer *player;
@property(nonatomic,assign) NSInteger currentIndex;
@property(nonatomic,strong) HoshinoCover *cover,*leftCover,*rightCover;
@property(nonatomic,strong) HoshinoIconButton *playButton;
@property(nonatomic,strong) HoshinoSlider *progress,*volume;
@property(nonatomic,strong) UILabel *songTitle,*artist,*elapsed,*duration,*listTitle;
@property(nonatomic,strong) UIView *menu,*listPanel;
@property(nonatomic,strong) UITableView *table;
@property(nonatomic,strong) NSArray *queueResults;
@property(nonatomic,strong) UISearchBar *queueSearch;
@property(nonatomic,assign) BOOL coverAnimating;
@property(nonatomic,strong) NSTimer *timer;
@end

@implementation PlayerViewController
- (UILabel *)label:(NSString *)text frame:(CGRect)frame size:(CGFloat)size color:(UIColor *)color bold:(BOOL)bold alignment:(NSTextAlignment)alignment {
    UILabel *v=[[UILabel alloc] initWithFrame:frame];v.text=text;v.textColor=color;v.backgroundColor=[UIColor clearColor];v.textAlignment=alignment;
    v.font=bold?[UIFont boldSystemFontOfSize:size]:[UIFont systemFontOfSize:size];v.lineBreakMode=NSLineBreakByTruncatingTail;return v;
}
- (UIButton *)button:(NSString *)title frame:(CGRect)frame action:(SEL)action {
    UIButton *b=[UIButton buttonWithType:UIButtonTypeCustom];b.frame=frame;[b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:HC(.82,.84,1) forState:UIControlStateNormal];b.titleLabel.font=[UIFont boldSystemFontOfSize:13];
    [b addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];return b;
}
- (NSString *)musicFolder {return [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask,YES) objectAtIndex:0] stringByAppendingPathComponent:@"Music"];}
- (void)viewDidLoad {
    [super viewDidLoad];self.view.backgroundColor=HC(.055,.067,.11);
    [[NSFileManager defaultManager] createDirectoryAtPath:[self musicFolder] withIntermediateDirectories:YES attributes:nil error:nil];
    [self buildUI];[self scan];
    AVAudioSession *session=[AVAudioSession sharedInstance];[session setCategory:AVAudioSessionCategoryPlayback error:nil];[session setActive:YES error:nil];
    [[UIApplication sharedApplication] beginReceivingRemoteControlEvents];
}
- (BOOL)canBecomeFirstResponder { return YES; }
- (void)viewDidAppear:(BOOL)animated { [super viewDidAppear:animated]; [self becomeFirstResponder]; }
- (void)remoteControlReceivedWithEvent:(UIEvent *)event {
    if(event.type!=UIEventTypeRemoteControl)return;
    switch(event.subtype) {
        case UIEventSubtypeRemoteControlTogglePlayPause: [self togglePlay:nil]; break;
        case UIEventSubtypeRemoteControlPlay: if(!self.player.playing)[self togglePlay:nil]; break;
        case UIEventSubtypeRemoteControlPause: if(self.player.playing)[self togglePlay:nil]; break;
        case UIEventSubtypeRemoteControlNextTrack: if(self.tracks.count)[self load:(self.currentIndex+1)%self.tracks.count play:YES]; break;
        case UIEventSubtypeRemoteControlPreviousTrack: if(self.tracks.count)[self load:(self.currentIndex+self.tracks.count-1)%self.tracks.count play:YES]; break;
        default: break;
    }
}
- (void)updateNowPlaying {
    if(!self.player || self.currentIndex<0 || self.currentIndex>=(NSInteger)self.tracks.count) {
        [MPNowPlayingInfoCenter defaultCenter].nowPlayingInfo=nil;return;
    }
    SenceTrack *track=self.tracks[self.currentIndex];NSMutableDictionary *info=[NSMutableDictionary dictionary];
    info[MPMediaItemPropertyTitle]=track.title?:@"Bilinmeyen şarkı";
    info[MPMediaItemPropertyArtist]=track.artist?:@"Bilinmeyen sanatçı";
    info[MPMediaItemPropertyAlbumTitle]=track.album?:@"";
    info[MPMediaItemPropertyPlaybackDuration]=@(self.player.duration);
    info[MPNowPlayingInfoPropertyElapsedPlaybackTime]=@(self.player.currentTime);
    info[MPNowPlayingInfoPropertyPlaybackRate]=@(self.player.playing?1.0:0.0);
    info[MPNowPlayingInfoPropertyPlaybackQueueIndex]=@(self.currentIndex);
    info[MPNowPlayingInfoPropertyPlaybackQueueCount]=@(self.tracks.count);
    UIImage *image=track.artwork;if(image)info[MPMediaItemPropertyArtwork]=[[MPMediaItemArtwork alloc] initWithImage:image];
    [MPNowPlayingInfoCenter defaultCenter].nowPlayingInfo=info;
}
- (void)buildUI {
    CGFloat w=self.view.bounds.size.width,h=self.view.bounds.size.height;UIColor *white=HC(.96,.96,.98),*muted=HC(.55,.59,.70);
    [self.view addSubview:[self label:@"hoshino" frame:CGRectMake(20,6,165,39) size:26 color:white bold:YES alignment:NSTextAlignmentLeft]];
    [self.view addSubview:[self label:@"." frame:CGRectMake(115,6,15,39) size:26 color:HC(.96,.65,.57) bold:YES alignment:NSTextAlignmentLeft]];
    HoshinoIconButton *menuButton=[[HoshinoIconButton alloc] initWithFrame:CGRectMake(w-61,5,45,40)];menuButton.symbol=@"menu";
    [menuButton addTarget:self action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];[self.view addSubview:menuButton];
    [self.view addSubview:[self label:@"ŞİMDİ ÇALIYOR" frame:CGRectMake(0,48,w,16) size:10 color:muted bold:YES alignment:NSTextAlignmentCenter]];
    self.leftCover=[[HoshinoCover alloc] initWithFrame:CGRectMake(-50,92,124,124)];self.leftCover.variation=1;self.leftCover.alpha=.55;
    self.rightCover=[[HoshinoCover alloc] initWithFrame:CGRectMake(w-74,92,124,124)];self.rightCover.variation=2;self.rightCover.alpha=.55;
    for(HoshinoCover *v in @[self.leftCover,self.rightCover]) [self.view addSubview:v];
    self.cover=[[HoshinoCover alloc] initWithFrame:CGRectMake((w-168)/2,70,168,168)];[self.view addSubview:self.cover];
    UIView *coverHitbox=[[UIView alloc] initWithFrame:CGRectMake(0,66,w,178)];coverHitbox.backgroundColor=[UIColor clearColor];[self.view addSubview:coverHitbox];
    UISwipeGestureRecognizer *swipeLeft=[[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(next:)];swipeLeft.direction=UISwipeGestureRecognizerDirectionLeft;[coverHitbox addGestureRecognizer:swipeLeft];
    UISwipeGestureRecognizer *swipeRight=[[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(previous:)];swipeRight.direction=UISwipeGestureRecognizerDirectionRight;[coverHitbox addGestureRecognizer:swipeRight];
    [coverHitbox addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapCoverRow:)]];
    self.songTitle=[self label:@"Müziğin burada başlar" frame:CGRectMake(18,246,w-36,29) size:20 color:white bold:YES alignment:NSTextAlignmentCenter];[self.view addSubview:self.songTitle];
    self.artist=[self label:@"Telefondaki MP3'leri içe aktar" frame:CGRectMake(18,275,w-36,19) size:13 color:muted bold:NO alignment:NSTextAlignmentCenter];[self.view addSubview:self.artist];
    HoshinoIconButton *prev=[[HoshinoIconButton alloc] initWithFrame:CGRectMake(w/2-104,302,50,50)];prev.symbol=@"previous";[prev addTarget:self action:@selector(previous:) forControlEvents:UIControlEventTouchUpInside];[self.view addSubview:prev];
    self.playButton=[[HoshinoIconButton alloc] initWithFrame:CGRectMake(w/2-30,297,60,60)];self.playButton.symbol=@"play";self.playButton.filled=YES;
    [self.playButton addTarget:self action:@selector(togglePlay:) forControlEvents:UIControlEventTouchUpInside];[self.view addSubview:self.playButton];
    HoshinoIconButton *next=[[HoshinoIconButton alloc] initWithFrame:CGRectMake(w/2+54,302,50,50)];next.symbol=@"next";[next addTarget:self action:@selector(next:) forControlEvents:UIControlEventTouchUpInside];[self.view addSubview:next];
    self.progress=[[HoshinoSlider alloc] initWithFrame:CGRectMake(26,363,w-52,25)];[self.progress addTarget:self action:@selector(seek:) forControlEvents:UIControlEventValueChanged];[self.view addSubview:self.progress];
    self.elapsed=[self label:@"0:00" frame:CGRectMake(28,389,50,14) size:10 color:muted bold:NO alignment:NSTextAlignmentLeft];[self.view addSubview:self.elapsed];
    self.duration=[self label:@"0:00" frame:CGRectMake(w-78,389,50,14) size:10 color:muted bold:NO alignment:NSTextAlignmentRight];[self.view addSubview:self.duration];
    [self.view addSubview:[self label:@"VOL" frame:CGRectMake(27,409,35,25) size:9 color:muted bold:YES alignment:NSTextAlignmentLeft]];
    self.volume=[[HoshinoSlider alloc] initWithFrame:CGRectMake(65,409,w-94,25)];self.volume.value=.8;[self.volume addTarget:self action:@selector(volumeChanged:) forControlEvents:UIControlEventValueChanged];[self.view addSubview:self.volume];
    UIView *footer=[[UIView alloc] initWithFrame:CGRectMake(0,h-43,w,43)];footer.backgroundColor=HC(.09,.10,.16);[self.view addSubview:footer];
    [footer addSubview:[self label:@"SIRADAKİ ŞARKILAR" frame:CGRectMake(20,0,w-65,43) size:11 color:white bold:YES alignment:NSTextAlignmentLeft]];
    [footer addSubview:[self label:@"⌃" frame:CGRectMake(w-51,0,28,43) size:22 color:HC(.82,.84,1) bold:NO alignment:NSTextAlignmentRight]];
    UIButton *queueTap=[self button:@"" frame:footer.bounds action:@selector(toggleList)];[footer addSubview:queueTap];
    self.listPanel=[[UIView alloc] initWithFrame:CGRectMake(0,48,w,h-48)];self.listPanel.backgroundColor=HC(.055,.067,.11);self.listPanel.hidden=YES;[self.view addSubview:self.listPanel];
    self.listTitle=[self label:@"Sıradaki şarkılar" frame:CGRectMake(20,0,w-118,48) size:19 color:white bold:YES alignment:NSTextAlignmentLeft];[self.listPanel addSubview:self.listTitle];
    [self.listPanel addSubview:[self button:@"+" frame:CGRectMake(w-93,5,36,38) action:@selector(openQueuePicker)]];
    [self.listPanel addSubview:[self button:@"Bitti" frame:CGRectMake(w-62,5,55,38) action:@selector(toggleList)]];
    self.queueSearch=[[UISearchBar alloc] initWithFrame:CGRectMake(0,48,w,44)];self.queueSearch.delegate=self;self.queueSearch.placeholder=@"Sırada şarkı ara";self.queueSearch.barStyle=UIBarStyleBlack;[self.listPanel addSubview:self.queueSearch];
    self.table=[[UITableView alloc] initWithFrame:CGRectMake(0,92,w,h-140) style:UITableViewStylePlain];self.table.backgroundColor=[UIColor clearColor];self.table.separatorColor=HC(.18,.20,.29);
    self.table.dataSource=self;self.table.delegate=self;[self.listPanel addSubview:self.table];
    self.menu=[[UIView alloc] initWithFrame:CGRectMake(20,47,w-40,167)];self.menu.backgroundColor=HC(.12,.14,.22);self.menu.layer.cornerRadius=13;
    self.menu.layer.borderColor=[UIColor colorWithWhite:1 alpha:.13].CGColor;self.menu.layer.borderWidth=1;self.menu.hidden=YES;[self.view addSubview:self.menu];
    NSArray *titles=@[@"Dosyalara göz at · MP3 içe aktar",@"Çalma listelerim",@"Tüm şarkılar"];
    SEL actions[]={@selector(openFiles),@selector(openPlaylists),@selector(openAllSongs)};
    for(int i=0;i<3;i++){UIButton *b=[self button:titles[i] frame:CGRectMake(8,7+i*51,w-56,48) action:actions[i]];b.contentHorizontalAlignment=UIControlContentHorizontalAlignmentLeft;b.contentEdgeInsets=UIEdgeInsetsMake(0,13,0,0);[self.menu addSubview:b];}
}
- (void)scan {
    NSMutableArray *songs=[NSMutableArray array];NSArray *names=[[NSFileManager defaultManager] contentsOfDirectoryAtPath:[self musicFolder] error:nil];
    for(NSString *name in names)if([[[name pathExtension] lowercaseString] isEqualToString:@"mp3"]) [songs addObject:[SenceTrack trackWithFilePath:[[self musicFolder] stringByAppendingPathComponent:name]]];
    self.allTracks=[songs sortedArrayUsingComparator:^NSComparisonResult(SenceTrack *a,SenceTrack *b){return [a.title localizedCaseInsensitiveCompare:b.title];}];
    self.tracks=self.allTracks;self.listTitle.text=@"Sıradaki şarkılar";[self filterQueue];
    if(self.tracks.count)[self load:0 play:NO];else{self.songTitle.text=@"Müziğin burada başlar";self.artist.text=@"Telefondaki MP3'leri içe aktar";self.leftCover.hidden=YES;self.rightCover.hidden=YES;[MPNowPlayingInfoCenter defaultCenter].nowPlayingInfo=nil;}
}
- (void)load:(NSInteger)index play:(BOOL)play {
    if(index<0||index>=(NSInteger)self.tracks.count)return;[self.timer invalidate];[self.player stop];self.currentIndex=index;
    SenceTrack *track=self.tracks[index];self.songTitle.text=track.title;self.artist.text=track.artist;self.cover.image=track.artwork;
    if(self.tracks.count>1){self.leftCover.image=[self.tracks[(index+self.tracks.count-1)%self.tracks.count] artwork];self.rightCover.image=[self.tracks[(index+1)%self.tracks.count] artwork];self.leftCover.hidden=NO;self.rightCover.hidden=NO;}
    else{self.leftCover.hidden=YES;self.rightCover.hidden=YES;}
    NSError *error=nil;self.player=[[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:track.filePath] error:&error];
    if(!self.player){[[[UIAlertView alloc] initWithTitle:@"Şarkı açılamadı" message:error.localizedDescription delegate:nil cancelButtonTitle:@"Tamam" otherButtonTitles:nil] show];return;}
    self.player.delegate=self;self.player.volume=self.volume.value;[self.player prepareToPlay];self.progress.value=0;self.elapsed.text=@"0:00";self.duration.text=[self clock:self.player.duration];
    self.playButton.symbol=@"play";if(play && [self.player play]){[self startTimer];self.playButton.symbol=@"pause";}[self updateNowPlaying];[self.table reloadData];
}
- (void)togglePlay:(id)sender{if(!self.player){[self openFiles];return;}if(self.player.playing){[self.player pause];self.playButton.symbol=@"play";}else if([self.player play]){[self startTimer];self.playButton.symbol=@"pause";}[self updateNowPlaying];}
- (void)previous:(id)sender{[self animateCoverDirection:-1];}
- (void)next:(id)sender{[self animateCoverDirection:1];}
- (void)tapCoverRow:(UITapGestureRecognizer *)gesture {
    CGFloat x=[gesture locationInView:gesture.view].x,w=gesture.view.bounds.size.width;
    if(x<w*.25)[self previous:nil];else if(x>w*.75)[self next:nil];
}
- (void)animateCoverDirection:(NSInteger)direction {
    if(!self.tracks.count || self.coverAnimating)return;
    if(self.tracks.count==1){[self load:0 play:YES];return;}
    self.coverAnimating=YES;CGFloat w=self.view.bounds.size.width;
    NSInteger target=(self.currentIndex+direction+self.tracks.count)%self.tracks.count;
    NSInteger after=(target+direction+self.tracks.count)%self.tracks.count;
    HoshinoCover *incoming=[[HoshinoCover alloc] initWithFrame:CGRectMake(direction>0?w+50:-174,92,124,124)];
    incoming.image=[self.tracks[after] artwork];incoming.variation=direction>0?2:1;incoming.alpha=0;[self.view insertSubview:incoming belowSubview:self.cover];
    HoshinoCover *moving=direction>0?self.rightCover:self.leftCover;
    HoshinoCover *departing=direction>0?self.leftCover:self.rightCover;
    CGRect center=self.cover.frame;
    [UIView animateWithDuration:.32 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        self.cover.frame=CGRectMake(direction>0?-90:w-78,92,124,124);self.cover.alpha=.45;
        moving.frame=center;moving.alpha=1;
        departing.frame=CGRectMake(direction>0?-174:w+50,92,124,124);departing.alpha=0;
        incoming.frame=CGRectMake(direction>0?w-74:-50,92,124,124);incoming.alpha=.55;
    } completion:^(BOOL finished){
        [incoming removeFromSuperview];self.cover.frame=center;self.cover.alpha=1;
        self.leftCover.frame=CGRectMake(-50,92,124,124);self.rightCover.frame=CGRectMake(w-74,92,124,124);
        self.leftCover.alpha=.55;self.rightCover.alpha=.55;[self load:target play:YES];self.coverAnimating=NO;
    }];
}
- (void)seek:(HoshinoSlider *)slider{if(self.player.duration>0){self.player.currentTime=slider.value*self.player.duration;self.elapsed.text=[self clock:self.player.currentTime];[self updateNowPlaying];}}
- (void)volumeChanged:(HoshinoSlider *)slider{self.player.volume=slider.value;}
- (NSString *)clock:(NSTimeInterval)t{return [NSString stringWithFormat:@"%d:%02d",(int)t/60,(int)t%60];}
- (void)startTimer{[self.timer invalidate];self.timer=[NSTimer scheduledTimerWithTimeInterval:.25 target:self selector:@selector(tick) userInfo:nil repeats:YES];}
- (void)tick{if(self.player.duration>0){self.progress.value=self.player.currentTime/self.player.duration;self.elapsed.text=[self clock:self.player.currentTime];}}
- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag{if(self.currentIndex+1<(NSInteger)self.tracks.count)[self load:self.currentIndex+1 play:YES];else {self.playButton.symbol=@"play";[self updateNowPlaying];}}
- (void)toggleMenu{self.menu.hidden=!self.menu.hidden;[self.view bringSubviewToFront:self.menu];}
- (void)toggleList{self.listPanel.hidden=!self.listPanel.hidden;self.menu.hidden=YES;[self.queueSearch resignFirstResponder];}
- (void)filterQueue {
    NSString *query=self.queueSearch.text;
    if(!query.length)self.queueResults=self.tracks;
    else {NSMutableArray *filtered=[NSMutableArray array];for(SenceTrack *track in self.tracks)
        if([track.title rangeOfString:query options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location!=NSNotFound ||
           [track.artist rangeOfString:query options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location!=NSNotFound ||
           [[track.filePath lastPathComponent] rangeOfString:query options:NSCaseInsensitiveSearch|NSDiacriticInsensitiveSearch].location!=NSNotFound)[filtered addObject:track];
        self.queueResults=filtered;}
    [self.table reloadData];
}
- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)text {[self filterQueue];}
- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar {[searchBar resignFirstResponder];}
- (void)styleNav:(UINavigationController *)nav{nav.navigationBar.barStyle=UIBarStyleBlack;nav.navigationBar.tintColor=HC(.79,.81,1);}
- (void)closeModal{[self dismissViewControllerAnimated:YES completion:nil];}
- (void)openFiles{
    self.menu.hidden=YES;FolderBrowserViewController *browser=[[FolderBrowserViewController alloc] initWithFolder:@"/" destination:[self musicFolder]];
    __block PlayerViewController *owner=self;browser.completion=^(NSUInteger imported,NSUInteger failed){[owner scan];NSString *msg=[NSString stringWithFormat:@"%lu MP3 aktarıldı, %lu dosya aktarılamadı.",(unsigned long)imported,(unsigned long)failed];[[[UIAlertView alloc] initWithTitle:@"Aktarım tamamlandı" message:msg delegate:nil cancelButtonTitle:@"Tamam" otherButtonTitles:nil] show];};
    UINavigationController *nav=[[UINavigationController alloc] initWithRootViewController:browser];[self styleNav:nav];browser.navigationItem.leftBarButtonItem=[[UIBarButtonItem alloc] initWithTitle:@"Kapat" style:UIBarButtonItemStylePlain target:self action:@selector(closeModal)];[self presentViewController:nav animated:YES completion:nil];
}
- (void)openPlaylists{
    self.menu.hidden=YES;PlaylistViewController *lists=[[PlaylistViewController alloc] initWithTracks:self.allTracks];__block PlayerViewController *owner=self;
    lists.playPlaylist=^(NSString *name,NSArray *paths){[owner playNamed:name paths:paths];};UINavigationController *nav=[[UINavigationController alloc] initWithRootViewController:lists];[self styleNav:nav];[self presentViewController:nav animated:YES completion:nil];
}
- (void)openAllSongs {[self presentSongBrowser];}
- (void)openQueuePicker {[self presentSongBrowser];}
- (void)presentSongBrowser {
    self.menu.hidden=YES;SongBrowserViewController *browser=[[SongBrowserViewController alloc] initWithTracks:self.allTracks];
    __block PlayerViewController *owner=self;
    browser.playTrack=^(SenceTrack *track){owner.tracks=owner.allTracks;owner.listTitle.text=@"Sıradaki şarkılar";[owner filterQueue];NSUInteger index=[owner.tracks indexOfObject:track];if(index!=NSNotFound)[owner load:index play:YES];owner.listPanel.hidden=YES;};
    browser.addTrack=^(SenceTrack *track){NSMutableArray *queue=[owner.tracks mutableCopy];[queue addObject:track];owner.tracks=queue;[owner filterQueue];[owner updateNowPlaying];};
    UINavigationController *nav=[[UINavigationController alloc] initWithRootViewController:browser];[self styleNav:nav];[self presentViewController:nav animated:YES completion:nil];
}
- (void)playNamed:(NSString *)name paths:(NSArray *)paths{
    NSMutableArray *ordered=[NSMutableArray array];for(NSString *path in paths)for(SenceTrack *track in self.allTracks)if([track.filePath isEqualToString:path]){[ordered addObject:track];break;}
    if(!ordered.count)return;self.tracks=ordered;self.listTitle.text=name;[self filterQueue];[self load:0 play:YES];
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{return self.queueResults.count;}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString *ID=@"Song";UITableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:ID];if(!cell)cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:ID];
    SenceTrack *track=self.queueResults[indexPath.row];cell.textLabel.text=track.title;cell.detailTextLabel.text=track.artist;cell.textLabel.textColor=[UIColor whiteColor];cell.detailTextLabel.textColor=HC(.55,.59,.70);
    cell.backgroundColor=HC(.055,.067,.11);cell.textLabel.backgroundColor=[UIColor clearColor];cell.detailTextLabel.backgroundColor=[UIColor clearColor];cell.accessoryType=[self.tracks indexOfObjectIdenticalTo:track]==self.currentIndex?UITableViewCellAccessoryCheckmark:UITableViewCellAccessoryNone;return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{SenceTrack *track=self.queueResults[indexPath.row];NSUInteger actual=[self.tracks indexOfObjectIdenticalTo:track];if(actual!=NSNotFound)[self load:actual play:YES];[self toggleList];}
@end
