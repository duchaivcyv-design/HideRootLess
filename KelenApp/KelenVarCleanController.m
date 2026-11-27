#import "KelenVarCleanController.h"
#import "KelenStore.h"
#import "KelenStrings.h"

@interface KelenVarCleanController ()
@property (nonatomic, strong) NSArray *apps;
@property (nonatomic, strong) UIButton *selectAllButton;
@property (nonatomic, strong) UIButton *cleanButton;
@end

@implementation KelenVarCleanController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [KelenStrings t:@"tabVarClean"];

    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 88)];
    header.backgroundColor = UIColor.systemGroupedBackgroundColor;

    self.selectAllButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.selectAllButton setTitle:[KelenStrings t:@"cleanSelectAll"] forState:UIControlStateNormal];
    self.selectAllButton.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    [self.selectAllButton addTarget:self action:@selector(selectAllTapped) forControlEvents:UIControlEventTouchUpInside];

    self.cleanButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.cleanButton setTitle:[KelenStrings t:@"cleanRun"] forState:UIControlStateNormal];
    [self.cleanButton.titleLabel setFont:[UIFont systemFontOfSize:16 weight:UIFontWeightSemibold]];
    [self.cleanButton addTarget:self action:@selector(cleanTapped) forControlEvents:UIControlEventTouchUpInside];

    self.selectAllButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.cleanButton.translatesAutoresizingMaskIntoConstraints = NO;
    [header addSubview:self.selectAllButton];
    [header addSubview:self.cleanButton];
    [NSLayoutConstraint activateConstraints:@[
        [self.selectAllButton.leadingAnchor constraintEqualToAnchor:header.leadingAnchor constant:20],
        [self.selectAllButton.centerYAnchor constraintEqualToAnchor:header.centerYAnchor],
        [self.cleanButton.trailingAnchor constraintEqualToAnchor:header.trailingAnchor constant:-20],
        [self.cleanButton.centerYAnchor constraintEqualToAnchor:header.centerYAnchor]
    ]];
    self.tableView.tableHeaderView = header;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.apps = [KelenStore shared].installedApps;
    [self.tableView reloadData];
}

#pragma mark - Actions

- (void)selectAllTapped {
    KelenStore *store = [KelenStore shared];
    BOOL anyOff = NO;
    for (NSDictionary *app in self.apps) {
        NSMutableDictionary *e = [store entryForBundleID:app[@"id"]];
        if (![e[@"CleanResidue"] boolValue]) anyOff = YES;
    }
    for (NSDictionary *app in self.apps) {
        [store setAppClean:anyOff forBundleID:app[@"id"]];
    }
    [store save];
    [self.tableView reloadData];
}

- (void)cleanTapped {
    // Vie don thuc su chay trong chinh tien trinh ung dung dich boi tweak khi mo app.
    // Tai day chi bao luu danh dau va gui thong bao reload.
    [[KelenStore shared] save];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[KelenStrings t:@"cleanDoneTitle"]
                                                                    message:[KelenStrings t:@"cleanDoneMessage"]
                                                             preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

#pragma mark - Table

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.apps.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return [KelenStrings t:@"cleanFooter"];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"clean"]
        ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"clean"];
    NSDictionary *app = self.apps[indexPath.row];
    cell.textLabel.text = app[@"name"];
    cell.detailTextLabel.text = app[@"id"];
    cell.imageView.image = [UIImage systemImageNamed:@"trash"];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    KelenStore *store = [KelenStore shared];
    NSMutableDictionary *e = [store entryForBundleID:app[@"id"]];
    UISwitch *sw = [UISwitch new];
    sw.on = [e[@"CleanResidue"] boolValue];
    sw.tag = indexPath.row;
    [sw addTarget:self action:@selector(cleanSwitchToggled:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;
    return cell;
}

- (void)cleanSwitchToggled:(UISwitch *)sw {
    NSDictionary *app = self.apps[sw.tag];
    KelenStore *store = [KelenStore shared];
    [store setAppClean:sw.on forBundleID:app[@"id"]];
    [store save];
}

@end
