/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
#import "ContainerBrowseVC.h"
#import "BQCore.h"
#import "FileViewVC.h"

/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
@interface ContainerBrowseVC ()
@property (nonatomic, copy) NSArray<NSDictionary *> *entries;
@end

@implementation ContainerBrowseVC

- (instancetype)init {
    return [super initWithStyle:UITableViewStylePlain];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.rel.length ? self.rel.lastPathComponent : self.container.lastPathComponent;
    self.entries = @[];

    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd
                                                      target:self
                                                      action:@selector(importFile)];

    [self load];
}

- (void)load {
    NSString *container = self.container;
    NSString *rel = self.rel;
    dispatch_async(BQWorkQueue(), ^{
        NSString *err = nil;
        NSArray *names = BQListPath(container, rel, &err);
        NSMutableArray *items = [NSMutableArray array];
        for(NSString *name in (names ?: @[])){
            NSString *child = rel.length ? [rel stringByAppendingPathComponent:name] : name;
            NSString *serr = nil;
            NSDictionary *st = BQStatPath(container, child, &serr);
            BOOL isDir = [st[@"isDir"] boolValue];
            NSNumber *size = st[@"size"] ?: @0;
            [items addObject:@{@"name":name, @"rel":child, @"isDir":@(isDir), @"size":size}];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            self.entries = items;
            [self.tableView reloadData];
        });
    });
}

#pragma mark - Table

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.entries.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return self.rel;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if(!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1
                                            reuseIdentifier:@"cell"];
    NSDictionary *e = self.entries[indexPath.row];
    BOOL isDir = [e[@"isDir"] boolValue];
    cell.textLabel.text = e[@"name"];
    cell.detailTextLabel.text = isDir ? BQLocalizedString(@"Directory") :
        [NSByteCountFormatter stringFromByteCount:[e[@"size"] longLongValue] countStyle:NSByteCountFormatterCountStyleFile];
    cell.accessoryType = isDir ? UITableViewCellAccessoryDisclosureIndicator : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *e = self.entries[indexPath.row];
    if([e[@"isDir"] boolValue]){
        ContainerBrowseVC *vc = [[ContainerBrowseVC alloc] init];
        vc.container = self.container;
        vc.rel = e[@"rel"];
        [self.navigationController pushViewController:vc animated:YES];
    } else {
        FileViewVC *vc = [[FileViewVC alloc] init];
        vc.container = self.container;
        vc.rel = e[@"rel"];
        vc.displayName = e[@"name"];
        vc.editable = YES;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView
trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath {
    __weak typeof(self) weakSelf = self;
    UIContextualAction *del = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive
        title:BQLocalizedString(@"Delete") handler:^(UIContextualAction *a, UIView *v, void (^completion)(BOOL)){
            NSDictionary *e = weakSelf.entries[indexPath.row];
            NSString *container = weakSelf.container;
            NSString *rel = e[@"rel"];
            dispatch_async(BQWorkQueue(), ^{
                NSString *err = nil;
                BQDeletePath(container, rel, &err);
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(YES);
                    [weakSelf load];
                });
            });
        }];
    return [UISwipeActionsConfiguration configurationWithActions:@[del]];
}

#pragma mark - Import

- (void)importFile {
    UIDocumentPickerViewController *picker =
        [[UIDocumentPickerViewController alloc] initWithDocumentTypes:@[@"public.data"]
                                                             inMode:UIDocumentPickerModeImport];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller
didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    NSURL *url = urls.firstObject;
    if(!url) return;
    [url startAccessingSecurityScopedResource];
    NSData *data = [NSData dataWithContentsOfURL:url];
    [url stopAccessingSecurityScopedResource];
    if(!data.length){
        [self alert:BQLocalizedString(@"The selected file is empty.")];
        return;
    }

    NSString *name = url.lastPathComponent;
    NSString *child = self.rel.length ? [self.rel stringByAppendingPathComponent:name] : name;
    NSString *container = self.container;
    dispatch_async(BQWorkQueue(), ^{
        NSString *err = nil;
        BOOL ok = BQWritePath(container, child, data, &err);
        dispatch_async(dispatch_get_main_queue(), ^{
            if(!ok) [self alert:err ?: BQLocalizedString(@"Import failed")];
            [self load];
        });
    });
}

- (void)alert:(NSString *)msg {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:BQLocalizedString(@"Import failed")
                                                              message:msg
                                                       preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:BQLocalizedString(@"OK")
                                          style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

@end
/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */