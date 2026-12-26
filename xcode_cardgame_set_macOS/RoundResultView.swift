import SwiftUI

struct RoundResultView: View {
    let result: RoundResult
    let onContinue: () -> Void
    let onNewGame: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Text("Game Result")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 9) {
                Image(systemName: result.isValid ? "checkmark.seal.fill" : "xmark.seal.fill")
                    .font(.title2)
                    .foregroundStyle(result.isValid ? Color.green : Color.red)
                Text(result.isValid ? "You found a SET!" : "Not a SET")
                    .font(.title3.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
            }

            Text("Score: \(result.score)  ·  Rounds played: \(result.playedCount)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Divider()

            VStack(spacing: 7) {
                ForEach(result.rules) { rule in
                    RuleAnalysisRow(rule: rule)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))

            HStack(spacing: 10) {
                Button("Continue Playing", action: onContinue)
                    .buttonStyle(.borderedProminent)
                    .tint(GamePalette.primary)
                    .frame(maxWidth: .infinity)

                Button("New Game", role: .destructive, action: onNewGame)
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct RuleAnalysisRow: View {
    let rule: RuleDetail

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: rule.isSatisfied ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(rule.isSatisfied ? Color.green : Color.red)

            Text(rule.property.title)
                .fontWeight(.semibold)
                .fixedSize()

            Text(rule.outcome.title)
                .foregroundStyle(rule.isSatisfied ? Color.green : Color.red)
                .fixedSize()

            Spacer(minLength: 2)

            HStack(spacing: 3) {
                if rule.valueLabels.count > 0 {
                    Text(rule.valueLabels[0])
                }
                if rule.valueLabels.count > 1 {
                    Text("·").foregroundStyle(.secondary)
                    Text(rule.valueLabels[1])
                }
                if rule.valueLabels.count > 2 {
                    Text("·").foregroundStyle(.secondary)
                    Text(rule.valueLabels[2])
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .foregroundStyle(.secondary)
        }
        .font(.caption)
    }
}
