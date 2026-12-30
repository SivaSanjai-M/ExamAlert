import Foundation

/// Pure, deterministic eligibility evaluation engine.
/// Never guarantees selection or invents unstated eligibility criteria.
enum EligibilityEngine {

    static func evaluate(
        profile: UserProfileSnapshot,
        opportunity: OpportunitySnapshot,
        asOf defaultReferenceDate: Date = Date()
    ) -> EligibilityEvaluationResult {
        var checks: [EligibilityCheckItem] = []
        var caveats: [String] = []
        var manualItems: [String] = []
        var hasDisqualifier = false
        var hasCondition = false
        var hasInsufficientInfo = false

        let primaryEdu = profile.primaryEducation
        let userLevel = primaryEdu?.level ?? profile.highestQualification

        // 1. Qualification Level & Graduation Status
        if let requiredLevel = opportunity.requiredMinQualification {
            if userLevel.rank < requiredLevel.rank {
                hasDisqualifier = true
                checks.append(EligibilityCheckItem(
                    criterion: "Education",
                    outcome: .notMet,
                    explanation: "Requires \(requiredLevel.rawValue); your saved qualification is \(userLevel.rawValue)."
                ))
            } else {
                let status = primaryEdu?.graduationStatus ?? .completed
                switch status {
                case .completed:
                    checks.append(EligibilityCheckItem(
                        criterion: "Education",
                        outcome: .met,
                        explanation: "Your \(userLevel.rawValue.lowercased()) matches the minimum requirement (\(requiredLevel.rawValue))."
                    ))
                case .finalYear:
                    if userLevel.rank > requiredLevel.rank {
                        checks.append(EligibilityCheckItem(
                            criterion: "Education",
                            outcome: .met,
                            explanation: "Your completed prior qualification exceeds \(requiredLevel.rawValue)."
                        ))
                    } else if opportunity.allowsFinalYear == true {
                        hasCondition = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .conditional,
                            explanation: "Final-year students appear allowed, subject to completing the degree by the official cut-off date."
                        ))
                        caveats.append("Confirm the exact proof-of-passing deadline in the official notification.")
                    } else if opportunity.allowsFinalYear == false {
                        hasDisqualifier = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .notMet,
                            explanation: "Final-year candidates are not eligible as per the stated notification criteria."
                        ))
                    } else {
                        hasCondition = true
                        hasInsufficientInfo = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .needsVerification,
                            explanation: "Your graduation status (Final Year) needs verification against the official notification."
                        ))
                        manualItems.append("Check whether final-year candidates are permitted by the cut-off date.")
                    }
                case .awaitingResults:
                    if userLevel.rank > requiredLevel.rank {
                        checks.append(EligibilityCheckItem(
                            criterion: "Education",
                            outcome: .met,
                            explanation: "Your completed qualification exceeds \(requiredLevel.rawValue)."
                        ))
                    } else if opportunity.allowsAwaitingResults == true {
                        hasCondition = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .conditional,
                            explanation: "Candidates awaiting final results appear allowed, subject to provisional verification."
                        ))
                    } else if opportunity.allowsAwaitingResults == false {
                        hasDisqualifier = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .notMet,
                            explanation: "Final results must already be declared as of the notification cut-off date."
                        ))
                    } else {
                        hasCondition = true
                        hasInsufficientInfo = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .needsVerification,
                            explanation: "You are awaiting final results — verify the required result declaration date."
                        ))
                        manualItems.append("Verify result declaration cut-off date.")
                    }
                case .currentlyStudying:
                    if userLevel.rank > requiredLevel.rank {
                        checks.append(EligibilityCheckItem(
                            criterion: "Education",
                            outcome: .met,
                            explanation: "Your earlier completed qualification meets \(requiredLevel.rawValue)."
                        ))
                    } else {
                        hasDisqualifier = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .notMet,
                            explanation: "You are currently pursuing \(userLevel.rawValue); most recruitments require a completed qualification or eligible final year."
                        ))
                    }
                case .discontinued:
                    if userLevel.rank > requiredLevel.rank {
                        checks.append(EligibilityCheckItem(
                            criterion: "Education",
                            outcome: .conditional,
                            explanation: "Your discontinued programme is above the minimum, so verify your highest completed qualification."
                        ))
                        hasCondition = true
                    } else {
                        hasDisqualifier = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Graduation Status",
                            outcome: .notMet,
                            explanation: "This qualification is marked discontinued and may not satisfy the requirement."
                        ))
                    }
                }
            }
        } else {
            hasInsufficientInfo = true
            checks.append(EligibilityCheckItem(
                criterion: "Education",
                outcome: .needsVerification,
                explanation: "Educational requirement is not yet specified. Read the official notification to confirm."
            ))
            manualItems.append("Minimum educational qualification.")
        }

        // 2. Subject / Branch check
        if !opportunity.requiredSubjects.isEmpty {
            let userSubjectText = [primaryEdu?.degreeName, primaryEdu?.branchOrSubject]
                .compactMap { $0?.lowercased() }
                .joined(separator: " ")
            if userSubjectText.trimmingCharacters(in: .whitespaces).isEmpty {
                hasCondition = true
                checks.append(EligibilityCheckItem(
                    criterion: "Degree / Branch",
                    outcome: .needsVerification,
                    explanation: "Requires specific subject(s): \(opportunity.requiredSubjects.joined(separator: ", ")). Add your branch in Profile."
                ))
                manualItems.append("Specific degree/branch requirement.")
            } else {
                let matched = opportunity.requiredSubjects.contains { req in
                    let normalized = req.lowercased()
                    return normalized == "any" || userSubjectText.contains(normalized)
                }
                if matched {
                    checks.append(EligibilityCheckItem(
                        criterion: "Degree / Branch",
                        outcome: .met,
                        explanation: "Your degree/branch aligns with the stated subject requirement."
                    ))
                } else {
                    hasCondition = true
                    checks.append(EligibilityCheckItem(
                        criterion: "Degree / Branch",
                        outcome: .conditional,
                        explanation: "Notification lists: \(opportunity.requiredSubjects.joined(separator: ", ")). Verify equivalence for your branch."
                    ))
                    manualItems.append("Confirm whether your branch (\(primaryEdu?.branchOrSubject ?? "saved degree")) is treated as equivalent.")
                }
            }
        }

        // 3. Age check (respecting official cut-off date when published)
        if opportunity.minAge != nil || opportunity.maxAge != nil {
            if let dob = profile.dateOfBirth {
                let reference = opportunity.ageCutOffDate ?? defaultReferenceDate
                let referenceNote = opportunity.ageCutOffDate.map { "as of \(DateFormatting.shortDate.string(from: $0))" } ?? "as of today"
                let ageCheck = AgeCalculator.isWithinRange(
                    dateOfBirth: dob,
                    minAge: opportunity.minAge,
                    maxAge: opportunity.maxAge,
                    asOf: reference
                )
                switch ageCheck {
                case .withinRange(let actualAge):
                    let rangeText = formattedAgeRange(min: opportunity.minAge, max: opportunity.maxAge)
                    checks.append(EligibilityCheckItem(
                        criterion: "Age",
                        outcome: .met,
                        explanation: "Your age (\(actualAge) years \(referenceNote)) appears to fall within the published range (\(rangeText))."
                    ))
                case .belowMinimum(let actualAge, let minAge):
                    hasDisqualifier = true
                    checks.append(EligibilityCheckItem(
                        criterion: "Age",
                        outcome: .notMet,
                        explanation: "Your age (\(actualAge) years \(referenceNote)) is below the minimum age of \(minAge)."
                    ))
                case .aboveMaximum(let actualAge, let maxAge):
                    if let relaxation = opportunity.ageRelaxationNote, !relaxation.isEmpty {
                        hasCondition = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Age",
                            outcome: .conditional,
                            explanation: "Your age (\(actualAge) years \(referenceNote)) exceeds \(maxAge), but relaxation rules may apply."
                        ))
                        caveats.append("Age relaxation: \(relaxation)")
                        manualItems.append("Confirm category/ex-servicemen/other age relaxation rules in the official PDF.")
                    } else if !profile.reservationCategory.isEmpty && profile.reservationCategory.lowercased() != "general" && profile.reservationCategory.lowercased() != "unreserved" {
                        hasCondition = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Age",
                            outcome: .conditional,
                            explanation: "Your age (\(actualAge) years \(referenceNote)) exceeds the unreserved max (\(maxAge)). Verify category relaxation."
                        ))
                        manualItems.append("Check age relaxation for \(profile.reservationCategory) in the official notification.")
                    } else {
                        hasDisqualifier = true
                        checks.append(EligibilityCheckItem(
                            criterion: "Age",
                            outcome: .notMet,
                            explanation: "Your age (\(actualAge) years \(referenceNote)) exceeds the stated maximum age of \(maxAge)."
                        ))
                    }
                case .invalidDOB:
                    hasInsufficientInfo = true
                    checks.append(EligibilityCheckItem(
                        criterion: "Age",
                        outcome: .needsVerification,
                        explanation: "Saved date of birth appears invalid. Please update it in your profile."
                    ))
                }
                if opportunity.ageCutOffDate == nil {
                    caveats.append("No official age cut-off date is stored; age was checked as of today.")
                }
            } else {
                hasInsufficientInfo = true
                checks.append(EligibilityCheckItem(
                    criterion: "Age",
                    outcome: .needsVerification,
                    explanation: "Add your date of birth in Profile to check the \(formattedAgeRange(min: opportunity.minAge, max: opportunity.maxAge)) age range."
                ))
                manualItems.append("Age limit (\(formattedAgeRange(min: opportunity.minAge, max: opportunity.maxAge))).")
            }
        } else {
            hasInsufficientInfo = true
            checks.append(EligibilityCheckItem(
                criterion: "Age",
                outcome: .needsVerification,
                explanation: "Age range is not specified yet. Verify the official notification."
            ))
            manualItems.append("Published age range and cut-off date.")
        }

        // 4. State / Domicile check
        let normalizedEligibleStates = opportunity.eligibleStates
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if !normalizedEligibleStates.isEmpty && !normalizedEligibleStates.contains(where: { $0.caseInsensitiveCompare("All India") == .orderedSame }) {
            let userStates = [profile.domicileState, profile.state]
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }

            if userStates.isEmpty {
                hasCondition = true
                checks.append(EligibilityCheckItem(
                    criterion: "Location / Domicile",
                    outcome: .needsVerification,
                    explanation: "Restricted to \(normalizedEligibleStates.joined(separator: ", ")). Add your state/domicile in Profile."
                ))
                manualItems.append("Domicile eligibility for \(normalizedEligibleStates.joined(separator: ", ")).")
            } else if userStates.contains(where: { us in
                normalizedEligibleStates.contains(where: { $0.caseInsensitiveCompare(us) == .orderedSame })
            }) {
                checks.append(EligibilityCheckItem(
                    criterion: "Location / Domicile",
                    outcome: .met,
                    explanation: "Your state/domicile matches the listed region (\(normalizedEligibleStates.joined(separator: ", ")))."
                ))
                if opportunity.domicileRequired == true {
                    manualItems.append("Keep a valid domicile/residence certificate ready for verification.")
                }
            } else if opportunity.domicileRequired == true {
                hasDisqualifier = true
                checks.append(EligibilityCheckItem(
                    criterion: "Domicile",
                    outcome: .notMet,
                    explanation: "Requires domicile in \(normalizedEligibleStates.joined(separator: ", ")). Your domicile eligibility does not appear to match."
                ))
            } else {
                hasCondition = true
                checks.append(EligibilityCheckItem(
                    criterion: "Location / Domicile",
                    outcome: .conditional,
                    explanation: "Your domicile eligibility needs manual verification for \(normalizedEligibleStates.joined(separator: ", "))."
                ))
                manualItems.append("Verify whether other-state candidates can apply under unreserved rules.")
            }
        }

        // 5. Skills & Interests Alignment (informational, never disqualifying)
        let profileSkillSet = Set(profile.skills.map { $0.lowercased() })
        let matchedSkills = opportunity.requiredSkills.filter { profileSkillSet.contains($0.lowercased()) }
        if !opportunity.requiredSkills.isEmpty {
            if matchedSkills.isEmpty {
                checks.append(EligibilityCheckItem(
                    criterion: "Skills",
                    outcome: .needsVerification,
                    explanation: "Lists skills such as \(opportunity.requiredSkills.prefix(3).joined(separator: ", "))."
                ))
            } else {
                checks.append(EligibilityCheckItem(
                    criterion: "Skills",
                    outcome: .met,
                    explanation: "Aligns with your skills: \(matchedSkills.joined(separator: ", "))."
                ))
            }
        }

        let profileInterestSet = Set(profile.interests.map { $0.lowercased() })
        let matchedInterests = opportunity.relatedInterests.filter { profileInterestSet.contains($0.lowercased()) }
        if !matchedInterests.isEmpty {
            checks.append(EligibilityCheckItem(
                criterion: "Interests",
                outcome: .met,
                explanation: "Matches your interests: \(matchedInterests.joined(separator: ", "))."
            ))
        }

        // 6. Mandatory Conditions note
        if let note = opportunity.mandatoryConditionsNote, !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            hasCondition = true
            caveats.append(note)
            manualItems.append("Mandatory condition: \(note)")
        }

        // Determine final status (honest, never arbitrary %)
        let finalStatus: EligibilityMatchStatus
        let summary: String

        if hasDisqualifier {
            finalStatus = .doesNotMeetCriteria
            summary = "Based on saved criteria, one or more stated requirements are not met. Verify exceptions in the official notification."
        } else if opportunity.requiredMinQualification == nil && opportunity.minAge == nil && opportunity.maxAge == nil {
            finalStatus = .insufficientInformation
            summary = "Not enough official criteria are stored yet. Review the official notification PDF before deciding."
        } else if hasCondition {
            finalStatus = .matchWithConditions
            summary = "You appear broadly aligned, but some conditions need manual verification against the official notification."
        } else if hasInsufficientInfo {
            finalStatus = .insufficientInformation
            summary = "Some eligibility details are missing from either your profile or the notification."
        } else {
            let hasStrongAffinity = !matchedSkills.isEmpty
                || !matchedInterests.isEmpty
                || profile.preferredOrganisations.contains(where: { opportunity.organisation.localizedCaseInsensitiveContains($0) })
            if hasStrongAffinity {
                finalStatus = .strongMatch
                summary = "Your profile aligns closely with the stated criteria and preferences. Always verify the official notification."
            } else {
                finalStatus = .potentialMatch
                summary = "You appear to meet the core stated criteria. Review full details in the official notification."
            }
        }

        return EligibilityEvaluationResult(
            status: finalStatus,
            summary: summary,
            checks: checks,
            caveats: caveats,
            manualVerificationItems: manualItems
        )
    }

    private static func formattedAgeRange(min: Int?, max: Int?) -> String {
        switch (min, max) {
        case let (low?, high?): "\(low)–\(high) years"
        case let (low?, nil): "\(low)+ years"
        case let (nil, high?): "Up to \(high) years"
        case (nil, nil): "Not specified"
        }
    }
}
