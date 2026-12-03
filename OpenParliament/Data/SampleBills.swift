//
//  SampleBills.swift
//  OpenParliament
//
//  Fourteen illustrative bills spread across both Houses and all four stages.
//  A bill's committee referral names the committee exactly as members'
//  committee lists do, so the app can link the two.
//

import Foundation

extension SampleData {

    static let bills: [Bill] = [
        Bill(
            id: "bill-dpdp",
            title: "Digital Personal Data Protection (Amendment) Bill, 2025",
            billNumber: "Bill No. 118 of 2025",
            house: .lokSabha,
            ministry: "Ministry of Electronics & Information Technology",
            stage: .committee,
            summary: """
                Narrows the blanket exemption that lets government agencies process personal data \
                without consent, and requires every such exemption to be notified with reasons. \
                Also creates a licensed "consent manager" role so people can review and withdraw \
                permissions from one place instead of app by app.
                """,
            keyPoints: [
                "Government exemptions must be notified individually, with stated grounds.",
                "Consent managers are licensed and must offer a single withdrawal screen.",
                "Businesses below a turnover threshold get an 18-month compliance runway.",
                "Penalties are tiered by the volume of records affected, not by company size."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2025, 3, 11),
                           detail: "Introduced in the Lok Sabha and taken up for first reading."),
                StageEvent(stage: .committee, date: Fixture.date(2025, 4, 2),
                           detail: "Referred to the Standing Committee on Information Technology.")
            ],
            linkedSchemeIDs: ["scheme-dpi"]
        ),
        Bill(
            id: "bill-water",
            title: "National Water Security and River Rejuvenation Bill, 2024",
            billNumber: "Bill No. 74 of 2024",
            house: .rajyaSabha,
            ministry: "Ministry of Jal Shakti",
            stage: .passed,
            summary: """
                Sets up river basin authorities that plan water use across state lines instead of \
                state by state. Basin plans become binding once notified, and states must publish \
                how much water each sector actually drew against its share every year.
                """,
            keyPoints: [
                "Basin authorities cover eleven interstate river systems.",
                "Annual sectoral drawdown figures must be published within 90 days of year end.",
                "Sewage treatment capacity targets are tied to the release of central funds.",
                "Disputes go to a standing tribunal rather than ad hoc benches."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2024, 7, 22),
                           detail: "Introduced in the Rajya Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2024, 8, 19),
                           detail: "Examined by the Standing Committee on Water Resources; 26 amendments proposed."),
                StageEvent(stage: .passed, date: Fixture.date(2024, 12, 12),
                           detail: "Passed by both Houses with 14 committee amendments accepted.")
            ],
            linkedSchemeIDs: ["scheme-rivers"]
        ),
        Bill(
            id: "bill-health",
            title: "Public Health Infrastructure (Rural Access) Bill, 2023",
            billNumber: "Bill No. 41 of 2023",
            house: .lokSabha,
            ministry: "Ministry of Health & Family Welfare",
            stage: .enacted,
            summary: """
                Guarantees a minimum set of diagnostic services within 30 kilometres of every rural \
                habitation, and fixes staffing norms for sub-centres so a facility cannot be counted \
                as functional without the staff to run it.
                """,
            keyPoints: [
                "Twelve diagnostic tests must be available free at district level.",
                "A sub-centre counts as functional only with two resident health workers.",
                "District hospitals report bed occupancy and stock-outs monthly.",
                "Central funding is released in two tranches against verified staffing."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2023, 2, 9),
                           detail: "Introduced in the Lok Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2023, 3, 6),
                           detail: "Standing Committee on Health & Family Welfare reported with minor changes."),
                StageEvent(stage: .passed, date: Fixture.date(2023, 7, 21),
                           detail: "Passed by both Houses."),
                StageEvent(stage: .enacted, date: Fixture.date(2023, 8, 14),
                           detail: "Received assent; notified as Act 22 of 2023.")
            ],
            linkedSchemeIDs: ["scheme-health"]
        ),
        Bill(
            id: "bill-grid",
            title: "Renewable Energy Grid Integration Bill, 2025",
            billNumber: "Bill No. 149 of 2025",
            house: .lokSabha,
            ministry: "Ministry of Power",
            stage: .introduced,
            summary: """
                Opens transmission access to independent storage operators and obliges distribution \
                companies to publish curtailment data — how much renewable power they turned away \
                and why — so that grid constraints can be located rather than assumed.
                """,
            keyPoints: [
                "Storage operators may seek open access on the same terms as generators.",
                "Curtailment events must be published within seven days, with reasons.",
                "A central settlement window covers deviation charges for storage.",
                "State load despatch centres publish forecast accuracy quarterly."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2025, 7, 28),
                           detail: "Introduced in the Lok Sabha; first reading concluded.")
            ],
            linkedSchemeIDs: ["scheme-grid"]
        ),
        Bill(
            id: "bill-railsafety",
            title: "Railway Safety Authority Bill, 2023",
            billNumber: "Bill No. 212 of 2023",
            house: .lokSabha,
            ministry: "Ministry of Railways",
            stage: .enacted,
            summary: """
                Moves the investigation of serious railway accidents out of the railway \
                administration to an independent safety authority, and makes the authority's \
                inquiry reports public within six months of an accident.
                """,
            keyPoints: [
                "An independent authority inquires into every accident with loss of life.",
                "Inquiry reports are published within six months, with the action taken.",
                "Automatic train protection must cover all trunk routes by a notified date.",
                "Unmanned level crossings on trunk routes are to be closed or manned."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2023, 12, 11),
                           detail: "Introduced in the Lok Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2023, 12, 20),
                           detail: "Referred to the Standing Committee on Railways, which reported in seven weeks."),
                StageEvent(stage: .passed, date: Fixture.date(2024, 2, 8),
                           detail: "Passed by both Houses with the committee's timeline for train protection added."),
                StageEvent(stage: .enacted, date: Fixture.date(2024, 2, 29),
                           detail: "Received assent; notified as Act 6 of 2024.")
            ],
            linkedSchemeIDs: ["scheme-rail"]
        ),
        Bill(
            id: "bill-agrimarket",
            title: "Agricultural Produce Price Assurance Bill, 2025",
            billNumber: "Bill No. 27 of 2025",
            house: .lokSabha,
            ministry: "Ministry of Agriculture & Farmers Welfare",
            stage: .committee,
            summary: """
                Pays farmers the difference when the market price of a notified crop falls below an \
                assured price, instead of the government buying the crop outright. Payments go \
                straight to the farmer's bank account against a recorded sale.
                """,
            keyPoints: [
                "Price-deficit payments cover the gap between the assured and the market price.",
                "Twenty-two crops are notified at the start; states may add regional crops.",
                "Tenant farmers qualify on a recorded sale, without needing a land title.",
                "Mandi-level daily prices are published so the deficit can be checked."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2025, 2, 6),
                           detail: "Introduced in the Lok Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2025, 3, 17),
                           detail: "Referred to the Standing Committee on Agriculture after a two-day debate.")
            ],
            linkedSchemeIDs: ["scheme-agri"]
        ),
        Bill(
            id: "bill-education",
            title: "School Learning Outcomes Accountability Bill, 2024",
            billNumber: "Bill No. 136 of 2024",
            house: .rajyaSabha,
            ministry: "Ministry of Education",
            stage: .passed,
            summary: """
                Requires every state to test reading and arithmetic in Classes 3, 5 and 8 on a common \
                framework, and to publish the results district by district. Funding for foundational \
                learning is tied to publishing results, not to the results themselves.
                """,
            keyPoints: [
                "A common assessment framework for Classes 3, 5 and 8, set in the child's home language.",
                "District-level results are published every year; school-level results stay with parents.",
                "Central funds are released against publication, not against scores.",
                "No school may be ranked or penalised on the basis of the results."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2024, 11, 27),
                           detail: "Introduced in the Rajya Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2024, 12, 9),
                           detail: "Referred to the Standing Committee on Education; report tabled in March 2025."),
                StageEvent(stage: .passed, date: Fixture.date(2025, 8, 11),
                           detail: "Passed by both Houses; the ban on ranking schools was added on the floor.")
            ],
            linkedSchemeIDs: ["scheme-schools"]
        ),
        Bill(
            id: "bill-urban",
            title: "Urban Flood Resilience Bill, 2025",
            billNumber: "Bill No. 231 of 2025",
            house: .lokSabha,
            ministry: "Ministry of Housing & Urban Affairs",
            stage: .introduced,
            summary: """
                Requires every city above one million people to adopt a storm-water drainage plan \
                based on a hydrological study, and to map its flood plains before approving new \
                construction on them.
                """,
            keyPoints: [
                "Drainage master plans for every city with a population above one million.",
                "Flood-plain maps must be notified before building permits are issued on them.",
                "Encroachments on natural drains are listed publicly, ward by ward.",
                "Sewage interception along urban river stretches is planned alongside drainage."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2025, 12, 3),
                           detail: "Introduced in the Lok Sabha; debate on introduction adjourned to the next sitting.")
            ],
            linkedSchemeIDs: ["scheme-urban", "scheme-rivers"]
        ),
        Bill(
            id: "bill-gig",
            title: "Platform Workers Social Security Bill, 2025",
            billNumber: "Bill No. 142 of 2025",
            house: .lokSabha,
            ministry: "Ministry of Labour & Employment",
            stage: .committee,
            summary: """
                Extends accident, health and maternity cover to delivery riders, drivers and other \
                workers who find work through apps. It is funded by a small levy on each transaction \
                that platforms pay into a welfare fund.
                """,
            keyPoints: [
                "A levy of 1–2 per cent of each payout, paid by the platform into a welfare fund.",
                "Accident and health cover that stays with the worker across platforms.",
                "Platforms must explain in writing why a worker was deactivated.",
                "A tripartite board of workers, platforms and government runs the fund."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2025, 7, 23),
                           detail: "Introduced in the Lok Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2025, 8, 6),
                           detail: "Referred to the Standing Committee on Labour, with three months to report.")
            ],
            linkedSchemeIDs: ["scheme-gig"]
        ),
        Bill(
            id: "bill-forest",
            title: "Community Forest Resource Management Bill, 2023",
            billNumber: "Bill No. 19 of 2023",
            house: .rajyaSabha,
            ministry: "Ministry of Environment, Forest & Climate Change",
            stage: .enacted,
            summary: """
                Lets village assemblies prepare and run management plans for the forests they \
                traditionally use, and requires their consent before such forest land is diverted \
                for other purposes.
                """,
            keyPoints: [
                "Village assemblies prepare forest management plans with technical support.",
                "Diversion of community forest land needs the assembly's recorded consent.",
                "Minor forest produce is sold at a published minimum price.",
                "Restoration funds for diverted land are spent in the same landscape."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2023, 2, 14),
                           detail: "Introduced in the Rajya Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2023, 3, 20),
                           detail: "Examined by the Standing Committee on Science, Technology & Environment."),
                StageEvent(stage: .passed, date: Fixture.date(2023, 8, 3),
                           detail: "Passed by both Houses."),
                StageEvent(stage: .enacted, date: Fixture.date(2023, 8, 26),
                           detail: "Received assent; notified as Act 27 of 2023.")
            ],
            linkedSchemeIDs: ["scheme-forest"]
        ),
        Bill(
            id: "bill-mining",
            title: "Mineral Royalty Transparency Bill, 2024",
            billNumber: "Bill No. 88 of 2024",
            house: .lokSabha,
            ministry: "Ministry of Mines",
            stage: .passed,
            summary: """
                Requires royalty paid on every mining lease, and the money each district receives for \
                communities affected by mining, to be published lease by lease, so that payments can \
                be checked against what was actually extracted.
                """,
            keyPoints: [
                "Royalty, production and despatch figures are published for each lease every quarter.",
                "District mineral funds publish every sanctioned work with its location.",
                "At least 70 per cent of district funds go to directly affected villages.",
                "Social audits of district fund works are held every two years."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2024, 7, 24),
                           detail: "Introduced in the Lok Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2024, 8, 8),
                           detail: "Standing Committee on Coal, Mines & Steel reported; 9 of 12 recommendations accepted."),
                StageEvent(stage: .passed, date: Fixture.date(2024, 12, 17),
                           detail: "Passed by both Houses.")
            ],
            linkedSchemeIDs: ["scheme-mineral"]
        ),
        Bill(
            id: "bill-courts",
            title: "e-Courts and Case Information Bill, 2025",
            billNumber: "Bill No. 61 of 2025",
            house: .rajyaSabha,
            ministry: "Ministry of Law & Justice",
            stage: .committee,
            summary: """
                Makes the status of every case in district and high courts — dates, adjournments and \
                orders — a public record available online, and allows virtual hearings for routine \
                matters with the consent of both parties.
                """,
            keyPoints: [
                "Case status, hearing dates and orders are published within 48 hours.",
                "Reasons for each adjournment are recorded and published.",
                "Virtual hearings for routine matters when both parties agree.",
                "Court data is hosted on government infrastructure inside the country."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2025, 8, 4),
                           detail: "Introduced in the Rajya Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2025, 8, 20),
                           detail: "Referred to the Standing Committee on Personnel, Law & Justice.")
            ],
            linkedSchemeIDs: ["scheme-ecourts"]
        ),
        Bill(
            id: "bill-tourism",
            title: "Heritage Sites Conservation Bill, 2025",
            billNumber: "Bill No. 238 of 2025",
            house: .lokSabha,
            ministry: "Ministry of Culture",
            stage: .introduced,
            summary: """
                Requires a conservation plan, including a limit on daily visitors where needed, before \
                tourism infrastructure is built around a protected monument or a living heritage site.
                """,
            keyPoints: [
                "Conservation plans come before any new tourism infrastructure.",
                "Carrying-capacity studies may cap daily visitors at fragile sites.",
                "Communities who maintain living heritage sites are consulted on every plan.",
                "Entry fees collected at a site are partly spent on that site."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2025, 12, 10),
                           detail: "Introduced in the Lok Sabha.")
            ],
            linkedSchemeIDs: []
        ),
        Bill(
            id: "bill-msme",
            title: "Micro and Small Enterprises (Delayed Payments) Bill, 2024",
            billNumber: "Bill No. 12 of 2024",
            house: .lokSabha,
            ministry: "Ministry of Micro, Small & Medium Enterprises",
            stage: .enacted,
            summary: """
                Requires large buyers, including government departments and public sector companies, \
                to pay micro and small suppliers within 45 days, and to disclose overdue amounts \
                every half-year.
                """,
            keyPoints: [
                "Buyers must pay micro and small suppliers within 45 days of acceptance.",
                "Overdue amounts are disclosed every six months in the buyer's filings.",
                "Interest on late payments is charged at three times the bank rate.",
                "Disputes go to a facilitation council with a 90-day deadline."
            ],
            stageHistory: [
                StageEvent(stage: .introduced, date: Fixture.date(2024, 2, 5),
                           detail: "Introduced in the Lok Sabha."),
                StageEvent(stage: .committee, date: Fixture.date(2024, 2, 12),
                           detail: "Standing Committee on Industry reported within its three-week deadline."),
                StageEvent(stage: .passed, date: Fixture.date(2024, 8, 7),
                           detail: "Passed by both Houses."),
                StageEvent(stage: .enacted, date: Fixture.date(2024, 8, 21),
                           detail: "Received assent; notified as Act 19 of 2024.")
            ],
            linkedSchemeIDs: ["scheme-msme"]
        )
    ]
}
