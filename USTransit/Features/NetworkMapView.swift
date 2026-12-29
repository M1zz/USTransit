import MapKit
import SwiftUI

/// 지도 위 노선도: 실제 자리에 노선을 긋는다.
struct NetworkMapView: View {
    @State private var position: MapCameraPosition = .region(City.region)
    @State private var selected: String?

    private var shown: [Line] {
        guard let selected else { return Network.shared.lines }
        return Network.shared.lines.filter { $0.id == selected }
    }

    var body: some View {
        NavigationStack {
            Map(position: $position) {
                ForEach(shown) { line in
                    ForEach(Array(line.patterns.enumerated()), id: \.offset) { _, pattern in
                        MapPolyline(coordinates: Network.shared.stations(of: pattern).map(\.coordinate))
                            .stroke(line.swiftColor, lineWidth: selected == nil ? 3 : 5)
                    }
                }
                if let line = shown.first, selected != nil {
                    ForEach(stations(of: line)) { station in
                        Annotation(station.name, coordinate: station.coordinate) {
                            Circle()
                                .fill(.white)
                                .overlay(Circle().strokeBorder(line.swiftColor, lineWidth: 3))
                                .frame(width: 12, height: 12)
                        }
                    }
                }
            }
            .safeAreaInset(edge: .bottom) { chips }
            .navigationTitle("지도")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func stations(of line: Line) -> [Station] {
        var seen = Set<String>()
        return line.patterns.flatMap { Network.shared.stations(of: $0) }.filter { seen.insert($0.id).inserted }
    }

    /// 노선을 누르면 그 노선만 굵게, 역 이름과 함께 보인다.
    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Network.shared.lines) { line in
                    Button {
                        selected = selected == line.id ? nil : line.id
                    } label: {
                        LineBadge(line: line)
                            .opacity(selected == nil || selected == line.id ? 1 : 0.35)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected == line.id ? .isSelected : [])
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
        }
        .background(.bar)
    }
}
