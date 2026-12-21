# SET Card Game

A native iPhone card game built with SwiftUI. Find groups of three cards that satisfy the SET rules, with layouts designed for both portrait and landscape orientations.

## Features

- Starts with 12 cards and lets you select three cards to check a SET.
- Shows a rule-by-rule explanation after each selection.
- Correct selections add one point; incorrect selections subtract one point.
- Give Up adds up to three cards, up to three times per game.
- Adapts the board to the device orientation:
  - **Portrait:** header, selection area, then a four-column card grid. Additional cards continue onto rows below; unused cells at the end remain empty.
  - **Landscape:** compact header, selection area on the left, and a three-row card grid on the right. The board expands from 4×3 to as many as 7×3.

## Languages

The app's development language is English. UI localizations are provided for Simplified Chinese (`zh-Hans`), Traditional Chinese (`zh-Hant`), and Japanese (`ja`) using Xcode String Catalogs.

## How to Play

Select three cards. For each of the four properties—shape, color, number, and shading—the cards must be either all the same or all different. All four properties must meet that rule for the selection to be a SET.

## Run in Xcode

1. Open `xcode_cardgame_set.xcodeproj`.
2. Select the app scheme and an iPhone simulator or device.
3. Build and run with **Product > Run** (⌘R).

The project uses SwiftUI and the Observation framework; it has no external package dependencies.

## Project Structure

| File | Responsibility |
|---|---|
| `MyApp.swift` | App entry point |
| `ContentView.swift` | Chooses and composes the portrait or landscape layout |
| `SetGameModel.swift` | Card, rule, deck, scoring, and round state |
| `CardViews.swift` | Reusable card faces, buttons, and grid |
| `GameComponents.swift` | Header, selection panel, palette, and layout metrics |
| `HelpView.swift` | Game instructions |
| `RoundResultView.swift` | Round result and rule analysis |
| `Localizable.xcstrings` | Localized UI strings |
| `xcode_cardgame_set-InfoPlist.xcstrings` | Localized app name |
