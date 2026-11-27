#import "KelenRootController.h"
#import "KelenStore.h"
#import "KelenStrings.h"

// Tab "Blacklist": danh sach ung dung da cai, moi dong mot cong tac.
// Mac dinh TAT; bat moi dong = chi bat an jailbreak cho rieng ung dung do.

@interface KelenRootController () <UISearchBarDelegate>
@property (nonatomic, strong) UISearchBar *searchBar;
@property (nonatomic, strong) NSArray *apps;
@property (nonatomic, strong) NSArray *filtered;
@end

@implementation KelenRootController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [KelenStrings t:@"tabBlacklist"];

    self.searchBar = [[UISearchBar alloc] init];
    self.searchBar.placeholder = [KelenStrings t:@"searchPlaceholder"];
    self.searchBar.delegate = self;
    self.searchBar.searchBarStyle = UISearchBarStyleMinimal;
    self.tableView.tableHeaderView = self.searchBar;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reloadApps];
    [self.tableView reloadData];
}

- (void)reloadApps {
    self.apps = [KelenStore shared].installedApps;
    NSString *q = self.searchBar.text.lowercaseString;
    if (q.length == 0) {
        self.filtered = self.apps;
        return;
    }
    NSPredicate *p = [NSPredicate predicateWithBlock:^BOOL(NSDictionary *a, NSDictionary *b) {
    NSString *name = a[@"name"];
    NSString *bid  = a[@"id"];
    return [name.lowercaseString containsString:q] ||
           [bid.lowercaseString containsString:q];
}];
    self.filtered = [self.apps filteredArrayUsingPredicate:p];
}

#pragma mark - Search

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText {
    [self reloadApps];
    [self.tableView reloadData];
}

#pragma mark - Table

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 1; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.filtered.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return [NSString stringWithFormat:@"%@\n%@", [KelenStrings t:@"blacklistFooter"],
                                            [KelenStrings t:@"readyHint"]];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"app"]
        ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"app"];

    NSDictionary *app = self.filtered[indexPath.row];
    cell.textLabel.text = app[@"name"];
    cell.detailTextLabel.text = app[@"id"];
    cell.imageView.image = [UIImage systemImageNamed:@"app"];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    KelenStore *store = [KelenStore shared];
    NSMutableDictionary *entry = [store entryForBundleID:app[@"id"]];
    BOOL on = [entry[@"Enable"] boolValue];

    UISwitch *sw = [UISwitch new];
    sw.on = on;
    sw.tag = indexPath.row;
    [sw addTarget:self action:@selector(appSwitchToggled:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;
    return cell;
}

- (void)appSwitchToggled:(UISwitch *)sw {
    NSDictionary *app = self.filtered[sw.tag];
    KelenStore *store = [KelenStore shared];
    [store setAppEnabled:sw.on forBundleID:app[@"id"]];
    BOOL ok = [store save];
    if (!ok) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:[KelenStrings t:@"writeErrorTitle"]
                                                                        message:[KelenStrings t:@"writeErrorMessage"]
                                                                     preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

@end
