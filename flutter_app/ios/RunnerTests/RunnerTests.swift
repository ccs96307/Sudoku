import UIKit
import XCTest

final class RunnerTests: XCTestCase {
  func testPortraitGame() throws {
    let info = try XCTUnwrap(Bundle.main.infoDictionary)
    for key in ["UISupportedInterfaceOrientations", "UISupportedInterfaceOrientations~ipad"] {
      XCTAssertEqual(info[key] as? [String], ["UIInterfaceOrientationPortrait"])
    }
    XCTAssertEqual(info["UIRequiresFullScreen"] as? Bool, true)
  }

  func testPhotoPermissions() throws {
    for key in ["NSCameraUsageDescription", "NSPhotoLibraryUsageDescription"] {
      let text = try XCTUnwrap(Bundle.main.object(forInfoDictionaryKey: key) as? String)
      XCTAssertFalse(text.isEmpty)
    }
    XCTAssertNil(Bundle.main.object(forInfoDictionaryKey: "NSMicrophoneUsageDescription"))
  }
}
