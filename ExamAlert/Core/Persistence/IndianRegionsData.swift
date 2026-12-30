import Foundation

enum IndianRegionsData {
    static let statesAndUTs: [String] = [
        "All India",
        "Andhra Pradesh",
        "Arunachal Pradesh",
        "Assam",
        "Bihar",
        "Chhattisgarh",
        "Goa",
        "Gujarat",
        "Haryana",
        "Himachal Pradesh",
        "Jharkhand",
        "Karnataka",
        "Kerala",
        "Madhya Pradesh",
        "Maharashtra",
        "Manipur",
        "Meghalaya",
        "Mizoram",
        "Nagaland",
        "Odisha",
        "Punjab",
        "Rajasthan",
        "Sikkim",
        "Tamil Nadu",
        "Telangana",
        "Tripura",
        "Uttar Pradesh",
        "Uttarakhand",
        "West Bengal",
        "Andaman and Nicobar Islands",
        "Chandigarh",
        "Dadra and Nagar Haveli and Daman and Diu",
        "Delhi",
        "Jammu and Kashmir",
        "Ladakh",
        "Lakshadweep",
        "Puducherry"
    ]

    static let selectableStates: [String] = statesAndUTs.filter { $0 != "All India" }

    static let defaultSkills: [String] = [
        "Communication",
        "English",
        "Tamil",
        "Numerical aptitude",
        "Logical reasoning",
        "Analytical thinking",
        "General knowledge",
        "Computer knowledge",
        "MS Office",
        "Programming",
        "Cybersecurity",
        "Networking",
        "Data analysis",
        "Research",
        "Writing",
        "Management",
        "Problem solving",
        "Creativity",
        "Other"
    ]

    static let defaultInterests: [String] = [
        "Government administration",
        "Banking",
        "Defence",
        "Intelligence and investigation",
        "Railways",
        "Public sector undertakings",
        "IT",
        "Non-IT corporate jobs",
        "Finance",
        "Operations",
        "Research",
        "Business analysis",
        "Cybersecurity",
        "Technology",
        "Management",
        "Teaching",
        "Other"
    ]

    static let defaultOrganisations: [String] = [
        "UPSC",
        "SSC",
        "TNPSC",
        "Puducherry Recruitment",
        "RRB",
        "IBPS",
        "AFCAT",
        "TCS NQT",
        "Infosys",
        "Wipro",
        "Accenture",
        "Cognizant",
        "Other"
    ]

    static let defaultJobDomains: [String] = [
        "Administration",
        "Banking & Finance",
        "Software & IT",
        "Cybersecurity & Networking",
        "Defence & Security",
        "Railways & Transport",
        "Engineering",
        "Operations & Logistics",
        "Research & Analytics",
        "Teaching & Academia",
        "Management & HR",
        "Customer & Business Services"
    ]

    static let reservationCategories: [String] = [
        "Not specified",
        "General / Unreserved",
        "OBC (Non-Creamy Layer)",
        "BC / MBC",
        "EWS",
        "SC",
        "ST",
        "PwBD"
    ]
}
