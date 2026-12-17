//
//  Theme.swift
//  prj3_Friends_App
//
//  Editorial look in the spirit of Hinge and Timeleft: warm paper, ink,
//  a serif headline, sharp corners and one restrained accent (the
//  apartment-door purple). Light and dark mode.
//

import SwiftUI

enum Theme {
    static let paper = dynamic(light: 0xF5F1EA, dark: 0x141210)
    static let ink = dynamic(light: 0x1C1A17, dark: 0xF2EDE4)
    static let secondaryInk = dynamic(light: 0x6B645B, dark: 0xA39B90)
    static let line = dynamic(light: 0xD9D2C6, dark: 0x3A352F)
    static let accent = dynamic(light: 0x4B2E6B, dark: 0xB79BDB)
    static let danger = dynamic(light: 0xA3221B, dark: 0xF07167)

    /// Serif headline (New York)
    static func headline(_ size: CGFloat) -> Font { .system(size: size, weight: .regular, design: .serif) }
    /// Small spaced capitals above a headline
    static let eyebrow = Font.system(size: 12, weight: .semibold)
    static let body = Font.system(size: 17)

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// Plain paper background for the start screens.
struct PaperBackground: View {
    var body: some View {
        Theme.paper.ignoresSafeArea()
    }
}

/// Episode label and serif headline, e.g. "EPISODE 1" / "The one where you find your friends".
struct EpisodeHeader: View {
    let episode: String
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(episode.uppercased())
                .font(Theme.eyebrow)
                .tracking(1.8)
                .foregroundStyle(Theme.accent)
            Text(title)
                .font(Theme.headline(40))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(Theme.body)
                    .foregroundStyle(Theme.secondaryInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct InkButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(kind == .primary ? Theme.paper : Theme.ink)
            .background(kind == .primary ? Theme.ink : Color.clear)
            .overlay(Rectangle().strokeBorder(Theme.ink, lineWidth: kind == .primary ? 0 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 2))
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.35)
    }
}

/// Label above an underlined input, as in editorial forms.
struct UnderlineField: View {
    let label: String
    @Binding var text: String
    var isSecure = false
    var contentType: UITextContentType? = nil
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label.uppercased())
                .font(Theme.eyebrow)
                .tracking(1.2)
                .foregroundStyle(Theme.secondaryInk)
            SwiftUI.Group {
                if isSecure {
                    SecureField("", text: $text)
                } else {
                    TextField("", text: $text)
                }
            }
            .font(.system(size: 19))
            .foregroundStyle(Theme.ink)
            .textContentType(contentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .focused($focused)
            .frame(minHeight: 36)
            .accessibilityLabel(label)
            Rectangle()
                .fill(focused ? Theme.ink : Theme.line)
                .frame(height: focused ? 2 : 1)
        }
    }
}

/// Error line under a form.
struct FormError: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Theme.danger)
    }
}
