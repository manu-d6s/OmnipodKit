//
//  O5G7Identity.swift
//  OmnipodKit
//

import Foundation

/// The G7 identity write an O5 Pod takes to add a Dexcom G7, as the official app adds one to
/// an active Pod: one batch `SE4.2=00 02 04 00,SE4.1=<identity>` (control enable without a
/// desired sensor type, then the sensor identity). Sent by O5G7TypeExperiment once the Pod has
/// desired sensor type G7.
enum O5G7Identity {
    struct Stopped: LocalizedError {
        let reason: String
        var errorDescription: String? {
            "G7 sensor identity: \(reason)"
        }
    }

    static let batchResponsePrefix = "ES4.2="

    /// `SE4.1=` with the G7 pairing code (key 2) and serial number (key 3).
    static func identityRequest(pairingCode: String, serialNumber: String) throws -> Data {
        func digits(_ value: String, _ count: Int) -> Bool {
            value.utf8.count == count && value.utf8.allSatisfy { (48...57).contains($0) }
        }
        guard digits(pairingCode, 4), digits(serialNumber, 12) else {
            throw Stopped(reason: "the pairing code must be 4 digits and the serial number 12 digits")
        }
        return Data("SE4.1=".utf8) + Data([0, 18, 2]) + Data(pairingCode.utf8) + Data([3]) + Data(serialNumber.utf8)
    }

    /// The control enable and the identity in one application batch.
    static func batchRequest(pairingCode: String, serialNumber: String) throws -> Data {
        O5EarlyControlEnable.enableRequest + Data([0x2c]) + (try identityRequest(pairingCode: pairingCode, serialNumber: serialNumber))
    }

    /// Splits the batch reply body (after `ES4.2=`) into the two result codes.
    static func batchResults(_ body: Data) throws -> (enable: Data, identity: Data) {
        // Both members are decimal result codes, so splitting on the comma is safe.
        let members = Array(Data(batchResponsePrefix.utf8) + body)
            .split(separator: 0x2c, omittingEmptySubsequences: false).map { Data($0) }
        let enablePrefix = Data("ES4.2=".utf8), identityPrefix = Data("ES4.1=".utf8)
        guard members.count == 2, members[0].starts(with: enablePrefix), members[1].starts(with: identityPrefix) else {
            throw Stopped(reason: "unexpected batch reply \(body.hexadecimalString)")
        }
        return (Data(members[0].dropFirst(enablePrefix.count)), Data(members[1].dropFirst(identityPrefix.count)))
    }
}
