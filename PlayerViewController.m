#import "PlayerViewController.h"
#import "MusicTrack.h"
#import "FolderBrowserViewController.h"
#import "PlaylistViewController.h"
#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>

@interface PlayerViewController () <AVAudioPlayerDelegate, UIActionSheetDelegate>
@property (nonatomic, strong) NSArray *tracks;
@property (nonatomic, strong) NSArray *allTracks;
@property (nonatomic, copy) NSString *activePlaylistName;
@property (nonatomic, strong) AVAudioPlayer *player;
@property (nonatomic, assign) NSInteger currentIndex;
@property (nonatomic, strong) UIImageView *artworkView;
@property (nonatomic, strong) UIImageView *leftArtworkView;
@property (nonatomic, strong) UIImageView *rightArtworkView;
@property (nonatomic, strong) UILabel *listHeading;
@property (nonatomic, strong) UIButton *editButton;
@property (nonatomic, strong) UIButton *listButton;
@property (nonatomic, assign) BOOL listExpanded;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *artistLabel;
@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UISlider *progressSlider;
@property (nonatomic, strong) UISlider *volumeSlider;
@property (nonatomic, strong) UIButton *playButton;
@property (nonatomic, strong) UIButton *previousButton;
@property (nonatomic, strong) UIButton *nextButton;
@property (nonatomic, strong) UIButton *menuButton;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSTimer *progressTimer;
@end

@implementation PlayerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.currentIndex = 0;
    self.view.backgroundColor = [UIColor colorWithRed:0.063 green:0.078 blue:0.114 alpha:1.0];
    self.title = @"MÜZİK";
    self.navigationController.navigationBarHidden = YES;
    [self prepareMusicFolder];
    [self buildInterface];
    [self scanMusicFolder];
    [self configureAudioSession];
}

- (void)prepareMusicFolder {
    NSArray *documentPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documents = [documentPaths objectAtIndex:0];
    NSString *folder = [documents stringByAppendingPathComponent:@"Music"];
    [[NSFileManager defaultManager] createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:nil];
}

- (NSString *)musicFolder {
    NSArray *documentPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documents = [documentPaths objectAtIndex:0];
    return [documents stringByAppendingPathComponent:@"Music"];
}

- (void)scanMusicFolder {
    NSArray *files = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:[self musicFolder] error:nil];
    NSMutableArray *found = [NSMutableArray array];
    for (NSString *name in files) {
        if ([[[name pathExtension] lowercaseString] isEqualToString:@"mp3"]) {
            [found addObject:[SenceTrack trackWithFilePath:[[self musicFolder] stringByAppendingPathComponent:name]]];
        }
    }
    self.allTracks = [found sortedArrayUsingComparator:^NSComparisonResult(SenceTrack *a, SenceTrack *b) {
        return [a.title localizedCaseInsensitiveCompare:b.title];
    }];
    self.tracks = self.allTracks;
    self.activePlaylistName = nil;
    self.listHeading.text = @"Dinleme listesi";
    [self.tableView reloadData];
    if (self.tracks.count) [self loadTrackAtIndex:0 autoplay:NO];
    else { self.titleLabel.text = @"MP3 bulunamadı"; self.artistLabel.text = @"Menüden bir klasör seç"; }
}

- (void)configureAudioSession {
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayback error:nil];
    [session setMode:AVAudioSessionModeDefault error:nil];
    [session setActive:YES error:nil];
    [[UIApplication sharedApplication] beginReceivingRemoteControlEvents];
}

- (void)buildInterface {
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;
    UIColor *accent = [UIColor colorWithRed:0.655 green:0.902 blue:0.824 alpha:1];
    UILabel *brand = [[UILabel alloc] initWithFrame:CGRectMake(18, 5, 120, 34)];
    brand.text = @"sence."; brand.textColor = [UIColor whiteColor]; brand.font = [UIFont boldSystemFontOfSize:21]; brand.backgroundColor = [UIColor clearColor];
    [self.view addSubview:brand];
    UILabel *eyebrow = [[UILabel alloc] initWithFrame:CGRectMake(0, 39, width, 16)];
    eyebrow.text = @"ŞU AN ÇALIYOR"; eyebrow.textAlignment = NSTextAlignmentCenter; eyebrow.font = [UIFont systemFontOfSize:9];
    eyebrow.textColor = [UIColor colorWithWhite:.62 alpha:1]; eyebrow.backgroundColor = [UIColor clearColor]; [self.view addSubview:eyebrow];

    CGFloat sideSize = 110, mainSize = 170, coverY = 60;
    self.leftArtworkView = [[UIImageView alloc] initWithFrame:CGRectMake(-48, coverY + 30, sideSize, sideSize)];
    self.rightArtworkView = [[UIImageView alloc] initWithFrame:CGRectMake(width - 62, coverY + 30, sideSize, sideSize)];
    for (UIImageView *side in @[self.leftArtworkView, self.rightArtworkView]) {
        side.backgroundColor = [UIColor colorWithRed:.18 green:.23 blue:.3 alpha:1]; side.contentMode = UIViewContentModeScaleAspectFill;
        side.clipsToBounds = YES; side.layer.cornerRadius = 6; side.alpha = .65; side.userInteractionEnabled = YES; [self.view addSubview:side];
    }
    [self.leftArtworkView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(nextTrack:)]];
    [self.rightArtworkView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(previousTrack:)]];
    self.artworkView = [[UIImageView alloc] initWithFrame:CGRectMake((width - mainSize) / 2, coverY, mainSize, mainSize)];
    self.artworkView.backgroundColor = [UIColor colorWithRed:.23 green:.19 blue:.29 alpha:1];
    self.artworkView.contentMode = UIViewContentModeScaleAspectFill;
    self.artworkView.clipsToBounds = YES;
    self.artworkView.layer.cornerRadius = 7;
    self.artworkView.layer.borderWidth = 1; self.artworkView.layer.borderColor = [UIColor colorWithWhite:1 alpha:.13].CGColor;
    [self.view addSubview:self.artworkView];

    self.menuButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.menuButton.frame = CGRectMake(width - 52, 5, 42, 34);
    self.menuButton.tintColor = [UIColor colorWithWhite:0.72 alpha:1];
    [self.menuButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.menuButton.titleLabel.font = [UIFont systemFontOfSize:24];
    [self.menuButton setTitle:@"☰" forState:UIControlStateNormal];
    [self.menuButton addTarget:self action:@selector(openMenu:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.menuButton];

    self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(18, 238, width - 36, 25)];
    self.titleLabel.textColor = [UIColor whiteColor]; self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.font = [UIFont boldSystemFontOfSize:20]; [self.view addSubview:self.titleLabel];
    self.artistLabel = [[UILabel alloc] initWithFrame:CGRectMake(18, 262, width - 36, 18)];
    self.artistLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1]; self.artistLabel.textAlignment = NSTextAlignmentCenter;
    self.artistLabel.font = [UIFont systemFontOfSize:14]; [self.view addSubview:self.artistLabel];

    self.playButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.playButton.frame = CGRectMake((width - 54) / 2, 290, 54, 54); self.playButton.backgroundColor = accent;
    self.playButton.layer.cornerRadius = 27; self.playButton.tintColor = [UIColor colorWithRed:.07 green:.13 blue:.16 alpha:1];
    [self.playButton setTitleColor:[UIColor colorWithRed:.07 green:.13 blue:.16 alpha:1] forState:UIControlStateNormal];
    self.playButton.titleLabel.font = [UIFont boldSystemFontOfSize:23]; [self.playButton setTitle:@"▶" forState:UIControlStateNormal];
    [self.playButton addTarget:self action:@selector(togglePlay:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:self.playButton];

    self.previousButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.previousButton.frame = CGRectMake((width - 172) / 2, 296, 48, 42); self.previousButton.tintColor = [UIColor whiteColor];
    [self.previousButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.previousButton.titleLabel.font = [UIFont systemFontOfSize:22]; [self.previousButton setTitle:@"◀◀" forState:UIControlStateNormal];
    [self.previousButton addTarget:self action:@selector(previousTrack:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:self.previousButton];

    self.nextButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.nextButton.frame = CGRectMake((width + 76) / 2, 296, 48, 42); self.nextButton.tintColor = [UIColor whiteColor];
    [self.nextButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.nextButton.titleLabel.font = [UIFont systemFontOfSize:22]; [self.nextButton setTitle:@"▶▶" forState:UIControlStateNormal];
    [self.nextButton addTarget:self action:@selector(nextTrack:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:self.nextButton];

    self.progressSlider = [[UISlider alloc] initWithFrame:CGRectMake(18, 352, width - 36, 22)];
    self.progressSlider.minimumTrackTintColor = accent;
    [self.progressSlider addTarget:self action:@selector(progressChanged:) forControlEvents:UIControlEventValueChanged]; [self.view addSubview:self.progressSlider];
    self.timeLabel = [[UILabel alloc] initWithFrame:CGRectMake(18, 371, width - 36, 15)];
    self.timeLabel.textColor = [UIColor colorWithWhite:0.63 alpha:1]; self.timeLabel.font = [UIFont systemFontOfSize:10]; [self.view addSubview:self.timeLabel];

    self.volumeSlider = [[UISlider alloc] initWithFrame:CGRectMake(18, 390, width - 36, 22)];
    self.volumeSlider.minimumTrackTintColor = accent;
    self.volumeSlider.minimumValue = 0; self.volumeSlider.maximumValue = 1; self.volumeSlider.value = 0.8;
    [self.volumeSlider addTarget:self action:@selector(volumeChanged:) forControlEvents:UIControlEventValueChanged]; [self.view addSubview:self.volumeSlider];

    self.listHeading = [[UILabel alloc] initWithFrame:CGRectMake(18, 418, width - 100, 22)];
    self.listHeading.text = @"Dinleme listesi"; self.listHeading.font = [UIFont boldSystemFontOfSize:15];
    self.listHeading.textColor = [UIColor whiteColor]; self.listHeading.backgroundColor = [UIColor clearColor]; [self.view addSubview:self.listHeading];
    self.listButton = [UIButton buttonWithType:UIButtonTypeCustom]; self.listButton.frame = CGRectMake(0, 414, width - 86, 32);
    [self.listButton addTarget:self action:@selector(toggleList:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:self.listButton];
    self.editButton = [UIButton buttonWithType:UIButtonTypeCustom]; self.editButton.frame = CGRectMake(width - 84, 416, 68, 28);
    self.editButton.tintColor = accent; [self.editButton setTitle:@"Düzenle" forState:UIControlStateNormal];
    [self.editButton setTitleColor:accent forState:UIControlStateNormal];
    [self.editButton addTarget:self action:@selector(toggleListEditing:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:self.editButton];
    CGFloat listY = 445;
    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, listY, width, MAX(0, height - listY)) style:UITableViewStylePlain];
    self.tableView.backgroundColor = [UIColor clearColor]; self.tableView.separatorColor = [UIColor colorWithWhite:1 alpha:.08];
    self.tableView.dataSource = (id)self; self.tableView.delegate = (id)self; [self.view addSubview:self.tableView];
}

- (void)toggleListEditing:(id)sender {
    if (!self.listExpanded) [self toggleList:nil];
    [self.tableView setEditing:!self.tableView.editing animated:YES];
    [self.editButton setTitle:self.tableView.editing ? @"Bitti" : @"Düzenle" forState:UIControlStateNormal];
}

- (void)toggleList:(id)sender {
    self.listExpanded = !self.listExpanded;
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;
    CGFloat y = self.listExpanded ? 42 : 445;
    self.tableView.frame = CGRectMake(0, y, width, MAX(0, height - y));
    self.listHeading.frame = CGRectMake(18, self.listExpanded ? 12 : 418, width - 100, 22);
    NSString *heading = self.activePlaylistName ?: @"Dinleme listesi";
    self.listHeading.text = self.listExpanded ? [heading stringByAppendingString:@"  ‹"] : heading;
    self.editButton.frame = CGRectMake(width - 84, self.listExpanded ? 10 : 416, 68, 28);
    self.listButton.frame = CGRectMake(0, self.listExpanded ? 8 : 414, width - 86, 32);
    [self.view bringSubviewToFront:self.listHeading];
    [self.view bringSubviewToFront:self.editButton];
    [self.view bringSubviewToFront:self.listButton];
    [self.view bringSubviewToFront:self.tableView];
}

- (void)loadTrackAtIndex:(NSInteger)index autoplay:(BOOL)autoplay {
    if (index < 0 || index >= (NSInteger)self.tracks.count) return;
    [self.progressTimer invalidate];
    [self.player stop];
    self.currentIndex = index; SenceTrack *track = self.tracks[index];
    self.titleLabel.text = track.title; self.artistLabel.text = track.artist;
    UIImage *cover = track.artwork;
    if (!cover) {
        NSString *coverPath = [[self musicFolder] stringByAppendingPathComponent:@"cover.jpg"];
        cover = [UIImage imageWithContentsOfFile:coverPath];
    }
    self.artworkView.image = cover ?: [UIImage imageNamed:@"DefaultCover"];
    if (self.tracks.count > 1) {
        SenceTrack *next = self.tracks[(index + 1) % self.tracks.count];
        SenceTrack *previous = self.tracks[(index + self.tracks.count - 1) % self.tracks.count];
        self.leftArtworkView.image = next.artwork;
        self.rightArtworkView.image = previous.artwork;
        self.leftArtworkView.hidden = NO; self.rightArtworkView.hidden = NO;
    } else { self.leftArtworkView.image = nil; self.rightArtworkView.image = nil; self.leftArtworkView.hidden = YES; self.rightArtworkView.hidden = YES; }
    self.player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:track.filePath] error:nil];
    self.player.delegate = self; self.player.volume = self.volumeSlider.value; [self.player prepareToPlay];
    self.progressSlider.value = 0; self.timeLabel.text = @"0:00 / 0:00";
    [self.playButton setTitle:@"▶" forState:UIControlStateNormal];
    if (autoplay) { [self.player play]; [self startTimer]; [self.playButton setTitle:@"❚❚" forState:UIControlStateNormal]; }
    [self.tableView reloadData];
}

- (void)togglePlay:(id)sender {
    if (!self.player) return;
    if (self.player.playing) { [self.player pause]; [self.playButton setTitle:@"▶" forState:UIControlStateNormal]; }
    else { [self.player play]; [self startTimer]; [self.playButton setTitle:@"❚❚" forState:UIControlStateNormal]; }
}
- (void)progressChanged:(UISlider *)slider { if (self.player.duration > 0) self.player.currentTime = slider.value * self.player.duration; }
- (void)volumeChanged:(UISlider *)slider { self.player.volume = slider.value; }
- (void)openMenu:(id)sender {
    UIActionSheet *sheet = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Kapat" destructiveButtonTitle:nil otherButtonTitles:@"MP3 içe aktar", @"Çalma listeleri", @"Tüm şarkılar", nil];
    [sheet showInView:self.view];
}
- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 0) {
        FolderBrowserViewController *browser = [[FolderBrowserViewController alloc] initWithFolder:@"/var/mobile" destination:[self musicFolder]];
        __block PlayerViewController *controller = self;
        browser.completion = ^(NSUInteger imported, NSUInteger failed) {
            [controller scanMusicFolder];
            NSString *message = [NSString stringWithFormat:@"%lu MP3 aktarıldı. %lu dosya aktarılamadı.", (unsigned long)imported, (unsigned long)failed];
            [[[UIAlertView alloc] initWithTitle:@"İçe aktarma tamamlandı" message:message delegate:nil cancelButtonTitle:@"Tamam" otherButtonTitles:nil] show];
        };
        UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:browser];
        browser.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Kapat" style:UIBarButtonItemStylePlain target:self action:@selector(closePresentedController)];
        [self presentViewController:navigation animated:YES completion:nil];
    } else if (buttonIndex == 1) {
        PlaylistViewController *playlists = [[PlaylistViewController alloc] initWithTracks:self.allTracks];
        __block PlayerViewController *controller = self;
        playlists.playPlaylist = ^(NSString *name, NSArray *paths) { [controller playNamedPlaylist:name paths:paths]; };
        [self presentViewController:[[UINavigationController alloc] initWithRootViewController:playlists] animated:YES completion:nil];
    } else if (buttonIndex == 2) {
        self.tracks = self.allTracks; self.activePlaylistName = nil; self.currentIndex = 0;
        self.listHeading.text = @"Dinleme listesi"; [self.tableView reloadData];
        if (self.tracks.count) [self loadTrackAtIndex:0 autoplay:YES];
    }
}
- (void)closePresentedController { [self dismissViewControllerAnimated:YES completion:nil]; }
- (void)playNamedPlaylist:(NSString *)name paths:(NSArray *)paths {
    NSMutableArray *ordered = [NSMutableArray array];
    for (NSString *path in paths) {
        for (SenceTrack *track in self.allTracks) {
            if ([track.filePath isEqualToString:path]) { [ordered addObject:track]; break; }
        }
    }
    if (!ordered.count) return;
    self.tracks = ordered; self.activePlaylistName = name; self.currentIndex = 0;
    self.listHeading.text = name; [self.tableView reloadData];
    [self loadTrackAtIndex:0 autoplay:YES];
}
- (void)previousTrack:(id)sender { if (self.tracks.count) [self loadTrackAtIndex:(self.currentIndex + self.tracks.count - 1) % self.tracks.count autoplay:YES]; }
- (void)nextTrack:(id)sender { if (self.tracks.count) [self loadTrackAtIndex:(self.currentIndex + 1) % self.tracks.count autoplay:YES]; }
- (void)startTimer { [self.progressTimer invalidate]; self.progressTimer = [NSTimer scheduledTimerWithTimeInterval:.25 target:self selector:@selector(updateProgress) userInfo:nil repeats:YES]; }
- (void)updateProgress { if (!self.player || self.player.duration <= 0) return; self.progressSlider.value = self.player.currentTime / self.player.duration; self.timeLabel.text = [NSString stringWithFormat:@"%@ / %@", [self timeString:self.player.currentTime], [self timeString:self.player.duration]]; }
- (NSString *)timeString:(NSTimeInterval)time { return [NSString stringWithFormat:@"%d:%02d", (int)time / 60, (int)time % 60]; }
- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag { NSInteger next = self.currentIndex + 1; if (next < (NSInteger)self.tracks.count) [self loadTrackAtIndex:next autoplay:YES]; else [self.playButton setTitle:@"▶" forState:UIControlStateNormal]; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.tracks.count; }
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath { return YES; }
- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath { return UITableViewCellEditingStyleNone; }
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)sourceIndexPath toIndexPath:(NSIndexPath *)destinationIndexPath {
    SenceTrack *currentTrack = self.tracks[self.currentIndex];
    NSMutableArray *mutableTracks = [self.tracks mutableCopy];
    SenceTrack *moving = mutableTracks[sourceIndexPath.row];
    [mutableTracks removeObjectAtIndex:sourceIndexPath.row];
    [mutableTracks insertObject:moving atIndex:destinationIndexPath.row];
    self.tracks = mutableTracks;
    self.currentIndex = [self.tracks indexOfObject:currentTrack];
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellID = @"TrackCell"; UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellID];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
    SenceTrack *track = self.tracks[indexPath.row]; cell.textLabel.text = track.title; cell.detailTextLabel.text = track.artist;
    cell.textLabel.textColor = [UIColor whiteColor]; cell.detailTextLabel.textColor = [UIColor colorWithWhite:.55 alpha:1]; cell.backgroundColor = [UIColor clearColor];
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath { [self loadTrackAtIndex:indexPath.row autoplay:YES]; }

@end
