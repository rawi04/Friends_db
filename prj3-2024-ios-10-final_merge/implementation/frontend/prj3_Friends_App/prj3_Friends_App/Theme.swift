//
//  Theme.swift
//  prj3_Friends_App
//
//  90s sitcom look: purple door, yellow peephole frame, orange couch,
//  coffee house cream. Drawn in code, so it needs no image assets.
//

import SwiftUI

enum Theme {
    static let purple = Color(red: 0.353, green: 0.239, blue: 0.541)      // #5A3D8A
    static let purpleDeep = Color(red: 0.247, green: 0.157, blue: 0.4)    // #3F2866
    static let yellow = Color(red: 0.949, green: 0.757, blue: 0.306)      // #F2C14E
    static let orange = Color(red: 0.71, green: 0.282, blue: 0.102)       // #B5481A
    static let couch = Color(red: 0.871, green: 0.478, blue: 0.243)       // #DE7A3E
    static let cream = Color(red: 0.969, green: 0.937, blue: 0.882)       // #F7EFE1
    static let ink = Color(red: 0.165, green: 0.102, blue: 0.071)         // #2A1A12
    static let dotRed = Color(red: 0.843, green: 0.149, blue: 0.239)
    static let dotBlue = Color(red: 0.122, green: 0.435, blue: 0.82)

    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
    static func hand(_ size: CGFloat) -> Font { .custom("Noteworthy-Bold", size: size) }
    static func typewriter(_ size: CGFloat) -> Font { .custom("AmericanTypewriter", size: size) }
}

/// Purple wall with faint wallpaper stripes, used behind the start screens.
struct SitcomBackground: View {
    var body: some View {
        LinearGradient(colors: [Theme.purple, Theme.purpleDeep], startPoint: .top, endPoint: .bottom)
            .overlay(
                HStack(spacing: 22) {
                    ForEach(0..<30, id: \.self) { _ in
                        Rectangle().fill(Color.white.opacity(0.04)).frame(width: 2)
                    }
                }
            )
            .ignoresSafeArea()
    }
}

/// "THE • ONE • WHERE …" style title with coloured dots between the words.
struct EpisodeTitle: View {
    let words: [String]
    var size: CGFloat = 34

    var body: some View {
        let dots = [Theme.dotRed, Theme.dotBlue, Theme.yellow]
        FlowLayout(spacing: 8) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                HStack(spacing: 8) {
                    Text(word.uppercased())
                        .font(Theme.display(size))
                        .foregroundStyle(index == words.count - 1 ? Theme.yellow : Color.white)
                    if index < words.count - 1 {
                        Circle().fill(dots[index % dots.count]).frame(width: size / 5, height: size / 5)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(words.joined(separator: " "))
        .accessibilityAddTraits(.isHeader)
    }
}

/// Wraps its children onto new lines like text.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (index, origin) in arrange(proposal: proposal, subviews: subviews).origins.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (origins: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var origins: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0, width: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += lineHeight + spacing / 2
                lineHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
            width = max(width, x - spacing)
        }
        return (origins, CGSize(width: width, height: y + lineHeight))
    }
}

/// The orange couch, drawn with shapes.
struct CouchView: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 18).fill(Theme.orange).frame(height: 56).offset(y: -30)
            HStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 14).fill(Theme.orange.opacity(0.9)).frame(width: 40, height: 58)
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 10).fill(Theme.couch)
                    RoundedRectangle(cornerRadius: 10).fill(Theme.couch)
                }
                .frame(height: 34)
                .offset(y: 8)
                RoundedRectangle(cornerRadius: 14).fill(Theme.orange.opacity(0.9)).frame(width: 40, height: 58)
            }
        }
        .frame(width: 240, height: 100)
        .accessibilityHidden(true)
    }
}

/// The yellow oval frame from the apartment door, around any content.
struct PeepholeFrame<Content: View>: View {
    var width: CGFloat = 96
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(width: width * 0.78, height: width * 0.95)
            .clipShape(Ellipse())
            .overlay(Ellipse().strokeBorder(Theme.yellow, lineWidth: width / 13))
            .overlay(Ellipse().strokeBorder(Color(red: 0.79, green: 0.6, blue: 0.18), lineWidth: 2))
    }
}

struct SitcomButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(kind == .primary ? Theme.yellow : Theme.cream.opacity(0.14))
            .foregroundStyle(kind == .primary ? Theme.ink : Color.white)
            .overlay(Capsule().strokeBorder(kind == .primary ? .clear : Theme.yellow.opacity(0.7), lineWidth: 2))
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Cream input field with a label above it, so the hint never disappears.
struct SitcomField: View {
    let label: String
    @Binding var text: String
    var isSecure = false
    var contentType: UITextContentType? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.cream)
            SwiftUI.Group {
                if isSecure {
                    SecureField(label, text: $text)
                } else {
                    TextField(label, text: $text)
                }
            }
            .textContentType(contentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .padding(14)
            .frame(minHeight: 50)
            .background(Theme.cream)
            .foregroundStyle(Theme.ink)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}
