import SwiftUI
import LeeoKit

@main
struct USTransitApp: App {
    init() {
        // 맨 먼저: 실행 횟수 · 크래시 진단 · 사용 통계
        LeeoKit.bootstrap(USTransitSpec.self)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .leeoCelebrations(appName: USTransitSpec.displayName)
        }
    }
}
