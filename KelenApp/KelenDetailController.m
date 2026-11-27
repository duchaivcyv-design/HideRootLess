#import "KelenDetailController.h"
#import "KelenStore.h"
#import "KelenStrings.h"

@interface KelenDetailController ()
@property (nonatomic, copy) NSString *bundleID;
@property (nonatomic, copy) NSString *displayName;
@property (nonatomic, strong) NSMutableDictionary *entry;
@end

@implementation KelenDetailController

- (instancetype)initWithBundleID:(NSString *)bundleID name:(NSString *)name {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) {
        _bundleID = [bundleID copy];
        _displayName = [name copy];
        _entry = [[KelenStore shared] entryForBundleID:bundleID];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.displayName ?: self.bundleID;
}

#pragma mark - Data

- (NSArray<NSDictionary *> *)modules { return [KelenStore shared].moduleKeys; }

- (void)persist {
    [[KelenStore shared] setEntry:self.entry forBundleID:self.bundleID];
    [[KelenStore shared] save];
}

#pragma mark - Table view

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 3; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0 || section == 1) return 1;
    return (NSInteger)self.modules.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return [KelenStrings t:@"detailBypassGroup"];
    if (section == 1) return [KelenStrings t:@"detailCleanGroup"];
    return [KelenStrings t:@"detailModuleGroup"];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 0) return [KelenStrings t:@"detailBypassFooter"];
    if (section == 1) return [KelenStrings t:@"cleanFooter"];
    return [KelenStrings t:@"moduleFooter"];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"row"]
        ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"row"];
    cell.accessoryView = nil;

    UISwitch *sw = [UISwitch new];

    if (indexPath.section == 0) {
        cell.textLabel.text = [KelenStrings t:@"detailBypassSwitch"];
        sw.on = [self.entry[@"Enable"] boolValue];
        sw.tag = 0;
        [sw addTarget:self action:@selector(enableToggled:) forControlEvents:UIControlEventValueChanged];
    } else if (indexPath.section == 1) {
        cell.textLabel.text = [KelenStrings t:@"cleanSwitch"];
        sw.on = [self.entry[@"CleanResidue"] boolValue];
        sw.tag = 1;
        [sw addTarget:self action:@selector(cleanToggled:) forControlEvents:UIControlEventValueChanged];
    } else {
        NSDictionary *m = self.modules[indexPath.row];
        cell.textLabel.text = [KelenStrings t:m[@"title"]];
        id local = self.entry[m[@"key"]];
        id global = [[KelenStore shared] globalValueForKey:m[@"key"]];
        BOOL on = (local != nil) ? [local boolValue] : [global boolValue];
        sw.on = on;
        sw.tag = 20 + indexPath.row;
        [sw addTarget:self action:@selector(moduleToggled:) forControlEvents:UIControlEventValueChanged];
    }

    cell.accessoryView = sw;
    return cell;
}

#pragma mark - Actions

- (void)enableToggled:(UISwitch *)sw {
    self.entry[@"Enable"] = @(sw.on);
    [self persist];
}

- (void)cleanToggled:(UISwitch *)sw {
    self.entry[@"CleanResidue"] = @(sw.on);
    [self persist];
}

- (void)moduleToggled:(UISwitch *)sw {
    NSDictionary *m = self.modules[sw.tag - 20];
    self.entry[m[@"key"]] = @(sw.on);
    [self persist];
}

@end
