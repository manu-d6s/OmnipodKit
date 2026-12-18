//
//  O5G7IdentityTests.swift
//  OmniTests
//

import XCTest
@testable import OmnipodKit

final class O5G7IdentityTests: XCTestCase {
    func testIdentityRequestLayout() throws {
        let request = try O5G7Identity.identityRequest(pairingCode: "1234", serialNumber: "123456789012")
        XCTAssertEqual(request.count, 26)
        XCTAssertEqual(request.hexadecimalString, "5345342e313d00120231323334033132333435363738393031 32".replacingOccurrences(of: " ", with: ""))
    }

    func testBatchRequestIsTheEnableThenTheIdentity() throws {
        let batch = try O5G7Identity.batchRequest(pairingCode: "1234", serialNumber: "123456789012")
        let identity = try O5G7Identity.identityRequest(pairingCode: "1234", serialNumber: "123456789012")
        XCTAssertEqual(batch, O5EarlyControlEnable.enableRequest + Data([0x2c]) + identity)
    }

    func testBatchResultsSplitsTheTwoCodes() throws {
        let results = try O5G7Identity.batchResults(Data("0,ES4.1=-18".utf8))
        XCTAssertEqual(String(decoding: results.enable, as: UTF8.self), "0")
        XCTAssertEqual(String(decoding: results.identity, as: UTF8.self), "-18")
    }

    func testInvalidIdentityIsRefused() {
        XCTAssertThrowsError(try O5G7Identity.identityRequest(pairingCode: "123", serialNumber: "123456789012"))
        XCTAssertThrowsError(try O5G7Identity.identityRequest(pairingCode: "1234", serialNumber: "12345678901a"))
    }
}
