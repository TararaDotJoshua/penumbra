#import "ProbeViewController.h"
#import "probe_log.h"
#import "kexploit/terminus_bridge.h"
#include <stdlib.h>
#include <string.h>

@interface ProbeViewController ()
@property (nonatomic, strong) UITextView *textView;
@property (nonatomic, strong) UIButton *runButton;
@property (nonatomic, strong) UIButton *uatButton;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, assign) BOOL autoRan;
@end

@implementation ProbeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    probe_log_init();
    self.view.backgroundColor = UIColor.systemBackgroundColor;

    UILabel *title = [UILabel new];
    title.text = @"Umbra Probing";
    title.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    title.textAlignment = NSTextAlignmentCenter;

    UILabel *subtitle = [UILabel new];
    subtitle.text = @"iPhone 16 / iOS 27.0.1 read-only SPTM probe. No SPTM bypass. Do not update past 27.2.1.";
    subtitle.font = [UIFont preferredFontForTextStyle:UIFontTextStyleFootnote];
    subtitle.textColor = UIColor.secondaryLabelColor;
    subtitle.textAlignment = NSTextAlignmentCenter;
    subtitle.numberOfLines = 0;

    self.statusLabel = [UILabel new];
    self.statusLabel.text = @"Idle. Probe is read-only; a SPTM violation panics and reboots the phone.";
    self.statusLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
    self.statusLabel.textColor = UIColor.secondaryLabelColor;
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 0;

    self.runButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.runButton setTitle:@"Run SPTM probe" forState:UIControlStateNormal];
    self.runButton.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    [self.runButton addTarget:self action:@selector(runProbe) forControlEvents:UIControlEventTouchUpInside];

    self.uatButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.uatButton setTitle:@"Run UAT recon (read-only)" forState:UIControlStateNormal];
    self.uatButton.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    [self.uatButton addTarget:self action:@selector(runUATRecon) forControlEvents:UIControlEventTouchUpInside];

    self.textView = [UITextView new];
    self.textView.editable = NO;
    self.textView.selectable = YES;
    self.textView.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
    self.textView.backgroundColor = UIColor.secondarySystemBackgroundColor;
    self.textView.layer.cornerRadius = 10;
    self.textView.layer.masksToBounds = YES;
    self.textView.textContainerInset = UIEdgeInsetsMake(10, 8, 10, 8);
    self.textView.text = probe_log_snapshot();

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[
        title, subtitle, self.runButton, self.uatButton, self.statusLabel, self.textView
    ]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 10;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:stack];

    UILayoutGuide *guide = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:guide.topAnchor constant:16],
        [stack.leadingAnchor constraintEqualToAnchor:guide.leadingAnchor constant:16],
        [stack.trailingAnchor constraintEqualToAnchor:guide.trailingAnchor constant:-16],
        [stack.bottomAnchor constraintEqualToAnchor:guide.bottomAnchor constant:-12],
        [self.runButton.heightAnchor constraintEqualToConstant:44],
        [self.uatButton.heightAnchor constraintEqualToConstant:44],
    ]];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(logChanged:)
                                                 name:ProbeLogDidChangeNotification
                                               object:nil];
    if ([probe_log_file_path() length]) {
        log_user("[Probing] log file: %s\n", probe_log_file_path().UTF8String);
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (!self.autoRan) {
        self.autoRan = YES;
        const char *autoRun = getenv("UMBRA_AUTORUN");
        if (autoRun && strcmp(autoRun, "uat") == 0) {
            [self runUATRecon];
        } else if (autoRun && strcmp(autoRun, "sptm") == 0) {
            [self runProbe];
        }
    }
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)logChanged:(NSNotification *)note {
    self.textView.text = probe_log_snapshot();
    if (self.textView.text.length > 0) {
        NSRange end = NSMakeRange(self.textView.text.length - 1, 1);
        [self.textView scrollRangeToVisible:end];
    }
}

- (void)runProbe {
    if (self.running) return;
    self.running = YES;
    self.runButton.enabled = NO;
    self.uatButton.enabled = NO;
    self.statusLabel.text = @"Running SPTM probe… do not lock the screen or leave the app.";
    [UIApplication sharedApplication].idleTimerDisabled = YES;

    log_user("\n=== Umbra Probing: probe started ===\n");
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        int rc = terminus_bridge_run();
        log_user("=== Umbra Probing: probe finished rc=%d ===\n", rc);
        dispatch_async(dispatch_get_main_queue(), ^{
            self.running = NO;
            self.runButton.enabled = YES;
            self.uatButton.enabled = YES;
            self.statusLabel.text = [NSString stringWithFormat:@"SPTM probe finished (rc=%d). Log saved as probe.log in Documents.", rc];
            [UIApplication sharedApplication].idleTimerDisabled = NO;
        });
    });
}

- (void)runUATRecon {
    if (self.running) return;
    self.running = YES;
    self.runButton.enabled = NO;
    self.uatButton.enabled = NO;
    self.statusLabel.text = @"Running read-only UAT recon… do not lock the screen.";
    [UIApplication sharedApplication].idleTimerDisabled = YES;

    log_user("\n=== Umbra Probing: UAT recon started ===\n");
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        int rc = terminus_bridge_start();
        if (rc == 0) rc = terminus_run_uat_recon();
        log_user("=== Umbra Probing: UAT recon finished rc=%d ===\n", rc);
        dispatch_async(dispatch_get_main_queue(), ^{
            self.running = NO;
            self.runButton.enabled = YES;
            self.uatButton.enabled = YES;
            self.statusLabel.text = [NSString stringWithFormat:@"UAT recon finished (rc=%d). Reopen and tap again for next stage if needed.", rc];
            [UIApplication sharedApplication].idleTimerDisabled = NO;
            if (getenv("UMBRA_AUTORUN")) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    exit(0);
                });
            }
        });
    });
}

@end
