import SwiftUI

/// 노선 이름표: 노선 색 바탕에 이름.
struct LineBadge: View {
    let line: Line

    var body: some View {
        Text(line.name)
            .font(.body.weight(.heavy))
            .foregroundStyle(line.textColor)
            .padding(.horizontal, 9).padding(.vertical, 3)
            .frame(minWidth: 34)
            .background(line.swiftColor, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .accessibilityLabel(line.name)
    }
}

/// 역 한 줄: 이름과 거기 서는 노선.
struct StationRow: View {
    let station: Station

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(station.name).font(.body.weight(.semibold))
            StationReading(station: station)
            LineBadges(lines: Network.shared.lines(at: station))
        }
        .padding(.vertical, 2)
    }
}

/// 역 이름을 내 글자로 읽은 소리: 표지판의 이름 아래에 옅게 둔다. 자료가 없으면 아무것도 그리지 않는다.
struct StationReading: View {
    let station: Station

    var body: some View {
        if let reading = Network.shared.reading(of: station) {
            Text(verbatim: reading).font(.body).foregroundStyle(.secondary)
        }
    }
}

/// 노선 이름표 여러 개. 자리가 모자라면 다음 줄로 넘긴다.
struct LineBadges: View {
    let lines: [Line]

    var body: some View {
        Wrap(spacing: 6) {
            ForEach(lines) { LineBadge(line: $0) }
        }
    }
}

/// 왼쪽부터 채우고 넘치면 줄을 바꾸는 배치.
struct Wrap: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        place(subviews, width: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, point) in zip(subviews, place(subviews, width: bounds.width).points) {
            view.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }

    private func place(_ subviews: Subviews, width: CGFloat) -> (size: CGSize, points: [CGPoint]) {
        var points: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return (CGSize(width: widest, height: y + rowHeight), points)
    }
}

/// 역 고르기: 이름으로 찾는다. 역 이름을 모르는 사람은 공항과 가 볼 곳에서 고른다.
struct StationPicker: View {
    let title: LocalizedStringKey
    /// 고른 역. 가 볼 곳 줄을 눌렀으면 참을 함께 준다.
    let onPick: (Station, Bool) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var trimmed: String { query.trimmingCharacters(in: .whitespaces) }

    private var places: [(place: City.Place, station: Station)] {
        City.places.compactMap { place in
            guard let station = Network.shared.station(place.id) else { return nil }
            guard trimmed.isEmpty || matches(String(localized: place.name)) || matches(station.name) else { return nil }
            return (place, station)
        }
    }

    private var stations: [Station] {
        let all = Network.shared.stations
        guard !trimmed.isEmpty else { return all }
        return all.filter { matches($0.name) || matches(Network.shared.reading(of: $0) ?? "") }
    }

    /// 찾는 말이 이 글에 들어 있는지: 대소문자와 악센트는 가리지 않는다.
    private func matches(_ text: String) -> Bool {
        text.range(of: trimmed, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }

    var body: some View {
        NavigationStack {
            List {
                if !places.isEmpty {
                    Section("공항과 가 볼 곳") {
                        ForEach(places, id: \.place.id) { item in
                            row(item.station, isPlace: true) { PlaceRow(place: item.place, station: item.station) }
                        }
                    }
                }
                Section(places.isEmpty ? "" : "모든 역") {
                    ForEach(stations) { station in
                        row(station, isPlace: false) { StationRow(station: station) }
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "역이나 가 볼 곳")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("닫기") { dismiss() } }
            }
        }
    }

    private func row(_ station: Station, isPlace: Bool, @ViewBuilder label: () -> some View) -> some View {
        Button {
            onPick(station, isPlace)
            dismiss()
        } label: {
            label()
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 가 볼 곳 한 줄: 곳 이름이 크게, 내릴 역은 옅게.
struct PlaceRow: View {
    let place: City.Place
    let station: Station

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 6) {
                Text(place.name).font(.body.weight(.semibold))
                Text(station.name).font(.body).foregroundStyle(.secondary)
                LineBadges(lines: Network.shared.lines(at: station))
            }
        } icon: {
            Image(systemName: place.symbol).foregroundStyle(.tint)
        }
        .padding(.vertical, 2)
    }
}
