import SwiftUI

struct ContentView: View {
    @State private var game = SetGameModel()
    @State private var showingHelp = false
    @State private var showingResult = false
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
                        selectedCards: selectedCards,
                        score: game.score,
                        playedCount: game.playedCount,
                        remainingGiveUps: game.remainingGiveUps,
                        canGiveUp: game.canGiveUp,
                        selectedLanguageIdentifier: $selectedLanguageIdentifier,
                        onHelp: { showingHelp = true },
                        onGiveUp: { game.giveUp() },
                        onSelect: select
                    )
                } else {
                    PortraitGameLayout(
                        cards: game.cards,
                        selectedCardIDs: selectedCardIDs,
                        selectedCards: selectedCards,
                        score: game.score,
                        playedCount: game.playedCount,
                        remainingGiveUps: game.remainingGiveUps,
                        canGiveUp: game.canGiveUp,
                        selectedLanguageIdentifier: $selectedLanguageIdentifier,
                        onHelp: { showingHelp = true },
                        onGiveUp: { game.giveUp() },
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
    let selectedCards: [SetCard]
    let score: Int
    let playedCount: Int
    let remainingGiveUps: Int
    let canGiveUp: Bool
    @Binding var selectedLanguageIdentifier: String
    let onHelp: () -> Void
    let onGiveUp: () -> Void
    let onSelect: (SetCard) -> Void

    var body: some View {
        VStack(spacing: 0) {
            GameHeader(
                score: score,
                playedCount: playedCount,
                remainingGiveUps: remainingGiveUps,
                canGiveUp: canGiveUp,
                isLandscape: false,
                selectedLanguageIdentifier: $selectedLanguageIdentifier,
                onHelp: onHelp,
                onGiveUp: onGiveUp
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
    let selectedCards: [SetCard]
    let score: Int
    let playedCount: Int
    let remainingGiveUps: Int
    let canGiveUp: Bool
    @Binding var selectedLanguageIdentifier: String
    let onHelp: () -> Void
    let onGiveUp: () -> Void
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
                isLandscape: true,
                selectedLanguageIdentifier: $selectedLanguageIdentifier,
                onHelp: onHelp,
                onGiveUp: onGiveUp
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
