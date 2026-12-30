import SwiftUI

struct PrivacyAndSourcesView: View {
    var body: some View {
        List {
            Section("Independent Information Tool") {
                Text("ExamAlert is an independent personal discovery and tracking app. It is NOT affiliated with, endorsed by, or representing the Government of India, any State Government, Union Territory, UPSC, SSC, TNPSC, RRB, IBPS, IAF, or any private employer.")
                    .font(.subheadline)
            }

            Section("Your Privacy") {
                bulletRow("On-device storage", "All profile details, saved opportunities, applications, and notes are stored locally on your iPhone using SwiftData.")
                bulletRow("Minimal data collection", "ExamAlert does not ask for Aadhaar, PAN, passwords, OTPs, or financial details.")
                bulletRow("No automatic submissions", "ExamAlert never submits applications on your behalf. Always apply directly on the official website.")
                bulletRow("Delete anytime", "Use Settings → Delete All Local Data to wipe all stored records instantly.")
            }

            Section("Monitoring Limitations on iOS") {
                Text("iOS does not allow apps to run continuously in the background. ExamAlert uses BackgroundTasks for best-effort refresh, refreshes when you open the app, and schedules reliable local notifications for saved dates. Instant push notifications for new government announcements would require an optional future server + APNs integration.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Source Integrity") {
                Text("Websites that do not offer permitted RSS or JSON feeds are never scraped or bypassed (no CAPTCHA or login circumvention). Official portal links are provided directly for safe manual checking.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Privacy & Disclaimer")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func bulletRow(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
