import SwiftUI

/// Screens the app can show.
///
/// S20 inserts `.opening` ahead of `.tapToStart`; S03 adds `.gameplay`.
enum AppScreen: Equatable {
    case tapToStart
    case mainMenu
    case characterSelect
    case settings
    case help
    case credits
    case rendererCheck
}

@MainActor
final class AppRouter: ObservableObject {

    @Published private(set) var screen: AppScreen = .tapToStart

    /// Set while the app is backgrounded so gameplay systems can halt. S04 hooks
    /// the simulation loop to it.
    @Published private(set) var isPaused = false

    /// Where `back()` returns to. Keeping a stack — rather than a hard-coded
    /// parent per screen — is what stops Settings from bouncing the player to
    /// the title card instead of the menu they came from.
    private var history: [AppScreen] = []

    func go(to destination: AppScreen) {
        guard destination != screen else { return }
        history.append(screen)
        screen = destination
    }

    func back() {
        guard let previous = history.popLast() else { return }
        screen = previous
    }

    /// Jump without leaving a trail — used for entering the menu from the title.
    func reset(to destination: AppScreen) {
        history.removeAll()
        screen = destination
    }

    var canGoBack: Bool { !history.isEmpty }

    func setPaused(_ paused: Bool) {
        guard paused != isPaused else { return }
        isPaused = paused
    }
}
