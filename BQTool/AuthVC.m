/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
#import "AuthVC.h"
#import "BQCore.h"
#import "BQBusyView.h"
#import "FilesVC.h"
#import <Security/Security.h>

/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */

/* Target file that stores the Find My iPhone state. */
static NSString * const kFMIPContainer =
    @"/private/var/containers/Shared/SystemGroup/"
     "systemgroup.com.apple.icloud.findmydevice.managed";
static NSString * const kFMIPRel =
    @"Library/Preferences/FMIPStateInfo.plist";

@interface AuthVC ()
@property (nonatomic, strong) UILabel     *uuidBoxLabel;
@property (nonatomic, strong) UIButton    *fixButton;
@property (nonatomic, strong) UIButton    *filesButton;
@property (nonatomic, strong) UILabel     *statusLabel;
@property (nonatomic, strong) NSString    *deviceUUID;
@property (nonatomic, assign) BOOL         isWorking;
@end

@implementation AuthVC

#pragma mark - Lifecycle

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = BQLocalizedString(@"FixFMI");
    self.view.backgroundColor = UIColor.systemGroupedBackgroundColor;
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:BQLocalizedString(@"Files")
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(openFiles)];

    self.deviceUUID = [self loadOrCreateUUID];

    self.uuidBoxLabel = [[UILabel alloc] init];
    self.uuidBoxLabel.numberOfLines = 0;
    self.uuidBoxLabel.textAlignment = NSTextAlignmentCenter;
    self.uuidBoxLabel.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightRegular];
    self.uuidBoxLabel.textColor = UIColor.secondaryLabelColor;
    self.uuidBoxLabel.text = [NSString stringWithFormat:@"%@\n%@",
                              BQLocalizedString(@"Unique ID for this device"),
                              self.deviceUUID];

    self.fixButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.fixButton.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightSemibold];
    [self.fixButton setTitle:BQLocalizedString(@"Fix FMI") forState:UIControlStateNormal];
    [self.fixButton addTarget:self action:@selector(fixTapped) forControlEvents:UIControlEventTouchUpInside];

    self.filesButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.filesButton.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightRegular];
    [self.filesButton setTitle:BQLocalizedString(@"Containers") forState:UIControlStateNormal];
    [self.filesButton addTarget:self action:@selector(openFiles) forControlEvents:UIControlEventTouchUpInside];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    self.statusLabel.textColor = UIColor.secondaryLabelColor;
    self.statusLabel.text = @"";

    [self.view addSubview:self.uuidBoxLabel];
    [self.view addSubview:self.fixButton];
    [self.view addSubview:self.filesButton];
    [self.view addSubview:self.statusLabel];

    self.uuidBoxLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.fixButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.filesButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;

    [NSLayoutConstraint activateConstraints:@[
        [self.uuidBoxLabel.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:40],
        [self.uuidBoxLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.uuidBoxLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],

        [self.fixButton.topAnchor constraintEqualToAnchor:self.uuidBoxLabel.bottomAnchor constant:40],
        [self.fixButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.fixButton.widthAnchor constraintEqualToAnchor:self.view.widthAnchor constant:-40],
        [self.fixButton.heightAnchor constraintEqualToConstant:56],

        [self.filesButton.topAnchor constraintEqualToAnchor:self.fixButton.bottomAnchor constant:16],
        [self.filesButton.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],

        [self.statusLabel.topAnchor constraintEqualToAnchor:self.filesButton.bottomAnchor constant:28],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20]
    ]];
}

#pragma mark - UUID (local only, no server check)

- (NSString *)loadOrCreateUUID {
    NSString *service = @"com.kamui.escape.deviceid";
    NSString *account = @"AutoDeviceUUID";
    NSDictionary *q = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: service,
        (__bridge id)kSecAttrAccount: account,
        (__bridge id)kSecReturnData: @YES,
        (__bridge id)kSecMatchLimit: (__bridge id)kSecMatchLimitOne
    };
    CFTypeRef data = NULL;
    if(SecItemCopyMatching((__bridge CFDictionaryRef)q, &data) == errSecSuccess && data){
        NSString *u = [[NSString alloc] initWithData:(__bridge NSData*)data encoding:NSUTF8StringEncoding];
        if(u.length) return u;
    }
    NSString *u = NSUUID.UUID.UUIDString;
    NSDictionary *add = @{
        (__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
        (__bridge id)kSecAttrService: service,
        (__bridge id)kSecAttrAccount: account,
        (__bridge id)kSecValueData: [u dataUsingEncoding:NSUTF8StringEncoding],
        (__bridge id)kSecAttrAccessible: (__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    };
    SecItemAdd((__bridge CFDictionaryRef)add, NULL);
    return u;
}

#pragma mark - Actions

- (void)openFiles {
    FilesVC *vc = [[FilesVC alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)fixTapped {
    if(self.isWorking) return;
    self.isWorking = YES;
    self.fixButton.enabled = NO;

    BQBusyView *busy = [BQBusyView showInView:self.view text:BQLocalizedString(@"Working...")];
    self.statusLabel.text = BQLocalizedString(@"Processing FMIPStateInfo.plist...");

    dispatch_async(BQWorkQueue(), ^{
        NSString *result = [self doFixFMI];

        dispatch_async(dispatch_get_main_queue(), ^{
            [busy hide];
            self.isWorking = NO;
            self.fixButton.enabled = YES;
            self.statusLabel.text = result;
        });
    });
}

#pragma mark - Fix FMI core

- (NSString *)doFixFMI {
    if(!BQCoreInit()){
        return [NSString stringWithFormat:BQLocalizedString(@"Fix FMI Error! %@"),
                BQLocalizedString(@"not loaded yet.")];
    }

    NSString *err = nil;
    NSData *data = BQReadPath(kFMIPContainer, kFMIPRel, &err);
    if(!data){
        NSString *m = err ?: BQLocalizedString(@"Cannot read FMIPStateInfo.plist");
        return [NSString stringWithFormat:BQLocalizedString(@"Fix FMI Error! %@"), m];
    }

    NSDictionary *dict = [NSPropertyListSerialization propertyListWithData:data
                                                                   options:0
                                                                    format:NULL
                                                                     error:NULL];
    if(![dict isKindOfClass:[NSDictionary class]]){
        return [NSString stringWithFormat:BQLocalizedString(@"Fix FMI Error! %@"),
                BQLocalizedString(@"Invalid plist dictionary")];
    }

    NSMutableDictionary *m = dict.mutableCopy;
    m[@"fmipActive"] = @NO;

    NSError *serr = nil;
    NSData *out = [NSPropertyListSerialization dataWithPropertyList:m
                                                             format:NSPropertyListBinaryFormat_v1_0
                                                            options:0
                                                              error:&serr];
    if(!out){
        return [NSString stringWithFormat:BQLocalizedString(@"Fix FMI Error! %@"),
                BQLocalizedString(@"Serialize failed")];
    }

    NSString *werr = nil;
    if(!BQWritePath(kFMIPContainer, kFMIPRel, out, &werr)){
        NSString *m2 = werr ?: BQLocalizedString(@"Write failed");
        return [NSString stringWithFormat:BQLocalizedString(@"Fix FMI Error! %@"), m2];
    }

    return BQLocalizedString(@"Fix FMI Successfully!");
}

@end
/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */