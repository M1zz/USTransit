import AppIntents
import Foundation

/// Siri와 단축어: 길찾기 화면을 연다.
struct OpenPlannerIntent: AppIntent {
    static let title: LocalizedStringResource = "길찾기 열기"
    static let description = IntentDescription("갈 곳을 고르는 화면을 열어요")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set("planner", forKey: "tab")
        return .result()
    }
}

struct USTransitShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenPlannerIntent(),
            phrases: [
                "Find a route with \(.applicationName)",
                "Plan a trip with \(.applicationName)"
            ],
            shortTitle: "Find a Route",
            systemImageName: "arrow.triangle.turn.up.right.diamond.fill"
        )
    }
}
