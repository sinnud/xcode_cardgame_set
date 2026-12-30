import SwiftUI
import Observation

enum SetShape: String, CaseIterable {
    case circle
    case triangle
    case square

    var title: LocalizedStringResource {
        switch self {
        case .circle: "Circle"
        case .triangle: "Triangle"
        case .square: "Square"
        }
    }

}

enum SetColor: String, CaseIterable {
    case red
    case green
    case blue

    var title: LocalizedStringResource {
        switch self {
        case .red: "Red"
        case .green: "Green"
        case .blue: "Blue"
        }
    }

    var tint: Color {
        switch self {
        case .red: Color(red: 0.84, green: 0.18, blue: 0.24)
        case .green: Color(red: 0.14, green: 0.58, blue: 0.32)
        case .blue: Color(red: 0.12, green: 0.40, blue: 0.78)
        }
    }
}

enum SetShading: String, CaseIterable {
    case outline
    case striped
    case filled

    var title: LocalizedStringResource {
        switch self {
        case .outline: "Outline"
        case .striped: "Striped"
        case .filled: "Filled"
        }
    }

}

enum CardProperty: String, CaseIterable, Identifiable {
    case shape
    case color
    case number
    case shading

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .shape: "Shape"
        case .color: "Color"
        case .number: "Number"
        case .shading: "Shading"
        }
    }

    func key(for card: SetCard) -> String {
        switch self {
        case .shape: card.shape.rawValue
        case .color: card.color.rawValue
        case .number: String(card.count)
        case .shading: card.shading.rawValue
        }
    }

    func valueLabel(for card: SetCard) -> LocalizedStringResource {
        switch self {
        case .shape: card.shape.title
        case .color: card.color.title
        case .number:
            switch card.count {
            case 1: "One"
            case 2: "Two"
            default: "Three"
            }
        case .shading: card.shading.title
        }
    }
}

enum RuleOutcome {
    case allSame
    case allDifferent
    case mixed

    var title: LocalizedStringResource {
        switch self {
        case .allSame: "All same"
        case .allDifferent: "All different"
        case .mixed: "Mixed"
        }
    }
}

struct RuleDetail: Identifiable {
    let property: CardProperty
    let outcome: RuleOutcome
    let valueLabels: [LocalizedStringResource]

    var id: String { property.id }
    var isSatisfied: Bool { outcome != .mixed }
}

struct RoundResult {
    let isValid: Bool
    let score: Int
    let playedCount: Int
    let rules: [RuleDetail]
}

enum HintRequestResult {
    case highlighted
    case noSetCanGiveUp
    case noSetCannotGiveUp
    case unavailable
}

struct SetCard: Identifiable, Hashable {
    let id: Int
    let shape: SetShape
    let color: SetColor
    let count: Int
    let shading: SetShading
}

@Observable
@MainActor
final class SetGameModel {
    private(set) var cards: [SetCard] = []
    private(set) var selectedCardIDs: [Int] = []
    private(set) var hintedCardIDs: Set<Int> = []
    private(set) var score = 0
    private(set) var playedCount = 0
    private(set) var giveUpCount = 0
    private(set) var hintCount = 0
    private(set) var currentResult: RoundResult?
    var isGameOver = false

    private var deck: [SetCard] = []
    private let maximumGiveUps = 3
    private let maximumHints = 7
    private let initialCardCount = GameLayoutMetrics.initialCardCount

    init() {
        startNewGame()
    }

    var remainingGiveUps: Int { maximumGiveUps - giveUpCount }
    var remainingHints: Int { maximumHints - hintCount }
    var canGiveUp: Bool {
        remainingGiveUps > 0 && !deck.isEmpty && currentResult == nil && !isGameOver
    }
    var canHint: Bool {
        remainingHints > 0
            && currentResult == nil
            && !isGameOver
            && selectedCardIDs.isEmpty
            && hintedCardIDs.isEmpty
    }

    func card(withID id: Int) -> SetCard? {
        cards.first { $0.id == id }
    }

    func findHintSet() -> Set<Int>? {
        let count = cards.count
        guard count >= 3 else { return nil }
        for i in 0..<(count - 2) {
            for j in (i + 1)..<(count - 1) {
                for k in (j + 1)..<count {
                    if isValidSet([cards[i], cards[j], cards[k]]) {
                        return [cards[i].id, cards[j].id, cards[k].id]
                    }
                }
            }
        }
        return nil
    }

    func requestHint() -> HintRequestResult {
        guard canHint else { return .unavailable }
        guard let hintSet = findHintSet() else {
            return (remainingGiveUps > 0 && !deck.isEmpty) ? .noSetCanGiveUp : .noSetCannotGiveUp
        }
        hintCount += 1
        hintedCardIDs = hintSet
        return .highlighted
    }

    func stopHint() {
        if !hintedCardIDs.isEmpty {
            hintedCardIDs.removeAll()
        }
    }

    func select(_ card: SetCard) {
        guard currentResult == nil, !isGameOver, cards.contains(where: { $0.id == card.id }) else { return }

        stopHint()

        if let selectedIndex = selectedCardIDs.firstIndex(of: card.id) {
            selectedCardIDs.remove(at: selectedIndex)
            return
        }

        guard selectedCardIDs.count < 3 else { return }
        selectedCardIDs.append(card.id)

        guard selectedCardIDs.count == 3 else { return }
        let selectedCards = selectedCardIDs.compactMap { self.card(withID: $0) }
        guard selectedCards.count == 3 else { return }

        let rules = ruleDetails(for: selectedCards)
        let isValid = rules.allSatisfy { $0.isSatisfied }
        score += isValid ? 1 : -1
        playedCount += 1
        currentResult = RoundResult(isValid: isValid, score: score, playedCount: playedCount, rules: rules)
    }

    func giveUp() {
        guard canGiveUp else { return }
        stopHint()
        let extraCards = draw(min(3, deck.count))
        guard !extraCards.isEmpty else { return }
        cards.append(contentsOf: extraCards)
        giveUpCount += 1
    }

    func continueAfterRound() {
        guard currentResult != nil else { return }
        stopHint()
        let selected = Set(selectedCardIDs)
        cards.removeAll { selected.contains($0.id) }

        if cards.count < initialCardCount {
            cards.append(contentsOf: draw(min(initialCardCount - cards.count, deck.count)))
        }

        selectedCardIDs.removeAll()
        currentResult = nil

        if cards.count < 3 && deck.isEmpty {
            isGameOver = true
        }
    }

    func startNewGame() {
        score = 0
        playedCount = 0
        giveUpCount = 0
        hintCount = 0
        selectedCardIDs.removeAll()
        hintedCardIDs.removeAll()
        currentResult = nil
        isGameOver = false
        deck = makeDeck().shuffled()
        cards = draw(initialCardCount)
    }

    private func isValidSet(_ selectedCards: [SetCard]) -> Bool {
        guard selectedCards.count == 3 else { return false }
        return CardProperty.allCases.allSatisfy { property in
            let uniqueCount = Set(selectedCards.map { property.key(for: $0) }).count
            return uniqueCount == 1 || uniqueCount == 3
        }
    }

    private func ruleDetails(for selectedCards: [SetCard]) -> [RuleDetail] {
        CardProperty.allCases.map { property -> RuleDetail in
            let keys = selectedCards.map { property.key(for: $0) }
            let uniqueCount = Set(keys).count
            let outcome: RuleOutcome = uniqueCount == 1 ? .allSame : (uniqueCount == 3 ? .allDifferent : .mixed)
            return RuleDetail(
                property: property,
                outcome: outcome,
                valueLabels: selectedCards.map { property.valueLabel(for: $0) }
            )
        }
    }

    private func draw(_ count: Int) -> [SetCard] {
        guard count > 0 else { return [] }
        let drawn = Array(deck.prefix(count))
        deck.removeFirst(drawn.count)
        return drawn
    }

    private func makeDeck() -> [SetCard] {
        var cards: [SetCard] = []
        var id = 0
        for shape in SetShape.allCases {
            for color in SetColor.allCases {
                for count in 1...3 {
                    for shading in SetShading.allCases {
                        cards.append(SetCard(id: id, shape: shape, color: color, count: count, shading: shading))
                        id += 1
                    }
                }
            }
        }
        return cards
    }
}
