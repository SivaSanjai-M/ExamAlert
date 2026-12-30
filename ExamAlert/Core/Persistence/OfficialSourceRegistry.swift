import Foundation

/// Directory of legitimate, publicly accessible official recruitment authorities.
/// Contains ZERO invented vacancies — only verified authority metadata and official URLs.
/// Where a portal does not publish a permitted public RSS/JSON feed, it is honestly marked `manualPortalOnly`.
enum OfficialSourceRegistry {
    struct Descriptor: Sendable, Identifiable {
        var id: String { providerKey }
        let providerKey: String
        let name: String
        let shortName: String
        let category: OpportunityCategory
        let sector: OpportunitySector
        let officialPortalURL: String
        let feedURL: String?
        let feedSupport: SourceFeedSupport
        let description: String
        let isOfficial: Bool
    }

    static let verifiedAuthorities: [Descriptor] = [
        Descriptor(
            providerKey: "upsc",
            name: "Union Public Service Commission",
            shortName: "UPSC",
            category: .governmentRecruitment,
            sector: .centralGovernment,
            officialPortalURL: "https://www.upsc.gov.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Civil Services, NDA, CDS, CAPF, Engineering Services, and central direct recruitments. No documented public RSS/JSON feed.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "ssc",
            name: "Staff Selection Commission",
            shortName: "SSC",
            category: .governmentRecruitment,
            sector: .centralGovernment,
            officialPortalURL: "https://ssc.gov.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "CGL, CHSL, MTS, GD, CPO, JE and central ministry examinations. Check portal directly for official notices.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "tnpsc",
            name: "Tamil Nadu Public Service Commission",
            shortName: "TNPSC",
            category: .governmentRecruitment,
            sector: .stateGovernment,
            officialPortalURL: "https://www.tnpsc.gov.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Group I, II, II-A, IV and technical Tamil Nadu state recruitment notifications.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "puducherry",
            name: "Government of Puducherry Recruitment",
            shortName: "Puducherry",
            category: .governmentRecruitment,
            sector: .unionTerritory,
            officialPortalURL: "https://www.py.gov.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Departmental recruitment notices and updates published by the Government of Puducherry.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "rrb",
            name: "Railway Recruitment Control Board",
            shortName: "RRB",
            category: .governmentRecruitment,
            sector: .centralGovernment,
            officialPortalURL: "https://www.rrcb.gov.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Centralised Indian Railways recruitment notifications (NTPC, ALP, JE, Group D).",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "ibps",
            name: "Institute of Banking Personnel Selection",
            shortName: "IBPS",
            category: .competitiveExamination,
            sector: .publicSector,
            officialPortalURL: "https://www.ibps.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Common recruitment processes for public sector banks and regional rural banks (PO, Clerk, SO, RRB).",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "afcat",
            name: "Air Force Common Admission Test (IAF)",
            shortName: "AFCAT",
            category: .competitiveExamination,
            sector: .defenceEntrance,
            officialPortalURL: "https://afcat.cdac.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Officer entry examination for Flying and Ground Duty branches of the Indian Air Force.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "tcs_nqt",
            name: "TCS India Careers & NextStep",
            shortName: "TCS NQT",
            category: .corporateRecruitment,
            sector: .corporateExam,
            officialPortalURL: "https://www.tcs.com/careers/india",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "TCS National Qualifier Test and fresher hiring updates via official TCS portals.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "infosys",
            name: "Infosys Careers — Graduates",
            shortName: "Infosys",
            category: .corporateRecruitment,
            sector: .campusOffCampus,
            officialPortalURL: "https://www.infosys.com/careers/graduates.html",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Graduate recruitment assessments and early-career hiring programmes at Infosys.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "wipro",
            name: "Wipro Early Careers India",
            shortName: "Wipro",
            category: .corporateRecruitment,
            sector: .graduateTrainee,
            officialPortalURL: "https://careers.wipro.com/early-careers",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Off-campus hiring drives and graduate trainee assessments at Wipro.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "cognizant",
            name: "Cognizant Student & Graduate Programs",
            shortName: "Cognizant",
            category: .corporateRecruitment,
            sector: .campusOffCampus,
            officialPortalURL: "https://careers.cognizant.com/global/en/students-and-graduates",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "GenC and graduate hiring programmes across India.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "accenture",
            name: "Accenture Careers India",
            shortName: "Accenture",
            category: .corporateRecruitment,
            sector: .privateAptitude,
            officialPortalURL: "https://www.accenture.com/in-en/careers",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Entry-level recruitment assessments and graduate hiring roles in India.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "employment_news",
            name: "Employment News (Govt. of India)",
            shortName: "Employment News",
            category: .governmentRecruitment,
            sector: .centralGovernment,
            officialPortalURL: "https://employmentnews.gov.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Weekly Ministry of Information & Broadcasting recruitment journal. No open RSS/API feed.",
            isOfficial: true
        ),
        Descriptor(
            providerKey: "ncs",
            name: "National Career Service (NCS)",
            shortName: "NCS Portal",
            category: .governmentRecruitment,
            sector: .centralGovernment,
            officialPortalURL: "https://www.ncs.gov.in",
            feedURL: nil,
            feedSupport: .manualPortalOnly,
            description: "Ministry of Labour & Employment job portal. Dynamic portal with no open public API.",
            isOfficial: true
        )
    ]
}
