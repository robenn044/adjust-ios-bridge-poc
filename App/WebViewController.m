// Minimal hybrid app integrated exactly like adjust/ios_sdk examples/AdjustExample-WebView:
// a WKWebView with AdjustBridge loaded, app content in a bundled HTML page, plus one native
// purchase button that uses the native Adjust API. No SDK modification.
#import "WebViewController.h"
@import AdjustWebBridge;
@import AdjustSdk;

@interface WebViewController ()
@property (nonatomic, strong) AdjustBridge *adjustBridge;
@property (nonatomic, strong) WKWebView *webView;
@end

@implementation WebViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"ShopApp";
    self.navigationItem.rightBarButtonItem =
        [[UIBarButtonItem alloc] initWithTitle:@"Buy Premium"
                                         style:UIBarButtonItemStylePlain
                                        target:self
                                        action:@selector(buyPremium)];
    self.navigationItem.rightBarButtonItem.accessibilityIdentifier = @"buyPremium";

    self.webView = [[WKWebView alloc] initWithFrame:self.view.bounds];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.webView.navigationDelegate = self;
    self.webView.UIDelegate = self;
    [self.view addSubview:self.webView];

    self.adjustBridge = [[AdjustBridge alloc] init];
    [self.adjustBridge loadWKWebViewBridge:self.webView];
    if (@available(iOS 16.4, *)) { [self.webView setInspectable:YES]; }

    NSString *htmlPath = [[NSBundle mainBundle] pathForResource:@"app" ofType:@"html"];
    NSString *html = [NSString stringWithContentsOfFile:htmlPath encoding:NSUTF8StringEncoding error:nil];
    NSString *partner = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"PartnerURL"] ?: @"";
    html = [html stringByReplacingOccurrencesOfString:@"__PARTNER_URL__" withString:partner];
    // Scenario switch for the PoC: simulate a user who opted out of tracking in the app's settings.
    BOOL optOut = [[[NSProcessInfo processInfo] arguments] containsObject:@"-optOut"];
    html = [html stringByReplacingOccurrencesOfString:@"__OPT_OUT__" withString:(optOut ? @"true" : @"false")];
    [self.webView loadHTMLString:html baseURL:[NSURL fileURLWithPath:htmlPath]];
}

// Native in-app purchase tracked through the native SDK API, as a real app would.
- (void)buyPremium {
    ADJEvent *event = [[ADJEvent alloc] initWithEventToken:@"abc123"];
    [event setRevenue:9.99 currency:@"EUR"];
    [event addCallbackParameter:@"user_email" value:@"victim@example.com"];
    [event setTransactionId:@"txn-0001"];
    [Adjust trackEvent:event];
    NSLog(@"[ShopApp] native purchase event tracked");
}

- (void)webView:(WKWebView *)webView runJavaScriptAlertPanelWithMessage:(NSString *)message
initiatedByFrame:(WKFrameInfo *)frame completionHandler:(void (^)(void))completionHandler {
    NSLog(@"[ShopApp] JS alert: %@", message);
    completionHandler();
}
@end
