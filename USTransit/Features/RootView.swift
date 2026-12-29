import SwiftUI

struct RootView: View {
    @AppStorage("tab") private var tab = "planner"

    var body: some View {
        TabView(selection: $tab) {
            PlannerView()
                .tabItem { Label("길찾기", systemImage: "arrow.triangle.turn.up.right.diamond.fill") }
                .tag("planner")
            LinesView()
                .tabItem { Label("노선", systemImage: "list.bullet") }
                .tag("lines")
            NetworkMapView()
                .tabItem { Label("지도", systemImage: "map.fill") }
                .tag("map")
            AboutView()
                .tabItem { Label("정보", systemImage: "info.circle.fill") }
                .tag("about")
        }
    }
}

#Preview { RootView() }
