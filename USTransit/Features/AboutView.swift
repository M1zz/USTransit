import SwiftUI
import LeeoKit

/// 정보: 이 앱이 덜어 주려는 것, 앞으로 만들 것, 의견 보내기, 자료 출처.
struct AboutView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("어느 행선지 열차를 타야 하는지 알려 드려요").font(.title2.weight(.heavy))
                }
                Section { GuideLink() }
                Section(City.fearsTitle) {
                    ForEach(City.fears, id: \.symbol) { fear in
                        Label(fear.text, systemImage: fear.symbol).font(.body)
                    }
                }
                Section {
                    NavigationLink { LeeoRoadmapView<USTransitSpec>() } label: {
                        Label(LeeoRoadmapText.entry, systemImage: "sparkles").font(.body)
                    }
                }
                // 의견 보내기 · 리뷰 · Siri와 단축어 · 정책 링크 · 버전 (LeeoKit)
                Section {
                    LeeoSupportSection<USTransitSpec>()
                    LeeoShareAppLink<USTransitSpec>()
                }
                Section("자료 출처") {
                    Text(verbatim: City.credit).font(.body)
                    Text("노선 \(Network.shared.lines.count)개, 역 \(Network.shared.stations.count)곳")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    Text("걸리는 시간은 거리로 어림한 값이에요. 운행 정보는 역의 안내를 따라 주세요")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("정보")
        }
    }
}
