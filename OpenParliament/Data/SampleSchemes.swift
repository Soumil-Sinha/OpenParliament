//
//  SampleSchemes.swift
//  OpenParliament
//
//  Fourteen illustrative schemes. Most carry five financial years, 2021–22 to
//  2025–26; schemes launched later carry fewer. Figures are ₹ crore. Actual
//  spend can exceed the allocation when supplementary grants are voted.
//

import Foundation

extension SampleData {

    static let schemes: [BudgetScheme] = [
        BudgetScheme(
            id: "scheme-health",
            name: "Rural Health Access Mission",
            sector: "Health & Family Welfare",
            ministry: "Ministry of Health & Family Welfare",
            summary: """
                Funds diagnostic equipment, sub-centre staffing and patient transport in districts \
                identified as underserved. Released to states in two tranches against verified \
                staffing returns.
                """,
            years: [
                Fixture.year(2022, 9_800, 8_240),
                Fixture.year(2023, 11_200, 9_760),
                Fixture.year(2024, 12_500, 10_910),
                Fixture.year(2025, 13_000, 12_180),
                Fixture.year(2026, 13_600, 12_940)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 9 of 2025 (Performance Audit), Para 4.7",
                note: """
                    Utilisation certificates for 14 district units were still pending at the close of \
                    2024–25. Audit attributes the gap to delays in releasing the second tranche rather \
                    than to a shortfall in sanctioned funds.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-rivers",
            name: "National River Rejuvenation Programme",
            sector: "Water Resources",
            ministry: "Ministry of Jal Shakti",
            summary: """
                Capital support for sewage interception and treatment along eleven river stretches, \
                plus monitoring stations that report effluent load to a public dashboard.
                """,
            years: [
                Fixture.year(2022, 6_400, 4_980),
                Fixture.year(2023, 7_100, 5_320),
                Fixture.year(2024, 8_200, 6_050),
                Fixture.year(2025, 8_800, 7_240),
                Fixture.year(2026, 9_200, 7_710)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 3 of 2025, Para 2.11",
                note: """
                    Treatment capacity commissioned in 2023–24 stood at 61 per cent of the target in the \
                    sanctioned project reports. Audit attributes most of the gap to land acquisition \
                    timelines in three states.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-grid",
            name: "Grid Modernisation & Storage Fund",
            sector: "Power",
            ministry: "Ministry of Power",
            summary: """
                Viability gap funding for battery storage co-located with renewable capacity, and \
                upgrades to state load despatch centres for forecasting and scheduling.
                """,
            years: [
                Fixture.year(2022, 3_900, 3_610),
                Fixture.year(2023, 4_600, 4_470),
                Fixture.year(2024, 5_400, 5_180),
                Fixture.year(2025, 6_100, 5_940),
                Fixture.year(2026, 6_800, 6_520)
            ],
            cagFinding: nil
        ),
        BudgetScheme(
            id: "scheme-dpi",
            name: "Digital Public Infrastructure Fund",
            sector: "Electronics & IT",
            ministry: "Ministry of Electronics & Information Technology",
            summary: """
                Supports identity, payments and consent infrastructure operated as public utilities, \
                including the grievance redress systems that sit alongside them.
                """,
            years: [
                Fixture.year(2022, 2_400, 1_760),
                Fixture.year(2023, 3_100, 2_240),
                Fixture.year(2024, 3_600, 2_610),
                Fixture.year(2025, 4_200, 3_380),
                Fixture.year(2026, 4_600, 3_950)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 12 of 2025, Para 5.2",
                note: """
                    ₹1,180 crore released to two implementing agencies remained unspent in \
                    interest-bearing accounts beyond the permitted 90 days. The agencies have since \
                    reported the accrued interest back to the consolidated fund.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-rail",
            name: "Rail Safety Modernisation Fund",
            sector: "Railways",
            ministry: "Ministry of Railways",
            summary: """
                Pays for track renewal, automatic train protection, and the closure or manning of \
                level crossings on trunk routes, ahead of the targets set by the Railway Safety \
                Authority Act.
                """,
            years: [
                Fixture.year(2022, 18_000, 17_420),
                Fixture.year(2023, 20_000, 19_350),
                Fixture.year(2024, 22_500, 21_880),
                Fixture.year(2025, 24_000, 23_610),
                Fixture.year(2026, 25_000, 24_410)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 22 of 2025 (Railways), Para 3.4",
                note: """
                    Track renewal targets were met in each year audited. Automatic train protection, \
                    however, covered 38 per cent of the planned route length by March 2025, because \
                    signalling equipment tenders were retendered twice.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-agri",
            name: "Crop Price Stabilisation Fund",
            sector: "Agriculture",
            ministry: "Ministry of Agriculture & Farmers Welfare",
            summary: """
                Finances price-deficit payments to farmers and buffer stocks of pulses and onions \
                that are released when retail prices spike.
                """,
            years: [
                Fixture.year(2022, 3_000, 2_710),
                Fixture.year(2023, 3_500, 3_920),
                Fixture.year(2024, 4_000, 3_410),
                Fixture.year(2025, 4_200, 3_960),
                Fixture.year(2026, 4_800, 4_150)
            ],
            cagFinding: nil
        ),
        BudgetScheme(
            id: "scheme-schools",
            name: "Foundational Learning Mission",
            sector: "Education",
            ministry: "Ministry of Education",
            summary: """
                Funds teacher training, graded reading material and annual assessments of reading \
                and arithmetic in Classes 1 to 5.
                """,
            years: [
                Fixture.year(2022, 5_600, 4_120),
                Fixture.year(2023, 6_100, 4_880),
                Fixture.year(2024, 6_800, 5_950),
                Fixture.year(2025, 7_400, 6_820),
                Fixture.year(2026, 7_900, 7_330)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 15 of 2024 (Performance Audit), Para 6.3",
                note: """
                    In four test-checked states, teacher training funds for 2022–23 were released in the \
                    last quarter of the year, after the academic year's training calendar had ended.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-urban",
            name: "Urban Flood Resilience Programme",
            sector: "Housing & Urban Affairs",
            ministry: "Ministry of Housing & Urban Affairs",
            summary: """
                Grants to large cities for storm-water drains, flood-plain mapping and early-warning \
                systems, released against an approved drainage master plan.
                """,
            years: [
                Fixture.year(2024, 1_500, 620),
                Fixture.year(2025, 2_400, 1_310),
                Fixture.year(2026, 3_200, 2_050)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 4 of 2026, Para 2.6",
                note: """
                    Drainage works in six of the nine cities test-checked were sanctioned before the \
                    hydrological studies that should have shaped them were completed.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-gig",
            name: "Platform Workers Welfare Fund",
            sector: "Labour & Employment",
            ministry: "Ministry of Labour & Employment",
            summary: """
                Seed funding for accident and health cover for app-based workers, until the \
                transaction levy proposed in the Platform Workers Social Security Bill begins.
                """,
            years: [
                Fixture.year(2025, 800, 310),
                Fixture.year(2026, 1_200, 690)
            ],
            cagFinding: nil
        ),
        BudgetScheme(
            id: "scheme-forest",
            name: "Green Cover Restoration Mission",
            sector: "Environment & Forests",
            ministry: "Ministry of Environment, Forest & Climate Change",
            summary: """
                Supports restoration of degraded forest land through village assemblies, with \
                survival of plantations verified by satellite imagery after three years.
                """,
            years: [
                Fixture.year(2022, 1_100, 860),
                Fixture.year(2023, 1_250, 940),
                Fixture.year(2024, 1_400, 1_180),
                Fixture.year(2025, 1_500, 1_290),
                Fixture.year(2026, 1_650, 1_420)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 18 of 2025, Para 4.2",
                note: """
                    Plantation survival in test-checked sites averaged 54 per cent after three years, \
                    against the 75 per cent assumed in the project reports.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-mineral",
            name: "District Mineral Welfare Fund",
            sector: "Mines",
            ministry: "Ministry of Mines",
            summary: """
                Pooled contributions from mining leaseholders, spent by district trusts on drinking \
                water, health and livelihoods in mining-affected villages.
                """,
            years: [
                Fixture.year(2022, 6_200, 3_900),
                Fixture.year(2023, 6_900, 4_350),
                Fixture.year(2024, 7_500, 5_110),
                Fixture.year(2025, 8_100, 6_020),
                Fixture.year(2026, 8_700, 6_780)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 7 of 2025 (Performance Audit), Para 3.9",
                note: """
                    In the test-checked districts, 37 per cent of sanctioned works by value were located \
                    outside the notified mining-affected area.
                    """
            )
        ),
        BudgetScheme(
            id: "scheme-ecourts",
            name: "Judicial Digitisation Programme",
            sector: "Law & Justice",
            ministry: "Ministry of Law & Justice",
            summary: """
                Digitises case records, sets up virtual hearing rooms and maintains the national \
                case information grid for district and high courts.
                """,
            years: [
                Fixture.year(2022, 900, 610),
                Fixture.year(2023, 1_100, 870),
                Fixture.year(2024, 1_500, 1_240),
                Fixture.year(2025, 1_800, 1_590),
                Fixture.year(2026, 2_100, 1_880)
            ],
            cagFinding: nil
        ),
        BudgetScheme(
            id: "scheme-msme",
            name: "MSME Credit Guarantee Fund",
            sector: "Micro, Small & Medium Enterprises",
            ministry: "Ministry of Micro, Small & Medium Enterprises",
            summary: """
                Guarantees bank loans to micro and small enterprises that cannot offer collateral, \
                and covers invoice financing for suppliers waiting on large buyers.
                """,
            years: [
                Fixture.year(2022, 2_000, 2_000),
                Fixture.year(2023, 2_500, 2_600),
                Fixture.year(2024, 3_000, 2_940),
                Fixture.year(2025, 3_500, 3_480),
                Fixture.year(2026, 4_000, 3_870)
            ],
            cagFinding: nil
        ),
        BudgetScheme(
            id: "scheme-nutrition",
            name: "Child Nutrition Support Programme",
            sector: "Women & Child Development",
            ministry: "Ministry of Women & Child Development",
            summary: """
                Supplementary nutrition, growth monitoring and pre-school education for children \
                under six through village childcare centres.
                """,
            years: [
                Fixture.year(2022, 20_100, 19_320),
                Fixture.year(2023, 20_300, 19_860),
                Fixture.year(2024, 20_550, 20_010),
                Fixture.year(2025, 21_200, 20_620),
                Fixture.year(2026, 21_900, 21_140)
            ],
            cagFinding: CAGFinding(
                reference: "CAG Report No. 11 of 2026, Para 2.3",
                note: """
                    Growth-monitoring devices supplied in 2023–24 were not in use at 23 per cent of the \
                    childcare centres visited, mostly for want of trained staff.
                    """
            )
        )
    ]
}
