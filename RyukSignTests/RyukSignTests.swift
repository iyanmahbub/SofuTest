import XCTest
import AltSourceKit
@testable import RyukSign

final class RyukSignTests: XCTestCase {
    func testRepositoryParsing() throws {
        let data = Data(#"{"name":"Fixture","apps":[{"name":"Fixture App","bundleIdentifier":"com.example.fixture","iconURL":"https://example.com/icon.png","version":"1.0","downloadURL":"https://example.com/fixture.ipa"}]}"#.utf8)
        let repository = try JSONDecoder().decode(ASRepository.self, from: data)
        XCTAssertEqual(repository.name, "Fixture")
        XCTAssertEqual(repository.apps.count, 1)
        XCTAssertEqual(repository.apps.first?.name, "Fixture App")
    }

    func testEmptyRepositoryIsRejected() {
        let data = Data(#"{"name":"Empty Fixture","apps":[]}"#.utf8)
        XCTAssertThrowsError(try JSONDecoder().decode(ASRepository.self, from: data))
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
