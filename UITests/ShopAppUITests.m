#import <XCTest/XCTest.h>

// Drives the realistic user flow: open app -> tap a link on the app's own page ->
// (attacker page runs) -> later make a native purchase.
@interface ShopAppUITests : XCTestCase
@end

@implementation ShopAppUITests

- (void)runFlowWithArgs:(NSArray<NSString *> *)args {
    XCUIApplication *app = [[XCUIApplication alloc] init];
    app.launchArguments = args;
    [app launch];
    sleep(6); // let the app page initialise the SDK

    XCUIElement *link = app.webViews.links[@"Read our partner's blog"];
    XCTAssertTrue([link waitForExistenceWithTimeout:20]);
    [link tap];
    XCTAssertTrue([app.staticTexts[@"Partner blog (third-party origin)"] waitForExistenceWithTimeout:20],
                  @"third-party page did not load");
    sleep(15); // attacker page runs; SDK re-initialises; session response may open a URL

    [app activate]; // come back if the SDK opened Safari
    sleep(3);
    XCUIElement *buy = app.navigationBars.buttons[@"buyPremium"];
    XCTAssertTrue([buy waitForExistenceWithTimeout:10]);
    [buy tap];
    sleep(8); // allow the native event package to be sent

    XCUIElement *restore = app.navigationBars.buttons[@"restorePurchase"];
    [restore tap];
    sleep(10); // native purchase verification round trip
}

- (void)testUserFlow {
    [self runFlowWithArgs:@[]];
}

- (void)testAttackThenRelaunch {
    [self runFlowWithArgs:@[]];
    XCUIApplication *app = [[XCUIApplication alloc] init];
    [app terminate];
    sleep(2);
    [app launch];          // fresh process: the in-memory test override is gone
    sleep(10);
    [app.navigationBars.buttons[@"buyPremium"] tap];
    sleep(15);             // does the native event still reach the attacker?
}

- (void)testOptedOutUserFlow {
    [self runFlowWithArgs:@[@"-optOut"]];
}
@end
