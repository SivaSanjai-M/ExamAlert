import SwiftUI
import UIKit

enum AppPalette {
    // Primary calm indigo/sapphire brand accent (adapts smoothly in dark mode)
    static let primary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.42, green: 0.59, blue: 1.00, alpha: 1.0)
            : UIColor(red: 0.16, green: 0.35, blue: 0.78, alpha: 1.0)
    })

    // Category Colors — clear visual separation without rainbow clutter
    static let government = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.42, green: 0.62, blue: 1.00, alpha: 1.0)
            : UIColor(red: 0.13, green: 0.34, blue: 0.74, alpha: 1.0)
    })

    static let exam = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.99, green: 0.70, blue: 0.28, alpha: 1.0)
            : UIColor(red: 0.85, green: 0.47, blue: 0.06, alpha: 1.0)
    })

    static let corporate = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.30, green: 0.82, blue: 0.67, alpha: 1.0)
            : UIColor(red: 0.06, green: 0.56, blue: 0.45, alpha: 1.0)
    })

    // Semantic Match Status Colors
    static let matchStrong = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.28, green: 0.82, blue: 0.49, alpha: 1.0)
            : UIColor(red: 0.09, green: 0.56, blue: 0.27, alpha: 1.0)
    })

    static let matchPotential = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.42, green: 0.65, blue: 1.00, alpha: 1.0)
            : UIColor(red: 0.14, green: 0.40, blue: 0.82, alpha: 1.0)
    })

    static let matchConditional = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1.00, green: 0.73, blue: 0.28, alpha: 1.0)
            : UIColor(red: 0.79, green: 0.45, blue: 0.02, alpha: 1.0)
    })

    static let matchUnknown = Color.secondary

    static let matchIneligible = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1.00, green: 0.43, blue: 0.42, alpha: 1.0)
            : UIColor(red: 0.78, green: 0.18, blue: 0.18, alpha: 1.0)
    })

    // Surfaces
    static let groupedBackground = Color(uiColor: .systemGroupedBackground)
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    static let elevatedSurface = Color(uiColor: .tertiarySystemGroupedBackground)
    static let subtleSeparator = Color(uiColor: .separator).opacity(0.35)
}

enum AppSpacing {
    static let xs: CGFloat = 6
    static let sm: CGFloat = 10
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 28
    static let cardRadius: CGFloat = 18
    static let chipRadius: CGFloat = 12
}

enum AppAnimation {
    static let snappy = Animation.spring(response: 0.34, dampingFraction: 0.78)
    static let gentle = Animation.spring(response: 0.48, dampingFraction: 0.86)
    static let quick = Animation.easeInOut(duration: 0.2)
}

// MARK: - Reusable View Modifiers

struct SurfaceCardModifier: ViewModifier {
    var padding: CGFloat = AppSpacing.md
    var cornerRadius: CGFloat = AppSpacing.cardRadius

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppPalette.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(AppPalette.subtleSeparator, lineWidth: 0.6)
            )
    }
}

struct PressableScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

struct PrimaryCTAButtonStyle: ButtonStyle {
    var isDisabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .padding(.horizontal, 18)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isDisabled ? Color.secondary.opacity(0.4) : AppPalette.primary)
            )
            .scaleEffect(configuration.isPressed && !isDisabled ? 0.98 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

extension View {
    func surfaceCard(padding: CGFloat = AppSpacing.md, cornerRadius: CGFloat = AppSpacing.cardRadius) -> some View {
        modifier(SurfaceCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}
