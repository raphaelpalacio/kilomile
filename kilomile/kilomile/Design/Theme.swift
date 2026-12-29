import SwiftUI

// MARK: - Colors
// Values come straight from the Kilomile Figma file (no Figma variables are defined there).
// The app is dark-only; `kilomileApp` forces `.dark`.

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    static let kmBackground = Color(hex: 0x0E100F)
    static let kmSurface = Color(hex: 0x1A1E1B)
    static let kmSurfaceRaised = Color(hex: 0x222722)
    static let kmStroke = Color(hex: 0x343B35)
    static let kmText = Color(hex: 0xF4F6F1)
    static let kmTextSecondary = Color(hex: 0xA0A9A0)
    static let kmTextTertiary = Color(hex: 0x747E75)
    static let kmLime = Color(hex: 0xD1F75A)
    static let kmOnLime = Color(hex: 0x11160A)
}

extension ShapeStyle where Self == Color {
    static var kmBackground: Color { .kmBackground }
    static var kmSurface: Color { .kmSurface }
    static var kmSurfaceRaised: Color { .kmSurfaceRaised }
    static var kmStroke: Color { .kmStroke }
    static var kmText: Color { .kmText }
    static var kmTextSecondary: Color { .kmTextSecondary }
    static var kmTextTertiary: Color { .kmTextTertiary }
    static var kmLime: Color { .kmLime }
    static var kmOnLime: Color { .kmOnLime }
}

// MARK: - Typography
// Figma uses 32 / 18 / 14 / 12 (semibold + regular). Sizes are scaled with Dynamic Type.

enum KMTextStyle {
    case display      // 32 semibold
    case heading      // 18 semibold
    case body         // 14 regular
    case bodyStrong   // 14 semibold
    case caption      // 12 regular
    case label        // 12 semibold (used uppercase)
    case number       // 32 monospaced
    case numberLarge  // 48 monospaced

    var size: CGFloat {
        switch self {
        case .display, .number: 32
        case .heading: 18
        case .body, .bodyStrong: 14
        case .caption, .label: 12
        case .numberLarge: 48
        }
    }

    var weight: Font.Weight {
        switch self {
        case .display, .heading, .bodyStrong, .label: .semibold
        case .body, .caption, .number, .numberLarge: .regular
        }
    }

    var design: Font.Design {
        switch self {
        case .number, .numberLarge: .monospaced
        default: .default
        }
    }

    var relativeTo: Font.TextStyle {
        switch self {
        case .display, .number, .numberLarge: .largeTitle
        case .heading: .headline
        case .body, .bodyStrong: .subheadline
        case .caption, .label: .caption
        }
    }
}

private struct KMTextModifier: ViewModifier {
    let style: KMTextStyle
    @ScaledMetric private var size: CGFloat

    init(style: KMTextStyle) {
        self.style = style
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.relativeTo)
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: style.weight, design: style.design))
    }
}

extension View {
    func kmText(_ style: KMTextStyle, color: Color = .kmText) -> some View {
        modifier(KMTextModifier(style: style)).foregroundStyle(color)
    }
}

// MARK: - Layout

enum KM {
    static let screenPadding: CGFloat = 24
    static let cardRadius: CGFloat = 16
}

// MARK: - Shared components

struct KMPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .kmText(.bodyStrong, color: .kmOnLime)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Color.kmLime.opacity(isEnabled ? 1 : 0.35), in: .rect(cornerRadius: KM.cardRadius))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct KMSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .kmText(.bodyStrong)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: KM.cardRadius).strokeBorder(Color.kmStroke))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

extension ButtonStyle where Self == KMPrimaryButtonStyle {
    static var kmPrimary: KMPrimaryButtonStyle { KMPrimaryButtonStyle() }
}

extension ButtonStyle where Self == KMSecondaryButtonStyle {
    static var kmSecondary: KMSecondaryButtonStyle { KMSecondaryButtonStyle() }
}

/// Card surface used across the app (16pt radius, `kmSurface` fill).
struct KMCard<Content: View>: View {
    var fill: Color = .kmSurface
    var padding: CGFloat = 18
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: KM.cardRadius))
    }
}

/// Uppercase caption label, e.g. "TRAINING DAYS".
struct KMSectionLabel: View {
    let text: String
    var color: Color = .kmTextSecondary

    init(_ text: String, color: Color = .kmTextSecondary) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased()).kmText(.label, color: color)
    }
}

/// Round selection indicator used in single-choice cards.
struct KMSelectionMark: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(isSelected ? Color.kmLime : Color.kmSurface)
                .overlay(Circle().strokeBorder(isSelected ? Color.clear : Color.kmTextTertiary))
            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.kmOnLime)
            }
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}

/// Large tappable single-choice card (title + subtitle + selection mark).
struct KMChoiceCard: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title).kmText(.heading)
                    Text(subtitle).kmText(.caption, color: .kmTextSecondary)
                }
                Spacer(minLength: 8)
                KMSelectionMark(isSelected: isSelected)
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .background(isSelected ? Color.kmSurfaceRaised : Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
            .overlay(
                RoundedRectangle(cornerRadius: KM.cardRadius)
                    .strokeBorder(isSelected ? Color.kmLime : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Two-up Yes / No style answer tile.
struct KMAnswerTile: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .kmText(.bodyStrong, color: isSelected ? .kmText : .kmTextSecondary)
                .padding(.horizontal, 19)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .background(isSelected ? Color.kmSurfaceRaised : Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
                .overlay(
                    RoundedRectangle(cornerRadius: KM.cardRadius)
                        .strokeBorder(isSelected ? Color.kmLime : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Thin lime progress bar.
struct KMProgressBar: View {
    let value: Double // 0...1
    var height: CGFloat = 4

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.kmStroke)
                Capsule().fill(Color.kmLime)
                    .frame(width: proxy.size.width * max(0, min(1, value)))
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(value * 100)) percent")
    }
}

/// Logo glyph (asset: `LogoMark`).
struct KMLogoMark: View {
    var size: CGFloat = 56

    var body: some View {
        Image("LogoMark")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
