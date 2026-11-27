#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

#define PREFS_PATH @"/var/mobile/Library/Preferences/com.kelen.deepbypass.plist"
#define RELOAD_NAME CFSTR("com.kelen.deepbypass/ReloadPrefs")

// Khai báo các class Private API để trình biên dịch hiểu
@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (NSArray *)allInstalledApplications;
@end

@interface LSApplicationProxy : NSObject
@property(nonatomic, readonly) NSString *applicationIdentifier;
@property(nonatomic, readonly) NSString *localizedName;
@property(nonatomic, readonly) NSURL *bundleURL;
@property(nonatomic, readonly) NSURL *dataContainerURL;
@end

#pragma mark - Helper Functions

static NSMutableDictionary *KelenReadPrefs(void) {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:PREFS_PATH];
    return d ? [d mutableCopy] : [NSMutableDictionary dictionary];
}

static void KelenWritePrefs(NSDictionary *d) {
    [d writeToFile:PREFS_PATH atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                          RELOAD_NAME, NULL, NULL, YES);
}

static NSArray *KelenUserApps(void) {
    NSMutableArray *result = [NSMutableArray array];
    id ws = [LSApplicationWorkspace defaultWorkspace];
    for (id proxy in [ws allInstalledApplications] ?: @[]) {
        NSString *bid = [proxy applicationIdentifier];
        NSString *name = [proxy localizedName];
        NSString *path = [[[[proxy bundleURL] path] lowercaseString] copy];
        
        if (!bid.length || !name.length || [bid hasPrefix:@"com.apple."]) continue;
        if ([path containsString:@"/system/"] || [path containsString:@"/var/jb/"]) continue;
        
        NSString *lowerBid = bid.lowercaseString;
        if ([lowerBid containsString:@"cydia"] ||
            [lowerBid containsString:@"sileo"] ||
            [lowerBid containsString:@"zebra"] ||
            [lowerBid containsString:@"trollstore"]) continue;
            
        [result addObject:@{@"id":bid, @"name":name}];
    }
    
    [result sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) {
        return [a[@"name"] localizedCaseInsensitiveCompare:b[@"name"]];
    }];
    return result;
}

#pragma mark - KelenAppDetail (Trang chi tiết từng App)

@interface KelenAppDetail : UITableViewController
@property(nonatomic, copy) NSString *bundleID;
@property(nonatomic, copy) NSString *appName;
@property(nonatomic, strong) NSMutableDictionary *prefs;
@property(nonatomic, strong) NSMutableDictionary *entry;
@end

@implementation KelenAppDetail

// SỬA LỖI: Khởi tạo style InsetGrouped trực tiếp từ hàm init của ViewController
- (instancetype)init {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) { }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.appName ?: self.bundleID;
    
    self.prefs = KelenReadPrefs();
    self.entry = [self.prefs[self.bundleID] isKindOfClass:[NSDictionary class]]
        ? [self.prefs[self.bundleID] mutableCopy] : [NSMutableDictionary dictionary];
        
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave target:self action:@selector(save)];
}

- (NSArray *)items {
    return @[
      @[@"Enable", @"Bật bypass cho ứng dụng"],
      @[@"CleanResidue", @"Dọn dữ liệu tạm trong container"],
      @[@"KelenHookFileSystem", @"Mô-đun File System"],
      @[@"KelenHookDyld", @"Mô-đun Dyld"],
      @[@"KelenHookSysctl", @"Mô-đun Sysctl"],
      @[@"KelenHookAntiDebug", @"Mô-đun Anti-Debug"],
      @[@"KelenHookObjC", @"Mô-đun Objective-C"],
      @[@"KelenHookStrings", @"Mô-đun lọc chuỗi"],
      @[@"KelenHookEnv", @"Mô-đun Environment"]
    ];
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { 
    return self.items.count; 
}

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)p {
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:@"toggle"];
    if (!c) c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"toggle"];
    
    NSArray *item = self.items[p.row];
    c.textLabel.text = item[1];
    c.detailTextLabel.text = item[0];
    
    UISwitch *sw = [UISwitch new];
    id value = self.entry[item[0]];
    sw.on = value ? [value boolValue] : [item[0] isEqual:@"Enable"];
    sw.accessibilityIdentifier = item[0];
    
    [sw addTarget:self action:@selector(changed:) forControlEvents:UIControlEventValueChanged];
    c.accessoryView = sw;
    c.selectionStyle = UITableViewCellSelectionStyleNone; // Tránh hiệu ứng xám khi chạm vào ô switch
    
    return c;
}

- (void)changed:(UISwitch *)sw { 
    self.entry[sw.accessibilityIdentifier] = @(sw.on); 
}

- (void)save {
    self.prefs[self.bundleID] = self.entry;
    KelenWritePrefs(self.prefs);
    
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Đã lưu" message:@"Cấu hình đã được lưu. Hãy mở lại ứng dụng mục tiêu để áp dụng." preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}
@end

#pragma mark - KelenRootController (Trang danh sách App)

@interface KelenRootController : UITableViewController
@property(nonatomic, strong) NSArray *apps;
@end

@implementation KelenRootController

// SỬA LỖI: Khởi tạo style InsetGrouped
- (instancetype)init {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) { }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"HideRootLess";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(refresh)];
    [self refresh];
}

- (void)refresh { 
    self.apps = KelenUserApps(); 
    [self.tableView reloadData]; 
}

- (NSInteger)tableView:(UITableView *)t numberOfRowsInSection:(NSInteger)s { 
    return self.apps.count; 
}

- (UITableViewCell *)tableView:(UITableView *)t cellForRowAtIndexPath:(NSIndexPath *)p {
    UITableViewCell *c = [t dequeueReusableCellWithIdentifier:@"app"];
    if (!c) c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"app"];
    
    NSDictionary *a = self.apps[p.row];
    c.textLabel.text = a[@"name"]; 
    c.detailTextLabel.text = a[@"id"];
    c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    
    return c;
}

- (void)tableView:(UITableView *)t didSelectRowAtIndexPath:(NSIndexPath *)p {
    [t deselectRowAtIndexPath:p animated:YES];
    
    NSDictionary *a = self.apps[p.row];
    KelenAppDetail *d = [KelenAppDetail new];
    d.bundleID = a[@"id"]; 
    d.appName = a[@"name"];
    
    [self.navigationController pushViewController:d animated:YES];
}
@end

#pragma mark - AppDelegate & Main

@interface KelenAppDelegate : UIResponder <UIApplicationDelegate>
@property(nonatomic,strong) UIWindow *window;
@end

@implementation KelenAppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:[KelenRootController new]];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool { 
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(KelenAppDelegate.class)); 
    }
}
