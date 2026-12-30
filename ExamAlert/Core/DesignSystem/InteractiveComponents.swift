import SwiftUI

// MARK: - Selectable Chip

struct SelectableChip: View {
    let title: String
    var systemImage: String? = nil
    let isSelected: Bool
    var tint: Color = AppPalette.primary
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption.weight(.semibold))
                }
                Text(title)
                    .font(.subheadline.weight(isSelected ? .semibold : .regular))
                    .lineLimit(1)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption2.weight(.bold))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            .foregroundStyle(isSelected ? .white : .primary)
            .background(
                Capsule(style: .continuous)
                    .fill(isSelected ? tint : AppPalette.cardBackground)
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(isSelected ? tint : AppPalette.subtleSeparator, lineWidth: isSelected ? 0 : 0.8)
            )
        }
        .buttonStyle(PressableScaleButtonStyle())
        .sensoryFeedback(.selection, trigger: isSelected)
        .animation(AppAnimation.snappy, value: isSelected)
    }
}

// MARK: - Adaptive Wrapping Flow Layout (iOS 17 Layout protocol)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + lineSpacing
                lineHeight = 0
            }
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : currentX, height: currentY + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX && currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + lineSpacing
                lineHeight = 0
            }
            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                proposal: ProposedViewSize(width: size.width, height: size.height)
            )
            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}

// MARK: - Status & Category Badges

struct MatchStatusBadge: View {
    let status: EligibilityMatchStatus
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.systemImage)
                .font(compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
            Text(compact ? status.shortLabel : status.displayName)
                .font(compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
                .lineLimit(1)
        }
        .foregroundStyle(status.color)
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 4 : 5)
        .background(
            Capsule(style: .continuous)
                .fill(status.color.opacity(0.13))
        )
    }
}

struct CategoryPill: View {
    let category: OpportunityCategory

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: category.systemImage)
                .font(.caption2.weight(.semibold))
            Text(category.shortName)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
        }
        .foregroundStyle(category.tintColor)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule(style: .continuous)
                .fill(category.tintColor.opacity(0.12))
        )
    }
}

struct DeadlinePill: View {
    let date: Date?

    var body: some View {
        let label = DateFormatting.relativeDeadlineLabel(for: date)
        let tint = urgencyColor
        HStack(spacing: 4) {
            Image(systemName: urgencyIcon)
                .font(.caption2.weight(.semibold))
            Text(label)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule(style: .continuous)
                .fill(tint.opacity(0.12))
        )
    }

    private var urgencyColor: Color {
        guard let date else { return .secondary }
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 99
        if days < 0 { return .secondary }
        if days <= 3 { return .red }
        if days <= 7 { return .orange }
        return AppPalette.primary
    }

    private var urgencyIcon: String {
        guard let date else { return "calendar" }
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: date)
        ).day ?? 99
        if days < 0 { return "clock.badge.xmark" }
        if days <= 7 { return "alarm.fill" }
        return "calendar"
    }
}

// MARK: - Section Header

struct SectionHeaderRow: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title3.weight(.bold))
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppPalette.primary)
            }
        }
    }
}

// MARK: - Circular Progress Ring (used for Profile Completeness, NOT match %)

struct ProgressRingView: View {
    let fraction: Double
    var lineWidth: CGFloat = 6
    var size: CGFloat = 46
    var tint: Color = AppPalette.primary
    var centerLabel: String? = nil

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.16), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.02, min(1.0, fraction)))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(AppAnimation.gentle, value: fraction)
            if let centerLabel {
                Text(centerLabel)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(tint)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Icon Badge

struct RoundedIconBadge: View {
    let systemImage: String
    let tint: Color
    var size: CGFloat = 38

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(tint.opacity(0.14))
            Image(systemName: systemImage)
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(tint)
        }
        .frame(width: size, height: size)
    }
}
