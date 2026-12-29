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
            LineBadges(lines: Network.shared.lines(at: station))
        }
        .padding(.vertical, 2)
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

/// 역 고르기: 이름으로 찾는다.
struct StationPicker: View {
    let title: LocalizedStringKey
    let onPick: (Station) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var results: [Station] {
        let all = Network.shared.stations
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return all }
        return all.filter { $0.name.range(of: q, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
    }

    var body: some View {
        NavigationStack {
            List(results) { station in
                Button {
                    onPick(station)
                    dismiss()
                } label: {
                    StationRow(station: station)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .listStyle(.plain)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "역 이름")
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("닫기") { dismiss() } }
            }
        }
    }
}
