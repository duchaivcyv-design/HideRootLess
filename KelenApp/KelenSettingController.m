#import "KelenSettingController.h"
#import "KelenStore.h"
#import "KelenStrings.h"
#import "KelenTermsController.h"

@interface KelenSettingController ()
@property (nonatomic, strong) NSArray *presets;
@property (nonatomic, strong) NSArray *modules;
@end

@implementation KelenSettingController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = [KelenStrings t:@"tabSetting"];
    self.presets = [KelenStore shared].presets;
    self.modules = [KelenStore shared].moduleKeys;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

#pragma mark - Data

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 5; }

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 0: return [KelenStrings t:@"generalHeader"];
        case 1: return [KelenStrings t:@"presetHeader"];
        case 2: return [KelenStrings t:@"moduleGlobalHeader"];
        case 3: return [KelenStrings t:@"rulesHeader"];
        default: return [KelenStrings t:@"termsHeader"];
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 0) return [KelenStrings t:@"whitelistFooter"];
    if (section == 2) return [KelenStrings t:@"moduleFooter"];
    if (section == 4) return [KelenStrings t:@"termsFooter"];
    return nil;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 2;
    if (section == 1) return (NSInteger)self.presets.count;
    if (section == 2) return (NSInteger)self.modules.count;
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"row"]
        ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"row"];
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;
    KelenStore *store = [KelenStore shared];

    if (indexPath.section == 0) {
        UISwitch *sw = [UISwitch new];
        if (indexPath.row == 0) {
            cell.textLabel.text = [KelenStrings t:@"masterLabel"];
            sw.on = store.masterSwitch;
            sw.tag = 0;
            [sw addTarget:self action:@selector(masterToggled:) forControlEvents:UIControlEventValueChanged];
        } else {
            cell.textLabel.text = [KelenStrings t:@"whitelistLabel"];
            sw.on = store.whitelistMode;
            sw.tag = 1;
            [sw addTarget:self action:@selector(whitelistToggled:) forControlEvents:UIControlEventValueChanged];
        }
        cell.accessoryView = sw;
        return cell;
    }

    if (indexPath.section == 1) {
        NSDictionary *p = self.presets[indexPath.row];
        cell.textLabel.text = [KelenStrings t:p[@"title"]];
        UISwitch *sw = [UISwitch new];
        sw.on = [store presetActive:p[@"id"]];
        sw.tag = 100 + indexPath.row;
        [sw addTarget:self action:@selector(presetToggled:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
        return cell;
    }

    if (indexPath.section == 2) {
        NSDictionary *m = self.modules[indexPath.row];
        cell.textLabel.text = [KelenStrings t:m[@"title"]];
        id v = [store globalValueForKey:m[@"key"]];
        UISwitch *sw = [UISwitch new];
        sw.on = [v boolValue];
        sw.tag = 200 + indexPath.row;
        [sw addTarget:self action:@selector(moduleToggled:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
        return cell;
    }

    if (indexPath.section == 3) {
        cell.textLabel.text = [KelenStrings t:@"rulesTitle"];
        cell.detailTextLabel.text = [KelenStore rulesFilePath];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return cell;
    }

    cell.textLabel.text = [KelenStrings t:@"termsRowTitle"];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 3) {
        NSURL *filza = [NSURL URLWithString:@"filza://"];
        if ([[UIApplication sharedApplication] canOpenURL:filza]) {
            [[UIApplication sharedApplication] openURL:filza options:@{} completionHandler:nil];
        } else {
            UIPasteboard.generalPasteboard.string = [KelenStore rulesFilePath];
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:[KelenStrings t:@"rulesTitle"]
                                                                            message:[KelenStrings t:@"rulesOpenMessage"]
                                                                     preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:alert animated:YES completion:nil];
        }
    } else if (indexPath.section == 4) {
        [self.navigationController pushViewController:[KelenTermsController new] animated:YES];
    }
}

#pragma mark - Actions

- (void)masterToggled:(UISwitch *)sw {
    [KelenStore shared].masterSwitch = sw.on;
    [[KelenStore shared] save];
}

- (void)whitelistToggled:(UISwitch *)sw {
    [KelenStore shared].whitelistMode = sw.on;
    [[KelenStore shared] save];
}

- (void)presetToggled:(UISwitch *)sw {
    NSDictionary *p = self.presets[sw.tag - 100];
    [[KelenStore shared] applyPreset:p[@"id"] on:sw.on];
    [[KelenStore shared] save];
    [self.tableView reloadData];
}

- (void)moduleToggled:(UISwitch *)sw {
    NSDictionary *m = self.modules[sw.tag - 200];
    [[KelenStore shared] setGlobalValue:sw.on forKey:m[@"key"]];
    [[KelenStore shared] save];
}

@end
