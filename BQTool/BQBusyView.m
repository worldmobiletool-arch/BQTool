/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */
#import "BQBusyView.h"

@interface BQBusyView ()
@property (nonatomic, strong) UIActivityIndicatorView *spinner;
@property (nonatomic, strong) UILabel *label;
@end

@implementation BQBusyView

+ (instancetype)showInView:(UIView *)view text:(NSString *)text {
    BQBusyView *v = [[BQBusyView alloc] initWithFrame:view.bounds];
    v.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    v.backgroundColor = [UIColor colorWithWhite:0 alpha:0.4];

    v.spinner = [[UIActivityIndicatorView alloc]
                 initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    v.spinner.translatesAutoresizingMaskIntoConstraints = NO;
    [v.spinner startAnimating];
    [v addSubview:v.spinner];

    v.label = [[UILabel alloc] init];
    v.label.text = text;
    v.label.textColor = UIColor.whiteColor;
    v.label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    v.label.translatesAutoresizingMaskIntoConstraints = NO;
    [v addSubview:v.label];

    [NSLayoutConstraint activateConstraints:@[
        [v.spinner.centerXAnchor constraintEqualToAnchor:v.centerXAnchor],
        [v.spinner.centerYAnchor constraintEqualToAnchor:v.centerYAnchor constant:-20],
        [v.label.centerXAnchor constraintEqualToAnchor:v.centerXAnchor],
        [v.label.topAnchor constraintEqualToAnchor:v.spinner.bottomAnchor constant:12]
    ]];

    [view addSubview:v];
    return v;
}

- (void)hide {
    [UIView animateWithDuration:0.2 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished){
        [self removeFromSuperview];
    }];
}

@end
/* ============================================================
 * iDevicePro TEAM
 * DEVELOPER: SHERZOD99
 * ============================================================ */