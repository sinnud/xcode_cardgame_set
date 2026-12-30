import SwiftUI

private enum HintAlert {
    case noSetCanGiveUp
    case noSetCannotGiveUp
}

struct ContentView: View {
    @State private var game = SetGameModel()
    @State private var showingHelp = false
    @State private var showingResult = false
    @State private var hintAlert: HintAlert?
    @AppStorage("selectedLanguageIdentifier") private var selectedLanguageIdentifier = "system"
    @Environment(\.locale) private var systemLocale

    private var displayLocale: Locale {
        selectedLanguageIdentifier == "system"
            ? systemLocale
            : Locale(identifier: selectedLanguageIdentifier)
    }

    private var selectedCards: [SetCard] {
        game.selectedCardIDs.compactMap { game.card(withID: $0) }
    }

    var body: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height
            let selectedCardIDs = Set(game.selectedCardIDs)

            ZStack {
                LinearGradient(
                    colors: [GamePalette.backgroundTop, GamePalette.backgroundBottom],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if isLandscape {
                    LandscapeGameLayout(
                        containerSize: geometry.size,
                        cards: game.cards,
                        selectedCardIDs: selectedCardIDs,
                        hintedCardIDs: game.hintedCardIDs,
                        selectedCards: selectedCards,
                        score: game.score,
                        playedCount: game.playedCount,
                        remainingGiveUps: game.remainingGiveUps,
                        canGiveUp: game.canGiveUp,
                        remainingHints: game.remainingHints,
                        canHint: game.canHint,
                        selectedLanguageIdentifier: $selectedLanguageIdentifier,
                        onHelp: showHelp,
                        onGiveUp: { game.giveUp() },
                        onHint: requestHint,
                        onSelect: select
                    )
                } else {
                    PortraitGameLayout(
                        cards: game.cards,
                        selectedCardIDs: selectedCardIDs,
                        hintedCardIDs: game.hintedCardIDs,
                        selectedCards: selectedCards,
                        score: game.score,
                        playedCount: game.playedCount,
                        remainingGiveUps: game.remainingGiveUps,
                        canGiveUp: game.canGiveUp,
                        remainingHints: game.remainingHints,
                        canHint: game.canHint,
                        selectedLanguageIdentifier: $selectedLanguageIdentifier,
                        onHelp: showHelp,
                        onGiveUp: { game.giveUp() },
                        onHint: requestHint,
                        onSelect: select
                    )
                }
            }
            .sheet(isPresented: $showingResult) {
                if let result = game.currentResult {
                    RoundResultView(
                        result: result,
                        onContinue: {
                            showingResult = false
                            game.continueAfterRound()
                        },
                        onNewGame: {
                            showingResult = false
                            game.startNewGame()
                        }
                    )
                    .presentationDetents(
                        isLandscape ? [.height(280), .large] : [.medium, .large]
                    )
                    .presentationCompactAdaptation(isLandscape ? .none : .automatic)
                    .presentationPlacement(isLandscape ? .trailing : .automatic)
                    .presentationDragIndicator(.visible)
                    .interactiveDismissDisabled()
                }
            }
        }
        .preferredColorScheme(.light)
        .environment(\.locale, displayLocale)
        .sheet(isPresented: $showingHelp) {
            HelpView()
                .environment(\.locale, displayLocale)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .alert("Game Over", isPresented: $game.isGameOver) {
            Button("New Game") { game.startNewGame() }
        } message: {
            Text("Final score: \(game.score). Rounds played: \(game.playedCount). No more cards are available.")
        }
        .alert(
            "No Valid SET",
            isPresented: Binding(
                get: { hintAlert != nil },
                set: { if !$0 { hintAlert = nil } }
            ),
            presenting: hintAlert
        ) { alert in
            switch alert {
            case .noSetCanGiveUp:
                Button("Give Up") { game.giveUp() }
                Button("Cancel", role: .cancel) {}
            case .noSetCannotGiveUp:
                Button("OK", role: .cancel) {}
            }
        } message: { alert in
            switch alert {
            case .noSetCanGiveUp:
                Text("No valid SET is currently on the board. Would you like to Give Up to add 3 extra cards?")
            case .noSetCannotGiveUp:
                Text("No valid SET is currently on the board, and no extra cards can be added.")
            }
        }
    }

    private func showHelp() {
        game.stopHint()
        showingHelp = true
    }

    private func requestHint() {
        switch game.requestHint() {
        case .highlighted, .unavailable:
            break
        case .noSetCanGiveUp:
            hintAlert = .noSetCanGiveUp
        case .noSetCannotGiveUp:
            hintAlert = .noSetCannotGiveUp
        }
    }

    private func select(_ card: SetCard) {
        game.select(card)
        if game.currentResult != nil {
            showingResult = true
        }
    }
}

private struct PortraitGameLayout: View {
    let cards: [SetCard]
    let selectedCardIDs: Set<Int>
    let hintedCardIDs: Set<Int>
    let selectedCards: [SetCard]
    let score: Int
    let playedCount: Int
    let remainingGiveUps: Int
    let canGiveUp: Bool
    let remainingHints: Int
    let canHint: Bool
    @Binding var selectedLanguageIdentifier: String
    let onHelp: () -> Void
    let onGiveUp: () -> Void
    let onHint: () -> Void
    let onSelect: (SetCard) -> Void

    var body: some View {
        VStack(spacing: 0) {
            GameHeader(
                score: score,
                playedCount: playedCount,
                remainingGiveUps: remainingGiveUps,
                canGiveUp: canGiveUp,
                remainingHints: remainingHints,
                canHint: canHint,
                isLandscape: false,
                selectedLanguageIdentifier: $selectedLanguageIdentifier,
                onHelp: onHelp,
                onGiveUp: onGiveUp,
                onHint: onHint
            )

            ScrollView {
                VStack(spacing: 20) {
                    SelectionPanel(
                        selectedCards: selectedCards,
                        isLandscape: false,
                        symbolSize: 32
                    )

                    CardGrid(
                        cards: cards,
                        selectedCardIDs: selectedCardIDs,
                        hintedCardIDs: hintedCardIDs,
                        columnCount: GameLayoutMetrics.portraitColumnCount,
                        spacing: 10,
                        symbolSize: 32,
                        onSelect: onSelect
                    )
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
        }
    }
}

private struct LandscapeGameLayout: View {
    let containerSize: CGSize
    let cards: [SetCard]
    let selectedCardIDs: Set<Int>
    let hintedCardIDs: Set<Int>
    let selectedCards: [SetCard]
    let score: Int
    let playedCount: Int
    let remainingGiveUps: Int
    let canGiveUp: Bool
    let remainingHints: Int
    let canHint: Bool
    @Binding var selectedLanguageIdentifier: String
    let onHelp: () -> Void
    let onGiveUp: () -> Void
    let onHint: () -> Void
    let onSelect: (SetCard) -> Void

    private var columnCount: Int {
        GameLayoutMetrics.columnCount(for: cards.count, isLandscape: true)
    }

    private var selectionWidth: CGFloat {
        GameLayoutMetrics.selectionWidth(for: containerSize.width)
    }

    private var cardWidth: CGFloat {
        GameLayoutMetrics.landscapeCardWidth(
            containerSize: containerSize,
            selectionWidth: selectionWidth,
            columnCount: columnCount
        )
    }

    private var boardWidth: CGFloat {
        GameLayoutMetrics.landscapeBoardWidth(cardWidth: cardWidth, columnCount: columnCount)
    }

    var body: some View {
        VStack(spacing: 0) {
            GameHeader(
                score: score,
                playedCount: playedCount,
                remainingGiveUps: remainingGiveUps,
                canGiveUp: canGiveUp,
                remainingHints: remainingHints,
                canHint: canHint,
                isLandscape: true,
                selectedLanguageIdentifier: $selectedLanguageIdentifier,
                onHelp: onHelp,
                onGiveUp: onGiveUp,
                onHint: onHint
            )

            HStack(spacing: GameLayoutMetrics.landscapeSectionSpacing) {
                SelectionPanel(
                    selectedCards: selectedCards,
                    isLandscape: true,
                    symbolSize: GameLayoutMetrics.landscapeSymbolSize(cardWidth: cardWidth)
                )
                .frame(width: selectionWidth)
                .frame(maxHeight: .infinity)

                ScrollView {
                    CardGrid(
                        cards: cards,
                        selectedCardIDs: selectedCardIDs,
                        hintedCardIDs: hintedCardIDs,
                        columnCount: columnCount,
                        spacing: GameLayoutMetrics.landscapeCardSpacing,
                        symbolSize: GameLayoutMetrics.landscapeSymbolSize(cardWidth: cardWidth),
                        onSelect: onSelect
                    )
                    .padding(.vertical, 4)
                }
                .frame(width: boardWidth)
                .frame(maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.horizontal, GameLayoutMetrics.landscapeHorizontalInset)
            .padding(.vertical, 8)
        }
    }
}
