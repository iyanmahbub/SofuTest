import XCTest
import AltSourceKit
@testable import RyukSign

final class RyukSignTests: XCTestCase {
    func testRepositoryParsing() throws {
        let data = Data(#"{"name":"Fixture","apps":[]}"#.utf8)
        let repository = try JSONDecoder().decode(ASRepository.self, from: data)
        XCTAssertEqual(repository.name, "Fixture")
        XCTAssertTrue(repository.apps.isEmpty)
    }

    func testRepositoryDeobfuscation() {
        let url = "https://example.com/apps.json"
        let encoded = Data(url.utf8).base64EncodedString()
        XCTAssertEqual(ASDeobfuscator.decode(with: encoded), [url])
        XCTAssertEqual(ASDeobfuscator.decode(with: "  \n"), [])
        let joined = Data((url + "[K$]https://example.org/apps.json").utf8).base64EncodedString()
        XCTAssertEqual(ASDeobfuscator.decode(with: joined).count, 2)
    }
}
