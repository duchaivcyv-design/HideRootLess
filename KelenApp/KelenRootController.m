#import "KelenRootController.h"
#import "KelenStore.h"
#import "KelenStrings.h"
#import "KelenDetailController.h"

@implementation KelenRootController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [KelenStrings t:@"appTitle"];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

#pragma mark - Data

- (NSArray<NSDictionary *> *)presets { return [KelenStore shared].presets; }
- (NSArray<NSDictionary *> *)apps    { return [KelenStore shared].installedApps; }

- (NSString *)subtitleForApp:(NSDictionary *)app {
    KelenStore *store = [KelenStore shared];
    NSMutableDictionary *entry = [store entryForBundleID:app[@"id"]];
    BOOL enable = [entry[@"Enable"] boolValue];
    BOOL clean  = [entry[@"CleanResidue"] boolValue];

    NSMutableArray *parts = [NSMutableArray array];
    [parts addObject:enable ? [KelenStrings t:@"stateOn"] : [KelenStrings t:@"stateOff"]];
    if (clean) [parts addObject:[KelenStrings t:@"cleanSwitch"]];
    [parts addObject:[app[@"store"] boolValue] ? [KelenStrings t:@"sourceAppStore"]
                                                : [KelenStrings t:@"sourceSideload"]];
    return [parts componentsJoinedByString:@"  •  "];
}

#pragma mark - Table view

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 3; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 1;
    if (section == 1) return (NSInteger)self.presets.count;
    return (NSInteger)self.apps.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return [KelenStrings t:@"masterLabel"];
    if (section == 1) return [KelenStrings t:@"presetHeader"];
    return [KelenStrings t:@"appsHeader"];
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 0) return [KelenStrings t:@"masterFooter"];
    if (section == 1) return nil;
    return [NSString stringWithFormat:@"%@\n%@", [KelenStrings t:@"appsFooter"],
                                            [KelenStrings t:@"readyHint"]];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"master"]
            ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"master"];
        cell.textLabel.text = [KelenStrings t:@"masterLabel"];
        UISwitch *sw = [UISwitch new];
        sw.on = [KelenStore shared].masterSwitch;
        [sw addTarget:self action:@selector(masterToggled:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
        return cell;
    }

    if (indexPath.section == 1) {
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"preset"]
            ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"preset"];
        NSDictionary *p = self.presets[indexPath.row];
        cell.textLabel.text = [KelenStrings t:p[@"title"]];
        UISwitch *sw = [UISwitch new];
        sw.on = [[KelenStore shared] presetActive:p[@"id"]];
        sw.tag = indexPath.row;
        [sw addTarget:self action:@selector(presetToggled:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
        return cell;
    }

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"app"]
        ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"app"];
    NSDictionary *app = self.apps[indexPath.row];
    cell.textLabel.text = app[@"name"];
    cell.detailTextLabel.text = [self subtitleForApp:app];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section != 2) return;
    NSDictionary *app = self.apps[indexPath.row];
    KelenDetailController *detail = [[KelenDetailController alloc] initWithBundleID:app[@"id"]
                                                                                 name:app[@"name"]];
    [self.navigationController pushViewController:detail animated:YES];
}

#pragma mark - Actions

- (void)masterToggled:(UISwitch *)sw {
    [KelenStore shared].masterSwitch = sw.on;
    [[KelenStore shared] save];
}

- (void)presetToggled:(UISwitch *)sw {
    NSDictionary *p = self.presets[sw.tag];
    [[KelenStore shared] applyPreset:p[@"id"] on:sw.on];
    [[KelenStore shared] save];
    [self.tableView reloadData];
}

@end
