import AppIntents
import XCTest
@testable import RyukSign

final class CertificateExpiryIntentTests: XCTestCase {
    private var calendar: Calendar {
        var result = Calendar(identifier: .gregorian)
        result.timeZone = TimeZone(identifier: "America/New_York")!
        return result
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)))
    }

    func testExpiredAndExactExpiryReturnZero() throws {
        let now = try date(2026, 12, 4, 12)
        XCTAssertEqual(SufoCertificateExpiry.calendarDays(until: now, now: now, calendar: calendar), 0)
        XCTAssertEqual(SufoCertificateExpiry.calendarDays(until: now.addingTimeInterval(-1), now: now, calendar: calendar), 0)
    }

    func testExpiryLaterTodayDoesNotRoundUpToTomorrow() throws {
        XCTAssertEqual(SufoCertificateExpiry.calendarDays(until: try date(2026, 12, 4, 23), now: try date(2026, 12, 4, 1), calendar: calendar), 0)
    }

    func testCrossingMidnightCountsACalendarDay() throws {
        XCTAssertEqual(SufoCertificateExpiry.calendarDays(until: try date(2026, 12, 5, 0, 1), now: try date(2026, 12, 4, 23, 59), calendar: calendar), 1)
    }

    func testDaylightSavingTransitionIsNotAssumedToBeTwentyFourHours() throws {
        let now = try date(2026, 3, 7, 12)
        let expiry = try date(2026, 3, 9, 12)
        XCTAssertEqual(expiry.timeIntervalSince(now), 47 * 3600)
        XCTAssertEqual(SufoCertificateExpiry.calendarDays(until: expiry, now: now, calendar: calendar), 2)
    }

    @MainActor
    func testUnavailableMetadataIsNotReportedAsSuccessfulRenewal() {
        let message = SufoCertificateExpiryError.unavailable.errorDescription ?? ""
        XCTAssertTrue(message.contains("No certificate was created or renewed"))
        XCTAssertFalse(SufoCertificateExpiryIntent.openAppWhenRun)
        // Update checks, pending installs and certificate expiry are all registered.
        XCTAssertEqual(SufoCertificateShortcuts.appShortcuts.count, 3)
    }
}
