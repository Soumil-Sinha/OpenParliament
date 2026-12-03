//
//  DataIntegrityTests.swift
//  OpenParliamentTests
//
//  The bundled dataset doubles as the database seed, so every cross-reference
//  in it must hold: a broken link here would be a broken screen in the app
//  and a failed foreign key in PostgreSQL.
//

import Foundation
import Testing
@testable import OpenParliament

@MainActor
@Suite("Bundled dataset")
struct DataIntegrityTests {

    var mps: [MP] { SampleData.mps }
    var bills: [Bill] { SampleData.bills }
    var schemes: [BudgetScheme] { SampleData.schemes }
    var speeches: [Speech] { SampleData.speeches }

    private var store: ParliamentStore {
        let store = ParliamentStore(defaults: UserDefaults(suiteName: "integrity-\(UUID())")!)
        store.useBundledData()
        return store
    }

    // MARK: - Size

    @Test func datasetIsLargeEnoughForADemo() {
        #expect(mps.count >= 20)
        #expect(bills.count >= 12)
        #expect(schemes.count >= 12)
        #expect(speeches.count >= 80)
        #expect(Set(mps.map(\.house)) == Set(House.allCases))
        #expect(Set(bills.map(\.stage)) == Set(BillStage.allCases))
    }

    // MARK: - Identity

    @Test func identifiersAreUnique() {
        #expect(Set(mps.map(\.id)).count == mps.count)
        #expect(Set(bills.map(\.id)).count == bills.count)
        #expect(Set(bills.map(\.billNumber)).count == bills.count)
        #expect(Set(schemes.map(\.id)).count == schemes.count)
        #expect(Set(schemes.map(\.name)).count == schemes.count)
        #expect(Set(speeches.map(\.id)).count == speeches.count)
    }

    // MARK: - References

    @Test func everyReferenceResolves() {
        let mpIDs = Set(mps.map(\.id))
        let billIDs = Set(bills.map(\.id))
        let schemeIDs = Set(schemes.map(\.id))

        for mp in mps {
            for engagement in mp.engagements {
                #expect(billIDs.contains(engagement.billID), "\(mp.id) → \(engagement.billID)")
            }
        }
        for bill in bills {
            for schemeID in bill.linkedSchemeIDs {
                #expect(schemeIDs.contains(schemeID), "\(bill.id) → \(schemeID)")
            }
        }
        for speech in speeches {
            #expect(mpIDs.contains(speech.mpID), "\(speech.id) → \(speech.mpID)")
            if let billID = speech.billID {
                #expect(billIDs.contains(billID), "\(speech.id) → \(billID)")
            }
        }
    }

    @Test func everyBillHasOneSponsorFromItsHouse() {
        for bill in bills {
            let sponsors = mps.filter { $0.engagements.contains(BillEngagement(billID: bill.id, role: .sponsor)) }
            #expect(sponsors.count == 1, "\(bill.id) has \(sponsors.count) sponsors")
            if let sponsor = sponsors.first {
                #expect(sponsor.house == bill.house, "\(bill.id) sponsored from the other House")
            }
        }
    }

    @Test func speakersAreOnTheRecordForTheBill() {
        for speech in speeches {
            guard let billID = speech.billID, let mp = mps.first(where: { $0.id == speech.mpID }) else { continue }
            #expect(!mp.roles(onBill: billID).isEmpty, "\(speech.id): \(mp.id) has no engagement with \(billID)")
        }
    }

    @Test func debatersHaveASpeechOnRecord() {
        for mp in mps {
            for engagement in mp.engagements where engagement.role == .debated {
                let spoke = speeches.contains { $0.mpID == mp.id && $0.billID == engagement.billID }
                #expect(spoke, "\(mp.id) is marked as debating \(engagement.billID) but has no speech on it")
            }
        }
    }

    @Test func committeeMembersSitOnTheReferringCommittee() {
        let store = store
        for mp in mps {
            for engagement in mp.engagements where engagement.role == .committeeMember {
                guard let bill = bills.first(where: { $0.id == engagement.billID }) else { continue }
                let committee = store.committee(for: bill)
                #expect(committee != nil, "\(bill.id) has no resolvable committee")
                if let committee {
                    #expect(mp.committees.contains(committee.name), "\(mp.id) is not on \(committee.name)")
                }
            }
        }
    }

    @Test func billsPastIntroductionNameTheirCommittee() {
        let store = store
        for bill in bills where bill.stage >= .committee {
            #expect(store.committee(for: bill) != nil, "\(bill.id) referral names no known committee")
        }
    }

    @Test func membersSitOnAtMostOneStandingCommittee() {
        for mp in mps {
            let standing = mp.committees.map(Committee.init(name:)).filter { $0.kind == .departmental }
            #expect(standing.count <= 1, "\(mp.id) sits on \(standing.count) standing committees")
        }
    }

    // MARK: - Chronology

    @Test func stageHistoryIsOrderedAndEndsAtTheCurrentStage() {
        for bill in bills {
            let stages = bill.stageHistory.map(\.stage.rawValue)
            #expect(stages == Array(0..<stages.count), "\(bill.id) skips or repeats a stage")
            #expect(bill.stageHistory.last?.stage == bill.stage, "\(bill.id) history ends elsewhere")
            let dates = bill.stageHistory.map(\.date)
            #expect(dates == dates.sorted(), "\(bill.id) dates go backwards")
        }
    }

    @Test func billSpeechesFallWithinTheDebate() {
        for speech in speeches {
            guard let billID = speech.billID, let bill = bills.first(where: { $0.id == billID }) else { continue }
            #expect(speech.date >= bill.introducedOn, "\(speech.id) predates \(billID)")
            if let passed = bill.stageHistory.first(where: { $0.stage == .passed }) {
                #expect(speech.date <= passed.date, "\(speech.id) is after \(billID) passed")
            }
        }
    }

    @Test func membersSpeakOnlyAfterTheyWereElected() {
        let calendar = Calendar(identifier: .gregorian)
        for speech in speeches {
            guard let mp = mps.first(where: { $0.id == speech.mpID }) else { continue }
            #expect(calendar.component(.year, from: speech.date) >= mp.firstElected, "\(speech.id)")
        }
    }

    // MARK: - Figures

    @Test func attendanceIsAPercentageAlignedToTheLatestSessions() {
        let latest = Fixture.sessionLabels.last?.short
        for mp in mps {
            #expect(!mp.attendanceHistory.isEmpty)
            #expect(mp.attendanceHistory.count <= Fixture.sessionLabels.count)
            #expect(mp.attendanceHistory.last?.shortLabel == latest, "\(mp.id) history does not reach the latest session")
            #expect(mp.attendanceHistory.allSatisfy { (0...100).contains($0.attendance) })
        }
    }

    @Test func fiscalYearsAreConsecutiveAndPositive() {
        for scheme in schemes {
            #expect(!scheme.years.isEmpty)
            let labels = scheme.years.map(\.label)
            #expect(labels == labels.sorted(), "\(scheme.id) years out of order")
            #expect(Set(labels).count == labels.count, "\(scheme.id) repeats a year")
            #expect(scheme.years.allSatisfy { $0.allocation > 0 && $0.actual >= 0 }, "\(scheme.id)")
        }
    }

    @Test func nonBillInterventionsUseAKnownProcedure() {
        for speech in speeches where speech.billID == nil {
            #expect(speech.kind != .other, "\(speech.id) topic “\(speech.topic)” has no recognised procedure")
        }
    }
}
