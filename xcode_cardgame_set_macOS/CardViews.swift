import SwiftUI

struct CardGrid: View {
    let cards: [SetCard]
    let selectedCardIDs: Set<Int>
    let hintedCardIDs: Set<Int>
    let columnCount: Int
    let spacing: CGFloat
    let symbolSize: CGFloat
    let onSelect: (SetCard) -> Void

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: spacing), count: columnCount)

        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(cards) { card in
                SetCardButton(
                    card: card,
                    isSelected: selectedCardIDs.contains(card.id),
                    isHinted: hintedCardIDs.contains(card.id),
                    symbolSize: symbolSize,
                    action: { onSelect(card) }
                )
            }
        }
    }
}

struct SetCardButton: View {
    let card: SetCard
    let isSelected: Bool
    let isHinted: Bool
    let symbolSize: CGFloat
    let action: () -> Void

    @State private var isHintPulsing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var showHintHighlight: Bool {
        isHinted && !isSelected && (reduceMotion || isHintPulsing)
    }

    var body: some View {
        Button(action: action) {
            SetCardFace(card: card, symbolSize: symbolSize)
                .padding(3)
                .background(
                    isSelected
                        ? GamePalette.selectedCard
                        : (showHintHighlight ? GamePalette.hintCard : .white)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(
                            isSelected
                                ? GamePalette.selectedBorder
                                : (showHintHighlight ? GamePalette.hintBorder : GamePalette.cardBorder),
                            lineWidth: (isSelected || showHintHighlight) ? 3 : 1.5
                        )
                }
                .shadow(
                    color: showHintHighlight
                        ? GamePalette.hintGlow.opacity(0.65)
                        : .black.opacity(isSelected ? 0.12 : 0.06),
                    radius: showHintHighlight ? 8 : 5,
                    y: showHintHighlight ? 0 : 3
                )
                .scaleEffect(isSelected ? 0.97 : 1)
        }
        .buttonStyle(.plain)
        .onAppear {
            updateHintAnimation(isHinted: isHinted)
        }
        .onChange(of: isHinted) { _, newValue in
            updateHintAnimation(isHinted: newValue)
        }
        .accessibilityLabel(
            Text(
                "\(card.count) \(Text(card.shape.title)), \(Text(card.color.title)), \(Text(card.shading.title))",
                comment: "Accessibility label for a card: number of symbols, shape, color, and shading."
            )
        )
        .accessibilityValue(isHinted ? Text("Hinted") : Text(verbatim: ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func updateHintAnimation(isHinted: Bool) {
        if isHinted && !reduceMotion {
            isHintPulsing = false
            withAnimation(.easeInOut(duration: 0.4).repeatForever(autoreverses: true)) {
                isHintPulsing = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.15)) {
                isHintPulsing = false
            }
        }
    }
}

struct SetCardFace: View {
    let card: SetCard
    let symbolSize: CGFloat

    init(card: SetCard, symbolSize: CGFloat = 32) {
        self.card = card
        self.symbolSize = symbolSize
    }

    var body: some View {
        VStack(spacing: 5) {
            ForEach(0..<card.count, id: \.self) { _ in
                CardSymbol(shape: card.shape, color: card.color, shading: card.shading)
                    .frame(maxWidth: symbolSize)
                    .frame(height: symbolSize)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .aspectRatio(0.75, contentMode: .fit)
        .padding(.horizontal, 3)
    }
}

private struct CardSymbol: View {
    let shape: SetShape
    let color: SetColor
    let shading: SetShading

    var body: some View {
        let symbol = SymbolShape(kind: shape)
        symbol
            .fill(shading == .filled ? color.tint : .white)
            .overlay {
                if shading == .striped {
                    StripePattern()
                        .stroke(color.tint.opacity(0.85), lineWidth: 1.3)
                        .clipShape(symbol)
                }
            }
            .overlay {
                symbol.stroke(color.tint, lineWidth: 2)
            }
    }
}

private struct SymbolShape: Shape {
    let kind: SetShape

    func path(in rect: CGRect) -> Path {
        switch kind {
        case .circle:
            return Path(ellipseIn: rect.insetBy(dx: 1, dy: 1))
        case .square:
            return Path(roundedRect: rect.insetBy(dx: 1, dy: 1), cornerRadius: 3)
        case .triangle:
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY + 1))
            path.addLine(to: CGPoint(x: rect.maxX - 1, y: rect.maxY - 1))
            path.addLine(to: CGPoint(x: rect.minX + 1, y: rect.maxY - 1))
            path.closeSubpath()
            return path
        }
    }
}

private struct StripePattern: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        stride(from: rect.minX - rect.height, through: rect.maxX, by: 5).forEach { x in
            path.move(to: CGPoint(x: x, y: rect.maxY))
            path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
        }
        return path
    }
}
