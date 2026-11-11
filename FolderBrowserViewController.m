#import "FolderBrowserViewController.h"

@interface FolderBrowserViewController ()
@property (nonatomic, strong) NSArray *folders;
@property (nonatomic, strong) NSArray *visibleFiles;
@end

@implementation FolderBrowserViewController

- (id)initWithFolder:(NSString *)folder destination:(NSString *)destination {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) { self.folderPath = folder; self.destinationPath = destination; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [self.folderPath isEqualToString:@"/"] ? @"Dosyalar" : [self.folderPath lastPathComponent];
    self.tableView.backgroundColor = [UIColor colorWithRed:.055 green:.067 blue:.11 alpha:1];
    self.tableView.separatorColor = [UIColor colorWithRed:.18 green:.20 blue:.29 alpha:1];
    if (![self.folderPath isEqualToString:@"/"]) self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"MP3'leri aktar" style:UIBarButtonItemStyleDone target:self action:@selector(importFolder)];
    NSError *error = nil;
    NSArray *names = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:self.folderPath error:&error];
    if (error) {
        [[[UIAlertView alloc] initWithTitle:@"Klasör açılamadı" message:[error localizedDescription] delegate:nil cancelButtonTitle:@"Tamam" otherButtonTitles:nil] show];
        names = @[];
    }
    NSMutableArray *dirs = [NSMutableArray array], *files = [NSMutableArray array];
    for (NSString *name in names) {
        NSString *path = [self.folderPath stringByAppendingPathComponent:name]; BOOL isDirectory = NO;
        if ([[NSFileManager defaultManager] fileExistsAtPath:path isDirectory:&isDirectory]) {
            if (isDirectory) [dirs addObject:name];
            else [files addObject:name];
        }
    }
    self.folders = [dirs sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    self.visibleFiles = [files sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return section ? @"Dosyalar" : @"Klasörler"; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return section ? self.visibleFiles.count : self.folders.count; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *identifier = @"File";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:identifier];
    NSString *name = indexPath.section ? self.visibleFiles[indexPath.row] : self.folders[indexPath.row];
    cell.textLabel.text = name;
    BOOL mp3 = [[[name pathExtension] lowercaseString] isEqualToString:@"mp3"];
    cell.detailTextLabel.text = indexPath.section ? (mp3 ? @"MP3 · aktarılabilir" : @"Dosya") : @"Klasör";
    cell.textLabel.textColor = [UIColor whiteColor]; cell.detailTextLabel.textColor = mp3 ? [UIColor colorWithRed:.78 green:.80 blue:1 alpha:1] : [UIColor colorWithWhite:.55 alpha:1];
    cell.backgroundColor = [UIColor colorWithRed:.055 green:.067 blue:.11 alpha:1];
    cell.textLabel.backgroundColor = [UIColor clearColor]; cell.detailTextLabel.backgroundColor = [UIColor clearColor];
    cell.accessoryType = indexPath.section ? UITableViewCellAccessoryNone : UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section) return;
    FolderBrowserViewController *next = [[FolderBrowserViewController alloc] initWithFolder:[self.folderPath stringByAppendingPathComponent:self.folders[indexPath.row]] destination:self.destinationPath];
    next.completion = self.completion;
    [self.navigationController pushViewController:next animated:YES];
}

- (void)importFolder {
    self.navigationItem.rightBarButtonItem.enabled = NO;
    UIActivityIndicatorView *spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleGray];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:spinner];
    [spinner startAnimating];
    NSString *sourceFolder = [self.folderPath stringByStandardizingPath];
    NSString *targetFolder = [self.destinationPath stringByStandardizingPath];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSFileManager *files = [NSFileManager defaultManager];
        NSDirectoryEnumerator *enumerator = [files enumeratorAtPath:sourceFolder];
        NSUInteger imported = 0, failed = 0; NSString *relative;
        while ((relative = [enumerator nextObject])) {
            NSString *source = [[sourceFolder stringByAppendingPathComponent:relative] stringByStandardizingPath];
            if ([source isEqualToString:targetFolder] || [source hasPrefix:[targetFolder stringByAppendingString:@"/"]]) {
                [enumerator skipDescendents]; continue;
            }
            if (![[[relative pathExtension] lowercaseString] isEqualToString:@"mp3"]) continue;
            BOOL directory = NO; if (![files fileExistsAtPath:source isDirectory:&directory] || directory) continue;
            NSString *base = [relative lastPathComponent];
            NSString *destination = [targetFolder stringByAppendingPathComponent:base];
            NSString *stem = [base stringByDeletingPathExtension]; NSUInteger suffix = 2;
            while ([files fileExistsAtPath:destination]) {
                destination = [targetFolder stringByAppendingPathComponent:[NSString stringWithFormat:@"%@ (%lu).mp3", stem, (unsigned long)suffix++]];
            }
            NSError *error = nil;
            if ([files copyItemAtPath:source toPath:destination error:&error]) imported++; else failed++;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (self.completion) self.completion(imported, failed);
            [self.navigationController dismissViewControllerAnimated:YES completion:nil];
        });
    });
}

@end
