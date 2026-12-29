import SwiftUI

/// 정보: 이 앱이 덜어 주려는 것, 아직 없는 것, 자료 출처.
struct AboutView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("비추면 맞다, 아니다를 알려 드려요").font(.title2.weight(.heavy))
                }
                Section(City.fearsTitle) {
                    ForEach(City.fears, id: \.symbol) { fear in
                        Label(fear.text, systemImage: fear.symbol).font(.body)
                    }
                }
                Section {
                    Text("아직 만드는 중이에요. 요금과 카메라 확인은 다음에 들어가요")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                Section("자료 출처") {
                    Text(verbatim: City.credit).font(.body)
                    Text("노선 \(Network.shared.lines.count)개, 역 \(Network.shared.stations.count)곳")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("정보")
        }
    }
}
