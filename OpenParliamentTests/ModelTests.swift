//
//  ModelTests.swift
//  OpenParliamentTests
//
//  Derived values on the models, the formatting helpers and the server
//  address parser.
//

import Foundation
import Testing
@testable import OpenParliament

@MainActor
@Suite("Models and formatting")
struct ModelTests {

    private func speech(topic: String, billID: String? = nil) -> Speech {
        Speech(id: "t", mpID: "mp-test", billID: billID, topic: topic,
               date: Fixture.date(2025, 1, 1), durationMinutes: 3, excerpt: "Excerpt")
    }

    // MARK: - Speech

    @Test func speechKindIsReadFromTheTopic() {
        let cases: [(topic: String, kind: SpeechKind, headline: String)] = [
            ("Zero hour — hospital tariff disclosure", .zeroHour, "Hospital tariff disclosure"),
            ("Calling attention — coal transport levies", .callingAttention, "Coal transport levies"),
            ("Special mention — border road funding", .specialMention, "Border road funding"),
            ("Motion of thanks — digital literacy outlays", .motionOfThanks, "Digital literacy outlays"),
            ("Maiden speech — coastal erosion in Goa", .maidenSpeech, "Coastal erosion in Goa"),
            ("Question hour — flood embankments on the Kosi", .questionHour, "Flood embankments on the Kosi"),
            ("Something unusual", .other, "Something unusual")
        ]
        for item in cases {
            let speech = speech(topic: item.topic)
            #expect(speech.kind == item.kind, "\(item.topic)")
            #expect(speech.headline == item.headline, "\(item.topic)")
        }
    }

    @Test func billSpeechesAreDebatesWhateverTheTopic() {
        let speech = speech(topic: "Introduction — why staffing comes first", billID: "bill-health")
        #expect(speech.kind == .billDebate)
        #expect(speech.headline == "Introduction — why staffing comes first")
    }

    // MARK: - Members

    @Test func rajyaSabhaMembersRepresentAState() throws {
        let menon = try #require(SampleData.mps.first { $0.id == "mp-menon" })
        #expect(menon.constituencyLine == "Represents Kerala")
        let raghavan = try #require(SampleData.mps.first { $0.id == "mp-raghavan" })
        #expect(raghavan.constituencyLine == "Thiruvananthapuram, Kerala")
    }

    @Test func memberDerivedValues() throws {
        let mp = try #require(SampleData.mps.first { $0.id == "mp-bhattacharya" })
        #expect(mp.initials == "MB")
        #expect(mp.roles(onBill: "bill-water") == [.committeeMember, .debated])
        #expect(mp.engagedBillIDs.count == Set(mp.engagements.map(\.billID)).count)
        let mean = mp.attendanceHistory.map(\.attendance).reduce(0, +) / Double(mp.attendanceHistory.count)
        #expect(abs(mp.attendance - mean) < 0.0001)
        #expect(mp.attendanceTrend == mp.attendanceHistory.last!.attendance - mp.attendanceHistory.first!.attendance)
    }

    @Test func lateJoinersHaveShorterHistories() throws {
        let naik = try #require(SampleData.mps.first { $0.id == "mp-naik" })
        #expect(naik.attendanceHistory.count == 5)
        #expect(naik.firstSession?.session == "Monsoon 2024")
        #expect(naik.latestSession?.session == "Winter 2025")
    }

    @Test func initialsSkipNonLetters() {
        let mp = MP(id: "x", name: "Mahendra Singh Rathore", constituency: "Rajasthan", state: "Rajasthan",
                    party: .independent, house: .rajyaSabha, firstElected: 2020, committees: [],
                    questionsAsked: 0, attendanceHistory: [], engagements: [])
        #expect(mp.initials == "MR")
        #expect(mp.attendance == 0)
        #expect(mp.attendanceTrend == 0)
    }

    // MARK: - Committees

    @Test func committeeKindsAndShortNames() {
        #expect(Committee(name: "Public Accounts Committee").kind == .financial)
        #expect(Committee(name: "Committee on Estimates").kind == .financial)
        #expect(Committee(name: "Committee on Petitions").kind == .other)
        let standing = Committee(name: "Standing Committee on Coal, Mines & Steel")
        #expect(standing.kind == .departmental)
        #expect(standing.shortName == "Coal, Mines & Steel")
    }

    // MARK: - Bills and schemes

    @Test func billMatchingCoversSummaryAndKeyPoints() throws {
        let bill = try #require(SampleData.bills.first { $0.id == "bill-gig" })
        #expect(bill.matches("delivery riders"))
        #expect(bill.matches("deactivated"))
        #expect(bill.matches("Labour"))
        #expect(!bill.matches("zzz"))
        #expect(bill.committeeReferral?.stage == .committee)
        #expect(bill.shareText.contains(bill.title))
    }

    @Test func fiscalYearBuilderLabels() {
        let year = Fixture.year(2025, 100, 80)
        #expect(year.label == "FY25")
        #expect(year.fullLabel == "2024–25")
        #expect(year.utilisation == 80)
        #expect(Fixture.year(2010, 1, 1).fullLabel == "2009–10")
    }

    @Test func schemeTotals() throws {
        let scheme = try #require(SampleData.schemes.first { $0.id == "scheme-gig" })
        #expect(scheme.years.count == 2)
        #expect(scheme.yearsCaption == "2 years")
        #expect(scheme.periodLine == "2024–25 to 2025–26")
        #expect(scheme.unspent == scheme.totalAllocation - scheme.totalActual)
        #expect(scheme.spendPoints.count == scheme.years.count * 2)
    }

    @Test func utilisationCanExceedAllocation() throws {
        let scheme = try #require(SampleData.schemes.first { $0.id == "scheme-msme" })
        #expect(scheme.years.contains { $0.utilisation > 100 })
    }

    // MARK: - Formatting

    @Test func signedPoints() {
        #expect(3.14.signedPoints == "+3.1 pts")
        #expect((-4.0).signedPoints == "−4.0 pts")
        #expect(0.01.signedPoints == "no change")
    }

    @Test func percentAndAxisLabels() {
        #expect(92.4.percentWhole == "92%")
        #expect(92.6.percentWhole == "93%")
        #expect(500.0.croreAxisLabel == "500")
        #expect(12_500.0.croreAxisLabel.hasSuffix("k"))
        #expect(13_000.0.croreFormatted.hasPrefix("₹"))
        #expect(13_000.0.croreFormatted.hasSuffix(" Cr"))
    }

    // MARK: - Server address

    @Test func serverAddressParsing() {
        #expect(APIConfiguration.parse("192.168.1.20:8080")?.absoluteString == "http://192.168.1.20:8080")
        #expect(APIConfiguration.parse("  https://api.example.org ")?.absoluteString == "https://api.example.org")
        #expect(APIConfiguration.parse("") == nil)
        #expect(APIConfiguration.parse("   ") == nil)
    }
}
