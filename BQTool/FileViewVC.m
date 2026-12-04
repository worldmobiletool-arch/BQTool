/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
#import "FileViewVC.h"
#import "BQCore.h"

/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
@interface FileViewVC ()
@property (nonatomic, strong) UITextView *textView;
@property (nonatomic, copy) NSString *originalText;
@end

@implementation FileViewVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.displayName;
    self.view.backgroundColor = UIColor.systemBackgroundColor;

    self.textView = [[UITextView alloc] init];
    self.textView.translatesAutoresizingMaskIntoConstraints = NO;
    self.textView.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    self.textView.editable = self.editable;
    [self.view addSubview:self.textView];

    [NSLayoutConstraint activateConstraints:@[
        [self.textView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [self.textView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.textView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.textView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];

    if(self.editable){
        self.navigationItem.rightBarButtonItem =
            [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSave
                                                          target:self
                                                          action:@selector(save)];
    }

    NSString *container = self.container;
    NSString *rel = self.rel;
    dispatch_async(BQWorkQueue(), ^{
        NSString *err = nil;
        NSData *data = BQReadPath(container, rel, &err);
        NSString *text = nil;
        if(data){
            text = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            if(!text){
                NSMutableString *hex = [NSMutableString string];
                const unsigned char *b = data.bytes;
                for(NSUInteger i=0;i<data.length;i++) [hex appendFormat:@"%02x ", b[i]];
                text = [NSString stringWithFormat:@"%@\n%@", BQLocalizedString(@"Binary file"), hex];
            }
        } else {
            text = err ?: BQLocalizedString(@"read failed");
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            self.originalText = text;
            self.textView.text = text;
        });
    });
}

- (void)save {
    NSString *text = self.textView.text;
    if([text isEqualToString:self.originalText]) return;

    NSString *container = self.container;
    NSString *rel = self.rel;
    NSData *data = [text dataUsingEncoding:NSUTF8StringEncoding];
    dispatch_async(BQWorkQueue(), ^{
        NSString *err = nil;
        BOOL ok = BQWritePath(container, rel, data, &err);
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertController *a = [UIAlertController
                alertControllerWithTitle:ok ? BQLocalizedString(@"Saved") : BQLocalizedString(@"Save failed")
                message:ok ? nil : err
                preferredStyle:UIAlertControllerStyleAlert];
            [a addAction:[UIAlertAction actionWithTitle:BQLocalizedString(@"OK")
                                                 style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:a animated:YES completion:nil];
            if(ok) self.originalText = text;
        });
    });
}

@end
/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */