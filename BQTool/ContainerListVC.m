/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
#import "ContainerListVC.h"
#import "BQCore.h"
#import "ContainerBrowseVC.h"

/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
@interface ContainerListVC ()
@property (nonatomic, copy) NSArray<NSDictionary *> *entries;
@end

@implementation ContainerListVC

- (instancetype)init {
    return [super initWithStyle:UITableViewStylePlain];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.rootPath.lastPathComponent;
    self.entries = @[];

    dispatch_async(BQWorkQueue(), ^{
        NSArray *list = BQListContainers(self.rootPath);
        dispatch_async(dispatch_get_main_queue(), ^{
            self.entries = list;
            [self.tableView reloadData];
        });
    });
}

#pragma mark - Table

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.entries.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.rootPath;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell"];
    if(!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                            reuseIdentifier:@"cell"];
    NSDictionary *e = self.entries[indexPath.row];
    cell.textLabel.text = e[@"id"] ?: e[@"name"];
    cell.detailTextLabel.text = e[@"name"];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *e = self.entries[indexPath.row];
    ContainerBrowseVC *vc = [[ContainerBrowseVC alloc] init];
    vc.container = e[@"path"];
    vc.rel = @"";
    [self.navigationController pushViewController:vc animated:YES];
}

@end
/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */