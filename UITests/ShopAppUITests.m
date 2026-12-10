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
    sleep(10); // allow the native event package to be sent
}

- (void)testUserFlow {
    [self runFlowWithArgs:@[]];
}

- (void)testOptedOutUserFlow {
    [self runFlowWithArgs:@[@"-optOut"]];
}
@end
