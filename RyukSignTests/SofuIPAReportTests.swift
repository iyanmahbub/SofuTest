import XCTest
@testable import RyukSign

final class SofuIPAReportTests: XCTestCase {
    func testTruncatedHeaderIsUnknown() {
        XCTAssertTrue(SofuIPAReportEngine.headerArchitecture(Data([0xcf])).hasPrefix("Unknown"))
    }
    func testArm64ThinHeader() {
        let bytes: [UInt8] = [0xcf, 0xfa, 0xed, 0xfe, 0x0c, 0, 0, 1]
        XCTAssertTrue(SofuIPAReportEngine.headerArchitecture(Data(bytes)).hasPrefix("arm64 declared"))
    }
    func testMalformedUniversalCount() {
        let bytes: [UInt8] = [0xca, 0xfe, 0xba, 0xbe, 0xff, 0xff, 0xff, 0xff]
        XCTAssertTrue(SofuIPAReportEngine.headerArchitecture(Data(bytes)).contains("malformed"))
    }
}
