//
//  SampleMPs.swift
//  OpenParliament
//
//  Twenty-four illustrative members: seventeen in the Lok Sabha and seven in
//  the Rajya Sabha. Each sits on at most one departmentally related standing
//  committee, as the rules of both Houses require, plus any financial or
//  house committee. Members elected part-way through the period have a
//  shorter attendance history that lines up with the latest sessions.
//

import Foundation

extension SampleData {

    static let mps: [MP] = [

        // MARK: - Lok Sabha

        MP(
            id: "mp-raghavan",
            name: "Ananya Raghavan",
            constituency: "Thiruvananthapuram",
            state: "Kerala",
            party: .unitedDemocratic,
            house: .lokSabha,
            firstElected: 2014,
            committees: [
                "Standing Committee on Health & Family Welfare",
                "Public Accounts Committee"
            ],
            questionsAsked: 312,
            attendanceHistory: Fixture.attendance([94, 88, 91, 96, 89, 93, 95, 92, 90, 94, 91, 93]),
            engagements: [
                BillEngagement(billID: "bill-health", role: .sponsor),
                BillEngagement(billID: "bill-dpdp", role: .debated),
                BillEngagement(billID: "bill-water", role: .debated),
                BillEngagement(billID: "bill-gig", role: .debated)
            ]
        ),
        MP(
            id: "mp-deshpande",
            name: "Vikram Deshpande",
            constituency: "Pune",
            state: "Maharashtra",
            party: .nationalProgressive,
            house: .lokSabha,
            firstElected: 2019,
            committees: ["Standing Committee on Energy"],
            questionsAsked: 201,
            attendanceHistory: Fixture.attendance([82, 74, 79, 71, 84, 77, 80, 76, 81, 78, 83, 79]),
            engagements: [
                BillEngagement(billID: "bill-grid", role: .sponsor),
                BillEngagement(billID: "bill-water", role: .debated),
                BillEngagement(billID: "bill-msme", role: .debated)
            ]
        ),
        MP(
            id: "mp-bhattacharya",
            name: "Meera Bhattacharya",
            constituency: "Bardhaman–Durgapur",
            state: "West Bengal",
            party: .regionalPeoples,
            house: .lokSabha,
            firstElected: 2009,
            committees: [
                "Standing Committee on Water Resources",
                "Committee on Estimates"
            ],
            questionsAsked: 428,
            attendanceHistory: Fixture.attendance([88, 90, 83, 87, 81, 86, 84, 89, 85, 87, 82, 86]),
            engagements: [
                BillEngagement(billID: "bill-water", role: .committeeMember),
                BillEngagement(billID: "bill-water", role: .debated),
                BillEngagement(billID: "bill-health", role: .debated),
                BillEngagement(billID: "bill-urban", role: .debated)
            ]
        ),
        MP(
            id: "mp-siddiqui",
            name: "Iqbal Siddiqui",
            constituency: "Jodhpur",
            state: "Rajasthan",
            party: .nationalProgressive,
            house: .lokSabha,
            firstElected: 2019,
            committees: ["Standing Committee on Rural Development"],
            questionsAsked: 134,
            attendanceHistory: Fixture.attendance([71, 62, 58, 66, 69, 61, 64, 67, 63, 70, 66, 68]),
            engagements: [
                BillEngagement(billID: "bill-grid", role: .coSponsor),
                BillEngagement(billID: "bill-health", role: .debated),
                BillEngagement(billID: "bill-dpdp", role: .debated),
                BillEngagement(billID: "bill-agrimarket", role: .debated)
            ]
        ),
        MP(
            id: "mp-norbu",
            name: "Tenzin Norbu",
            constituency: "Gangtok",
            state: "Sikkim",
            party: .independent,
            house: .lokSabha,
            firstElected: 2021,
            committees: [
                "Standing Committee on Science, Technology & Environment",
                "Committee on Public Undertakings"
            ],
            questionsAsked: 176,
            attendanceHistory: Fixture.attendance([66, 73, 75, 70, 78, 72, 74, 79, 77, 81, 76, 80]),
            engagements: [
                BillEngagement(billID: "bill-forest", role: .committeeMember),
                BillEngagement(billID: "bill-water", role: .debated),
                BillEngagement(billID: "bill-grid", role: .debated),
                BillEngagement(billID: "bill-tourism", role: .debated)
            ]
        ),
        MP(
            id: "mp-iyer",
            name: "Lakshmi Iyer",
            constituency: "Coimbatore",
            state: "Tamil Nadu",
            party: .janhitMorcha,
            house: .lokSabha,
            firstElected: 2014,
            committees: [
                "Standing Committee on Information Technology",
                "Committee on Subordinate Legislation"
            ],
            questionsAsked: 389,
            attendanceHistory: Fixture.attendance([90, 86, 92, 84, 88, 91, 87, 90, 93, 89, 92, 90]),
            engagements: [
                BillEngagement(billID: "bill-dpdp", role: .sponsor),
                BillEngagement(billID: "bill-health", role: .debated),
                BillEngagement(billID: "bill-grid", role: .debated),
                BillEngagement(billID: "bill-education", role: .debated)
            ]
        ),
        MP(
            id: "mp-chauhan",
            name: "Arjun Chauhan",
            constituency: "Kanpur",
            state: "Uttar Pradesh",
            party: .nationalProgressive,
            house: .lokSabha,
            firstElected: 2014,
            committees: [
                "Standing Committee on Finance",
                "Committee on Estimates"
            ],
            questionsAsked: 247,
            attendanceHistory: Fixture.attendance([85, 81, 78, 83, 80, 76, 82, 79, 84, 81, 77, 80]),
            engagements: [
                BillEngagement(billID: "bill-msme", role: .sponsor),
                BillEngagement(billID: "bill-railsafety", role: .coSponsor),
                BillEngagement(billID: "bill-mining", role: .debated),
                BillEngagement(billID: "bill-gig", role: .debated)
            ]
        ),
        MP(
            id: "mp-hazarika",
            name: "Rupjyoti Hazarika",
            constituency: "Jorhat",
            state: "Assam",
            party: .unitedDemocratic,
            house: .lokSabha,
            firstElected: 2019,
            committees: ["Standing Committee on Agriculture"],
            questionsAsked: 158,
            attendanceHistory: Fixture.attendance([74, 79, 81, 76, 83, 80, 85, 82, 86, 84, 88, 85]),
            engagements: [
                BillEngagement(billID: "bill-agrimarket", role: .committeeMember),
                BillEngagement(billID: "bill-forest", role: .debated)
            ]
        ),
        MP(
            id: "mp-reddy",
            name: "Sravani Reddy",
            constituency: "Warangal",
            state: "Telangana",
            party: .regionalPeoples,
            house: .lokSabha,
            firstElected: 2019,
            committees: ["Standing Committee on Education"],
            questionsAsked: 296,
            attendanceHistory: Fixture.attendance([89, 92, 87, 91, 94, 90, 93, 88, 92, 95, 91, 94]),
            engagements: [
                BillEngagement(billID: "bill-gig", role: .coSponsor),
                BillEngagement(billID: "bill-education", role: .committeeMember),
                BillEngagement(billID: "bill-msme", role: .debated),
                BillEngagement(billID: "bill-agrimarket", role: .debated)
            ]
        ),
        MP(
            id: "mp-gill",
            name: "Harpreet Kaur Gill",
            constituency: "Ludhiana",
            state: "Punjab",
            party: .unitedDemocratic,
            house: .lokSabha,
            firstElected: 2014,
            committees: [
                "Standing Committee on Agriculture",
                "Committee on Petitions"
            ],
            questionsAsked: 183,
            attendanceHistory: Fixture.attendance([77, 70, 73, 68, 75, 72, 69, 74, 71, 76, 73, 78]),
            engagements: [
                BillEngagement(billID: "bill-agrimarket", role: .sponsor),
                BillEngagement(billID: "bill-msme", role: .debated)
            ]
        ),
        MP(
            id: "mp-mishra",
            name: "Devendra Mishra",
            constituency: "Darbhanga",
            state: "Bihar",
            party: .janhitMorcha,
            house: .lokSabha,
            firstElected: 2009,
            committees: ["Standing Committee on Railways"],
            questionsAsked: 97,
            attendanceHistory: Fixture.attendance([68, 64, 71, 59, 66, 62, 70, 65, 61, 67, 63, 66]),
            engagements: [
                BillEngagement(billID: "bill-railsafety", role: .sponsor)
            ]
        ),
        MP(
            id: "mp-patel",
            name: "Kiran Patel",
            constituency: "Surat",
            state: "Gujarat",
            party: .nationalProgressive,
            house: .lokSabha,
            firstElected: 2014,
            committees: [
                "Standing Committee on Labour",
                "Committee on Public Undertakings"
            ],
            questionsAsked: 221,
            attendanceHistory: Fixture.attendance([83, 87, 84, 88, 82, 86, 89, 85, 87, 84, 88, 86]),
            engagements: [
                BillEngagement(billID: "bill-gig", role: .sponsor),
                BillEngagement(billID: "bill-msme", role: .coSponsor),
                BillEngagement(billID: "bill-agrimarket", role: .debated)
            ]
        ),
        MP(
            id: "mp-naik",
            name: "Rohan Naik",
            constituency: "North Goa",
            state: "Goa",
            party: .independent,
            house: .lokSabha,
            firstElected: 2024,
            committees: ["Standing Committee on Transport, Tourism & Culture"],
            questionsAsked: 64,
            attendanceHistory: Fixture.attendance([91, 88, 93, 90, 92]),
            engagements: [
                BillEngagement(billID: "bill-tourism", role: .sponsor)
            ]
        ),
        MP(
            id: "mp-hembrom",
            name: "Sunita Hembrom",
            constituency: "Dumka",
            state: "Jharkhand",
            party: .regionalPeoples,
            house: .lokSabha,
            firstElected: 2019,
            committees: ["Standing Committee on Coal, Mines & Steel"],
            questionsAsked: 142,
            attendanceHistory: Fixture.attendance([72, 76, 70, 78, 74, 79, 75, 81, 77, 80, 78, 82]),
            engagements: [
                BillEngagement(billID: "bill-mining", role: .sponsor),
                BillEngagement(billID: "bill-forest", role: .debated),
                BillEngagement(billID: "bill-railsafety", role: .debated)
            ]
        ),
        MP(
            id: "mp-kulkarni",
            name: "Aditi Kulkarni",
            constituency: "Nashik",
            state: "Maharashtra",
            party: .unitedDemocratic,
            house: .lokSabha,
            firstElected: 2024,
            committees: ["Standing Committee on Science, Technology & Environment"],
            questionsAsked: 88,
            attendanceHistory: Fixture.attendance([86, 90, 88, 92, 89]),
            engagements: [
                BillEngagement(billID: "bill-urban", role: .coSponsor),
                BillEngagement(billID: "bill-water", role: .debated),
                BillEngagement(billID: "bill-education", role: .debated),
                BillEngagement(billID: "bill-gig", role: .debated)
            ]
        ),
        MP(
            id: "mp-thakur",
            name: "Bhupinder Thakur",
            constituency: "Mandi",
            state: "Himachal Pradesh",
            party: .nationalProgressive,
            house: .lokSabha,
            firstElected: 2019,
            committees: ["Standing Committee on Defence"],
            questionsAsked: 169,
            attendanceHistory: Fixture.attendance([80, 77, 82, 75, 79, 83, 78, 81, 76, 80, 84, 79]),
            engagements: [
                BillEngagement(billID: "bill-railsafety", role: .debated),
                BillEngagement(billID: "bill-mining", role: .debated),
                BillEngagement(billID: "bill-tourism", role: .debated)
            ]
        ),
        MP(
            id: "mp-das",
            name: "Priyanka Das",
            constituency: "Bhubaneswar",
            state: "Odisha",
            party: .janhitMorcha,
            house: .lokSabha,
            firstElected: 2019,
            committees: [
                "Standing Committee on Housing & Urban Affairs",
                "Public Accounts Committee"
            ],
            questionsAsked: 274,
            attendanceHistory: Fixture.attendance([87, 84, 89, 86, 90, 85, 88, 91, 87, 89, 86, 90]),
            engagements: [
                BillEngagement(billID: "bill-urban", role: .sponsor),
                BillEngagement(billID: "bill-forest", role: .debated),
                BillEngagement(billID: "bill-railsafety", role: .debated),
                BillEngagement(billID: "bill-dpdp", role: .debated)
            ]
        ),

        // MARK: - Rajya Sabha

        MP(
            id: "mp-menon",
            name: "Sanjay Menon",
            constituency: "Kerala",
            state: "Kerala",
            party: .unitedDemocratic,
            house: .rajyaSabha,
            firstElected: 2018,
            committees: ["Standing Committee on Health & Family Welfare"],
            questionsAsked: 236,
            attendanceHistory: Fixture.attendance([93, 90, 95, 91, 94, 92, 96, 93, 90, 94, 92, 95]),
            engagements: [
                BillEngagement(billID: "bill-health", role: .committeeMember),
                BillEngagement(billID: "bill-courts", role: .debated)
            ]
        ),
        MP(
            id: "mp-rao",
            name: "Padma Rao",
            constituency: "Karnataka",
            state: "Karnataka",
            party: .nationalProgressive,
            house: .rajyaSabha,
            firstElected: 2020,
            committees: [
                "Standing Committee on Industry",
                "Public Accounts Committee"
            ],
            questionsAsked: 152,
            attendanceHistory: Fixture.attendance([79, 82, 76, 84, 80, 78, 83, 81, 85, 79, 82, 80]),
            engagements: [
                BillEngagement(billID: "bill-msme", role: .committeeMember)
            ]
        ),
        MP(
            id: "mp-sheikh",
            name: "Farah Sheikh",
            constituency: "Uttar Pradesh",
            state: "Uttar Pradesh",
            party: .janhitMorcha,
            house: .rajyaSabha,
            firstElected: 2022,
            committees: [
                "Standing Committee on Personnel, Law & Justice",
                "Committee on Subordinate Legislation"
            ],
            questionsAsked: 131,
            attendanceHistory: Fixture.attendance([84, 88, 86, 90, 87, 85, 89, 91, 88, 90, 92]),
            engagements: [
                BillEngagement(billID: "bill-courts", role: .sponsor),
                BillEngagement(billID: "bill-education", role: .debated)
            ]
        ),
        MP(
            id: "mp-banerjee",
            name: "Arindam Banerjee",
            constituency: "West Bengal",
            state: "West Bengal",
            party: .regionalPeoples,
            house: .rajyaSabha,
            firstElected: 2016,
            committees: [
                "Standing Committee on Information Technology",
                "Public Accounts Committee"
            ],
            questionsAsked: 318,
            attendanceHistory: Fixture.attendance([76, 72, 79, 74, 70, 77, 73, 78, 75, 71, 76, 74]),
            engagements: [
                BillEngagement(billID: "bill-dpdp", role: .committeeMember),
                BillEngagement(billID: "bill-courts", role: .debated)
            ]
        ),
        MP(
            id: "mp-rathore",
            name: "Mahendra Singh Rathore",
            constituency: "Rajasthan",
            state: "Rajasthan",
            party: .nationalProgressive,
            house: .rajyaSabha,
            firstElected: 2020,
            committees: ["Standing Committee on Home Affairs"],
            questionsAsked: 109,
            attendanceHistory: Fixture.attendance([69, 73, 67, 71, 75, 70, 72, 68, 74, 71, 73, 76]),
            engagements: [
                BillEngagement(billID: "bill-forest", role: .sponsor)
            ]
        ),
        MP(
            id: "mp-pillai",
            name: "Rekha Pillai",
            constituency: "Tamil Nadu",
            state: "Tamil Nadu",
            party: .independent,
            house: .rajyaSabha,
            firstElected: 2022,
            committees: ["Standing Committee on Education"],
            questionsAsked: 117,
            attendanceHistory: Fixture.attendance([82, 79, 85, 81, 84, 80, 86, 83, 87, 85]),
            engagements: [
                BillEngagement(billID: "bill-education", role: .sponsor)
            ]
        ),
        MP(
            id: "mp-bora",
            name: "Nilakshi Bora",
            constituency: "Assam",
            state: "Assam",
            party: .unitedDemocratic,
            house: .rajyaSabha,
            firstElected: 2024,
            committees: ["Standing Committee on Water Resources"],
            questionsAsked: 46,
            attendanceHistory: Fixture.attendance([88, 85, 90, 87, 91]),
            engagements: [
                BillEngagement(billID: "bill-water", role: .sponsor)
            ]
        )
    ]
}
