//
//  ParliamentDestinations.swift
//  OpenParliament
//

import SwiftUI

/// Screens that aren't a single record: browse lists, the comparison tool and
/// reference pages.
enum Route: Hashable {
    case parties
    case committees
    case speeches
    case activity
    case compare(firstID: String?, secondID: String?)
    case glossary
    case about
}

/// Registers every record type on a navigation stack so any list can push any
/// detail screen — including across kinds: bill → member, bill → scheme,
/// scheme → bill, member → committee, speech → bill.
struct ParliamentDestinations: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationDestination(for: MP.self) { MPProfileView(mp: $0) }
            .navigationDestination(for: Bill.self) { BillDetailView(bill: $0) }
            .navigationDestination(for: BudgetScheme.self) { BudgetDetailView(scheme: $0) }
            .navigationDestination(for: Speech.self) { SpeechDetailView(speech: $0) }
            .navigationDestination(for: Committee.self) { CommitteeDetailView(committee: $0) }
            .navigationDestination(for: Party.self) { PartyDetailView(party: $0) }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .parties: PartyListView()
                case .committees: CommitteeListView()
                case .speeches: SpeechListView()
                case .activity: ActivityListView()
                case .compare(let firstID, let secondID): CompareMPsView(firstID: firstID, secondID: secondID)
                case .glossary: GlossaryView()
                case .about: AboutView()
                }
            }
    }
}

extension View {
    func parliamentDestinations() -> some View {
        modifier(ParliamentDestinations())
    }
}
