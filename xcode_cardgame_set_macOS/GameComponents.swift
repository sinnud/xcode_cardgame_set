import SwiftUI

enum GameLayoutMetrics {
    static let portraitColumnCount = 4
    static let landscapeRowCount = 3
    static let initialCardCount = portraitColumnCount * landscapeRowCount
    static let landscapeCardSpacing: CGFloat = 8
    static let landscapeSectionSpacing: CGFloat = 12
    static let landscapeHorizontalInset: CGFloat = 12
    static let minimumLandscapeCardWidth: CGFloat = 36
    static let maximumLandscapeSelectionWidth: CGFloat = 180
    static let landscapeSelectionWidthRatio: CGFloat = 0.3
    static let landscapeVerticalCardInset: CGFloat = 94

    static func columnCount(for cardCount: Int, isLandscape: Bool) -> Int {
        guard isLandscape else { return portraitColumnCount }
        return max(portraitColumnCount, (cardCount + landscapeRowCount - 1) / landscapeRowCount)
    }

    static func selectionWidth(for availableWidth: CGFloat) -> CGFloat {
        min(maximumLandscapeSelectionWidth, availableWidth * landscapeSelectionWidthRatio)
    }

    static func landscapeCardWidth(
        containerSize: CGSize,
        selectionWidth: CGFloat,
        columnCount: Int
    ) -> CGFloat {
        let availableBoardWidth = containerSize.width
            - 2 * landscapeHorizontalInset
            - selectionWidth
            - landscapeSectionSpacing
        let widthLimited = (
            availableBoardWidth - CGFloat(columnCount - 1) * landscapeCardSpacing
        ) / CGFloat(columnCount)
        let heightLimited = max(
            minimumLandscapeCardWidth,
            (containerSize.height - landscapeVerticalCardInset) / 4
        )
        return max(minimumLandscapeCardWidth, min(heightLimited, widthLimited))
    }

    static func landscapeBoardWidth(cardWidth: CGFloat, columnCount: Int) -> CGFloat {
        cardWidth * CGFloat(columnCount) + CGFloat(columnCount - 1) * landscapeCardSpacing
    }

    static func landscapeSymbolSize(cardWidth: CGFloat) -> CGFloat {
        max(14, min(22, cardWidth / 3 - 5))
    }
}

enum GamePalette {
    static let primary = Color(red: 0.12, green: 0.39, blue: 0.31)
    static let heading = Color(red: 0.11, green: 0.23, blue: 0.19)
    static let selectedCard = Color(red: 0.82, green: 0.91, blue: 0.97)
    static let selectedBorder = Color(red: 0.10, green: 0.42, blue: 0.70)
    static let hintCard = Color(red: 1.0, green: 0.953, blue: 0.631)
    static let hintBorder = Color(red: 0.878, green: 0.659, blue: 0.0)
    static let hintGlow = Color(red: 1.0, green: 0.757, blue: 0.027)
    static let hintTint = Color(red: 0.76, green: 0.52, blue: 0.0)
    static let cardBorder = Color(red: 0.79, green: 0.82, blue: 0.80)
    static let selectionBackground = Color.white.opacity(0.45)
    static let backgroundTop = Color(red: 0.94, green: 0.97, blue: 0.95)
    static let backgroundBottom = Color(red: 0.85, green: 0.91, blue: 0.88)
}

struct GameHeader: View {
    let score: Int
    let playedCount: Int
    let remainingGiveUps: Int
    let canGiveUp: Bool
    let remainingHints: Int
    let canHint: Bool
    let isLandscape: Bool
    @Binding var selectedLanguageIdentifier: String
    let onHelp: () -> Void
    let onGiveUp: () -> Void
    let onHint: () -> Void

    var body: some View {
        if isLandscape {
            HStack(spacing: 8) {
                Text("SET Card Game")
                    .font(.headline.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(GamePalette.heading)

                HelpButton(isLandscape: true, action: onHelp)
                ScoreBadge(title: "Score", value: String(score), symbol: "star.fill")
                ScoreBadge(title: "Played", value: String(playedCount), symbol: "checkmark.circle.fill")
                LanguageMenu(selectedLanguageIdentifier: $selectedLanguageIdentifier)
                HintButton(remaining: remainingHints, canHint: canHint, action: onHint)
                GiveUpButton(remaining: remainingGiveUps, canGiveUp: canGiveUp, isLandscape: true, action: onGiveUp)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
        } else {
            VStack(spacing: 14) {
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("SET Card Game")
                            .font(.largeTitle.bold())
                            .foregroundStyle(GamePalette.heading)
                        Text("Find three cards that fit the rules")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 8)
                    LanguageMenu(selectedLanguageIdentifier: $selectedLanguageIdentifier)
                    HelpButton(isLandscape: false, action: onHelp)
                }

                HStack(spacing: 8) {
                    ScoreBadge(title: "Score", value: String(score), symbol: "star.fill")
                    ScoreBadge(title: "Played", value: String(playedCount), symbol: "checkmark.circle.fill")
                    Spacer(minLength: 0)
                    HintButton(remaining: remainingHints, canHint: canHint, action: onHint)
                    GiveUpButton(remaining: remainingGiveUps, canGiveUp: canGiveUp, isLandscape: false, action: onGiveUp)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 14)
            .background(.regularMaterial)
        }
    }
}

private struct LanguageMenu: View {
    @Binding var selectedLanguageIdentifier: String

    var body: some View {
        Menu {
            languageOption(identifier: "system") {
                Text("System Default")
            }
            Divider()
            languageOption(identifier: "en") {
                Text(verbatim: "English")
            }
            languageOption(identifier: "zh-Hans") {
                Text(verbatim: "简体中文")
            }
            languageOption(identifier: "zh-Hant") {
                Text(verbatim: "繁體中文")
            }
            languageOption(identifier: "ja") {
                Text(verbatim: "日本語")
            }
        } label: {
            Image(systemName: "globe")
                .font(.title3)
                .foregroundStyle(GamePalette.primary)
                .frame(width: 38, height: 38)
                .background(.white.opacity(0.8), in: Circle())
        }
        .accessibilityLabel("Language")
    }

    private func languageOption<Title: View>(
        identifier: String,
        @ViewBuilder title: () -> Title
    ) -> some View {
        Button {
            selectedLanguageIdentifier = identifier
        } label: {
            if selectedLanguageIdentifier == identifier {
                Label {
                    title()
                } icon: {
                    Image(systemName: "checkmark")
                }
            } else {
                title()
            }
        }
    }
}

private struct HelpButton: View {
    let isLandscape: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "questionmark.circle.fill")
                .font(isLandscape ? .title3 : .title2)
                .foregroundStyle(GamePalette.primary)
                .frame(width: isLandscape ? 38 : 44, height: isLandscape ? 38 : 44)
                .background(.white.opacity(0.8), in: Circle())
        }
        .accessibilityLabel("Help and rules")
    }
}

private struct HintButton: View {
    let remaining: Int
    let canHint: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Hint · \(remaining)", systemImage: "lightbulb.fill")
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .buttonStyle(.borderedProminent)
        .tint(GamePalette.hintTint)
        .disabled(!canHint)
    }
}

private struct GiveUpButton: View {
    let remaining: Int
    let canGiveUp: Bool
    let isLandscape: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            if isLandscape {
                HStack(spacing: 5) {
                    Label("Give Up", systemImage: "plus.circle.fill")
                    Text(remaining, format: .number)
                }
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            } else {
                Label("Give Up · \(remaining)", systemImage: "plus.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(GamePalette.primary)
        .disabled(!canGiveUp)
    }
}

private struct ScoreBadge: View {
    let title: LocalizedStringResource
    let value: String
    let symbol: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(GamePalette.primary)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)
            }
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(.white.opacity(0.8), in: Capsule())
    }
}

struct SelectionPanel: View {
    let selectedCards: [SetCard]
    let isLandscape: Bool
    let symbolSize: CGFloat

    var body: some View {
        if isLandscape {
            GeometryReader { geometry in
                let selectedSymbolSize = max(10, min(22, (geometry.size.height - 18) / 12))

                HStack(spacing: 8) {
                    VStack(spacing: 8) {
                        Text("Your selection")
                            .font(.headline)
                            .foregroundStyle(GamePalette.heading)
                        selectionCount
                    }
                    .fixedSize()
                    .rotationEffect(.degrees(-90))
                    .frame(width: 40, height: geometry.size.height - 20)

                    VStack(spacing: 6) {
                        ForEach(0..<3, id: \.self) { position in
                            SelectionSlot(card: card(at: position), symbolSize: selectedSymbolSize)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .padding(10)
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
            .background(GamePalette.selectionBackground, in: RoundedRectangle(cornerRadius: 18))
        } else {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Your selection")
                        .font(.headline)
                        .foregroundStyle(GamePalette.heading)
                    Spacer()
                    selectionCount
                }

                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { position in
                        SelectionSlot(card: card(at: position), symbolSize: symbolSize)
                    }
                }
            }
            .padding(14)
            .background(GamePalette.selectionBackground, in: RoundedRectangle(cornerRadius: 18))
        }
    }

    private var selectionCount: some View {
        HStack(spacing: 3) {
            Text(selectedCards.count, format: .number)
            Text("of 3")
        }
        .font(isLandscape ? .caption.weight(.medium) : .subheadline.weight(.medium))
        .foregroundStyle(.secondary)
        .lineLimit(1)
    }

    private func card(at position: Int) -> SetCard? {
        guard selectedCards.indices.contains(position) else { return nil }
        return selectedCards[position]
    }
}

struct SelectionSlot: View {
    let card: SetCard?
    let symbolSize: CGFloat

    var body: some View {
        if let card {
            SetCardFace(card: card, symbolSize: symbolSize)
        } else {
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.55))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.black.opacity(0.10), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                }
                .overlay {
                    Image(systemName: "plus")
                        .foregroundStyle(.tertiary)
                }
                .aspectRatio(0.75, contentMode: .fit)
        }
    }
}
