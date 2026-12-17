#import <UIKit/UIKit.h>
#import <Security/Security.h>

static NSString * const ASAccountsKey = @"AS11Accounts";
static NSString * const ASSelectedKey = @"AS11Selected";
static NSString * const ASKeychainService = @"com.accountswitcher.as.credentials";

static NSDictionary *ASLoadAccounts(void) {
    NSDictionary *d = [[NSUserDefaults standardUserDefaults] dictionaryForKey:ASAccountsKey];
    return d ?: @{};
}

static BOOL ASKeychainSave(NSString *accountID, NSString *password) {
    NSData *data = [password dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *query = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: ASKeychainService,
        (__bridge id)kSecAttrAccount: accountID
    };
    SecItemDelete((__bridge CFDictionaryRef)query);
    NSMutableDictionary *item = [query mutableCopy];
    item[(__bridge id)kSecValueData] = data;
    item[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleWhenUnlockedThisDeviceOnly;
    return SecItemAdd((__bridge CFDictionaryRef)item, NULL) == errSecSuccess;
}

static void ASKeychainDelete(NSString *accountID) {
    NSDictionary *q = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: ASKeychainService,
        (__bridge id)kSecAttrAccount: accountID
    };
    SecItemDelete((__bridge CFDictionaryRef)q);
}

@interface ASPanel : UIViewController <UITableViewDataSource, UITableViewDelegate>
@end

@implementation ASPanel {
    UITableView *_table;
    NSArray<NSString *> *_ids;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithWhite:0.055 alpha:0.98];
    self.view.layer.cornerRadius = 20;
    self.view.clipsToBounds = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, 260, 34)];
    title.text = @"AS  ACCOUNT SWITCHER";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont systemFontOfSize:16 weight:UIFontWeightHeavy];
    [self.view addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(270, 8, 36, 36);
    [close setTitle:@"×" forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont boldSystemFontOfSize:27];
    [close addTarget:self action:@selector(closePanel) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:close];

    UILabel *subtitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 42, 280, 20)];
    subtitle.text = @"Saved profiles for this app";
    subtitle.textColor = [UIColor colorWithWhite:0.68 alpha:1];
    subtitle.font = [UIFont systemFontOfSize:12];
    [self.view addSubview:subtitle];

    _table = [[UITableView alloc] initWithFrame:CGRectMake(6, 68, 308, 222) style:UITableViewStyleInsetGrouped];
    _table.backgroundColor = UIColor.clearColor;
    _table.dataSource = self;
    _table.delegate = self;
    _table.rowHeight = 58;
    [self.view addSubview:_table];

    UIButton *add = [UIButton buttonWithType:UIButtonTypeSystem];
    add.frame = CGRectMake(12, 296, 296, 40);
    [add setTitle:@"+  ADD ACCOUNT" forState:UIControlStateNormal];
    [add setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    add.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    add.backgroundColor = [UIColor colorWithRed:0.27 green:0.12 blue:0.72 alpha:1];
    add.layer.cornerRadius = 11;
    [add addTarget:self action:@selector(addAccount) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:add];

    [self reloadAccounts];
}

- (void)reloadAccounts {
    _ids = [ASLoadAccounts() allKeys];
    _ids = [_ids sortedArrayUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
        NSString *la = ASLoadAccounts()[a][@"label"] ?: @"";
        NSString *lb = ASLoadAccounts()[b][@"label"] ?: @"";
        return [la localizedCaseInsensitiveCompare:lb];
    }];
    [_table reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _ids.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AS11Cell"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"AS11Cell"];
    NSString *aid = _ids[indexPath.row];
    NSDictionary *entry = ASLoadAccounts()[aid];
    NSString *selected = [[NSUserDefaults standardUserDefaults] stringForKey:ASSelectedKey];
    BOOL isSelected = [selected isEqualToString:aid];
    cell.textLabel.text = [NSString stringWithFormat:@"%@%@", isSelected ? @"★  " : @"   ", entry[@"label"] ?: @"Account"];
    cell.detailTextLabel.text = entry[@"username"] ?: @"";
    cell.textLabel.textColor = UIColor.whiteColor;
    cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.68 alpha:1];
    cell.backgroundColor = [UIColor colorWithWhite:0.14 alpha:1];
    cell.accessoryType = isSelected ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    cell.tintColor = [UIColor colorWithRed:0.2 green:0.85 blue:1 alpha:1];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *aid = _ids[indexPath.row];
    [[NSUserDefaults standardUserDefaults] setObject:aid forKey:ASSelectedKey];
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [self reloadAccounts];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Profile selected"
        message:@"The selected profile is saved. Signing out and signing in still requires an app-specific integration; this generic build does not alter the app's login session."
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)style
 forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (style != UITableViewCellEditingStyleDelete) return;
    NSString *aid = _ids[indexPath.row];
    NSMutableDictionary *accounts = [ASLoadAccounts() mutableCopy];
    [accounts removeObjectForKey:aid];
    [[NSUserDefaults standardUserDefaults] setObject:accounts forKey:ASAccountsKey];
    ASKeychainDelete(aid);
    if ([[NSUserDefaults standardUserDefaults] stringForKey:ASSelectedKey] &&
        [[[NSUserDefaults standardUserDefaults] stringForKey:ASSelectedKey] isEqualToString:aid]) {
        [[NSUserDefaults standardUserDefaults] removeObjectForKey:ASSelectedKey];
    }
    [self reloadAccounts];
}

- (void)addAccount {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Add account"
        message:@"Password is stored in iOS Keychain on this device."
        preferredStyle:UIAlertControllerStyleAlert];
    [a addTextFieldWithConfigurationHandler:^(UITextField *f){ f.placeholder = @"Account label"; }];
    [a addTextFieldWithConfigurationHandler:^(UITextField *f){ f.placeholder = @"Username / email"; f.autocapitalizationType = UITextAutocapitalizationTypeNone; }];
    [a addTextFieldWithConfigurationHandler:^(UITextField *f){ f.placeholder = @"Password"; f.secureTextEntry = YES; }];
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
        NSString *label = [a.textFields[0].text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        NSString *username = [a.textFields[1].text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        NSString *password = a.textFields[2].text ?: @"";
        if (!label.length || !username.length || !password.length) {
            UIAlertController *err = [UIAlertController alertControllerWithTitle:@"Missing information"
                message:@"Enter a label, username and password." preferredStyle:UIAlertControllerStyleAlert];
            [err addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:err animated:YES completion:nil];
            return;
        }
        NSString *aid = NSUUID.UUID.UUIDString;
        if (!ASKeychainSave(aid, password)) {
            UIAlertController *err = [UIAlertController alertControllerWithTitle:@"Keychain error"
                message:@"Could not securely save the password." preferredStyle:UIAlertControllerStyleAlert];
            [err addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:err animated:YES completion:nil];
            return;
        }
        NSMutableDictionary *accounts = [ASLoadAccounts() mutableCopy];
        accounts[aid] = @{@"label":label, @"username":username};
        [[NSUserDefaults standardUserDefaults] setObject:accounts forKey:ASAccountsKey];
        [self reloadAccounts];
    }]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)closePanel { [self dismissViewControllerAnimated:YES completion:nil]; }
@end

@interface ASFloatingButton : UIButton
@end

@implementation ASFloatingButton
- (instancetype)init {
    self = [super initWithFrame:CGRectMake(0, 190, 56, 56)];
    if (self) {
        self.backgroundColor = [UIColor colorWithRed:0.13 green:0.055 blue:0.36 alpha:0.92];
        self.layer.cornerRadius = 28;
        self.layer.borderWidth = 2;
        self.layer.borderColor = [UIColor colorWithRed:0.18 green:0.82 blue:1 alpha:1].CGColor;
        self.layer.shadowColor = [UIColor systemPurpleColor].CGColor;
        self.layer.shadowOpacity = 0.9;
        self.layer.shadowRadius = 10;
        [self setTitle:@"AS" forState:UIControlStateNormal];
        self.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBlack];
        [self setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [self addTarget:self action:@selector(openPanel) forControlEvents:UIControlEventTouchUpInside];
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)];
        [self addGestureRecognizer:pan];
    }
    return self;
}
- (void)drag:(UIPanGestureRecognizer *)g {
    UIView *v = self.superview;
    CGPoint t = [g translationInView:v];
    self.center = CGPointMake(self.center.x + t.x, self.center.y + t.y);
    [g setTranslation:CGPointZero inView:v];
    CGFloat x = MIN(MAX(self.center.x, 28), v.bounds.size.width - 28);
    CGFloat y = MIN(MAX(self.center.y, 60), v.bounds.size.height - 60);
    self.center = CGPointMake(x, y);
}
- (void)openPanel {
    UIWindow *w = self.window;
    UIViewController *top = w.rootViewController;
    while (top.presentedViewController) top = top.presentedViewController;
    ASPanel *panel = [ASPanel new];
    panel.modalPresentationStyle = UIModalPresentationFormSheet;
    panel.preferredContentSize = CGSizeMake(320, 344);
    [top presentViewController:panel animated:YES completion:nil];
}
@end

%ctor {
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;
            for (UIWindow *w in ((UIWindowScene *)scene).windows) {
                if (!w.isKeyWindow) continue;
                if ([w viewWithTag:91827311]) continue;
                ASFloatingButton *button = [ASFloatingButton new];
                button.tag = 91827311;
                [w addSubview:button];
                break;
            }
        }
    });
}
