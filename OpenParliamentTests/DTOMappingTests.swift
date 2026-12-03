//
//  DTOMappingTests.swift
//  OpenParliamentTests
//
//  The wire format the server sends, decoded and mapped onto the models
//  exactly as `ParliamentStore.load()` does.
//

import Foundation
import Testing
@testable import OpenParliament

@MainActor
@Suite("Server payloads")
struct DTOMappingTests {

    private let snapshotJSON = """
    {
      "mps": [{
        "id": "mp-test", "name": "Test Member", "constituency": "Pune", "state": "Maharashtra",
        "party": "National Progressive Party", "partyAbbreviation": "NPP", "house": "lok_sabha",
        "firstElected": 2019, "questionsAsked": 12, "committees": ["Standing Committee on Energy"],
        "attendanceHistory": [{"session": "Budget 2025", "shortLabel": "25B", "attendance": 81.5}],
        "engagements": [{"billID": "bill-test", "role": "co_sponsor"}]
      }],
      "bills": [{
        "id": "bill-test", "title": "Test Bill, 2025", "billNumber": "Bill No. 1 of 2025",
        "house": "rajya_sabha", "ministry": "Ministry of Power", "stage": "committee",
        "summary": "Does a thing.", "keyPoints": ["One", "Two"],
        "stageHistory": [
          {"stage": "introduced", "date": "2025-03-11", "detail": "Introduced."},
          {"stage": "committee", "date": "2025-04-02", "detail": "Referred."}
        ],
        "linkedSchemeIDs": ["scheme-test"]
      }],
      "schemes": [{
        "id": "scheme-test", "name": "Test Scheme", "sector": "Power", "ministry": "Ministry of Power",
        "summary": "Pays for things.",
        "years": [{"label": "FY25", "fullLabel": "2024–25", "allocation": 100, "actual": 75}],
        "cagFinding": null
      }],
      "speeches": [{
        "id": "sp-test", "mpID": "mp-test", "billID": null, "topic": "Zero hour — a matter",
        "date": "2025-02-04", "durationMinutes": 4, "excerpt": "Words."
      }]
    }
    """

    @Test func snapshotMapsOntoModels() throws {
        let snapshot = try JSONDecoder().decode(SnapshotDTO.self, from: Data(snapshotJSON.utf8))

        let mp = try snapshot.mps[0].toModel()
        #expect(mp.party == .nationalProgressive)
        #expect(mp.house == .lokSabha)
        #expect(mp.engagements == [BillEngagement(billID: "bill-test", role: .coSponsor)])
        #expect(mp.attendance == 81.5)

        let bill = try snapshot.bills[0].toModel()
        #expect(bill.house == .rajyaSabha)
        #expect(bill.stage == .committee)
        #expect(bill.stageHistory.map(\.stage) == [.introduced, .committee])
        #expect(bill.introducedOn == Fixture.date(2025, 3, 11))

        let scheme = snapshot.schemes[0].toModel()
        #expect(scheme.cagFinding == nil)
        #expect(scheme.utilisation == 75)

        let speech = try snapshot.speeches[0].toModel()
        #expect(speech.billID == nil)
        #expect(speech.kind == .zeroHour)
        #expect(speech.date == Fixture.date(2025, 2, 4))
    }

    @Test func unknownCodesAreRejected() throws {
        let json = snapshotJSON.replacingOccurrences(of: "\"lok_sabha\"", with: "\"house_of_lords\"")
        let snapshot = try JSONDecoder().decode(SnapshotDTO.self, from: Data(json.utf8))
        #expect(throws: UnknownCodeError.self) { try snapshot.mps[0].toModel() }
    }

    @Test func malformedDatesAreRejected() throws {
        let json = snapshotJSON.replacingOccurrences(of: "\"2025-02-04\"", with: "\"4 Feb 2025\"")
        let snapshot = try JSONDecoder().decode(SnapshotDTO.self, from: Data(json.utf8))
        #expect(throws: UnknownCodeError.self) { try snapshot.speeches[0].toModel() }
    }

    @Test func followerCountsDecodeAsADictionary() throws {
        let counts = try JSONDecoder().decode([String: Int].self, from: Data(#"{"bill-dpdp": 3, "bill-grid": 0}"#.utf8))
        #expect(counts["bill-dpdp"] == 3)
    }
}
