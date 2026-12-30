import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HelpSection(title: "How to play") {
                        Text("Choose three cards. Tap a selected card again to remove it. After your third card, the game checks your selection.")
                        Text("A correct SET earns 1 point. An incorrect guess costs 1 point. Give Up adds three cards, up to three times.")
                        Text("Hint highlights a valid SET when no cards are selected, up to seven times per game. Highlighting stops on your next action.")
                    }

                    HelpSection(title: "What makes a SET?") {
                        Text("For each property, the three cards must be either all the same or all different.")
                            .fontWeight(.medium)
                        Text("The four properties are shape, color, number of symbols, and shading. Every one of the four rules must be satisfied.")
                    }

                    HelpSection(title: "Card properties") {
                        Text("Shapes: circle, triangle, or square")
                        Text("Colors: red, green, or blue")
                        Text("Number: one, two, or three symbols")
                        Text("Shading: outline, striped, or filled")
                    }
                }
                .padding(20)
            }
            .navigationTitle("SET Rules")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct HelpSection<Content: View>: View {
    let title: LocalizedStringResource
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            content
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
