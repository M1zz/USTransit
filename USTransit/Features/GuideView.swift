import SwiftUI

/// 처음 타는 사람 안내: 이 나라에 처음 온 사람이 표를 사고, 들어가고, 방향을 고르는 법.
struct GuideView: View {
    var body: some View {
        List {
            ForEach(City.guide, id: \.symbol) { step in
                Section {
                    Label {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(step.title).font(.title3.weight(.heavy))
                            Text(step.text).font(.body).foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: step.symbol).foregroundStyle(.tint)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle(City.guideTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// 안내로 가는 줄: 길찾기와 정보 탭에 같은 모양으로 둔다.
struct GuideLink: View {
    var body: some View {
        NavigationLink { GuideView() } label: {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(City.guideTitle).font(.body.weight(.semibold))
                    Text("처음 타는 사람 안내").font(.body).foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "figure.walk.arrival")
            }
        }
    }
}
