import SwiftUI

/// 노선 목록: 교통수단별로.
struct LinesView: View {
    var body: some View {
        NavigationStack {
            List {
                ForEach(Network.shared.modes, id: \.self) { mode in
                    let lines = Network.shared.lines.filter { $0.mode == mode }
                    Section(lines[0].modeTitle) {
                        ForEach(lines) { line in
                            NavigationLink(value: line) {
                                HStack(spacing: 12) {
                                    LineBadge(line: line)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(line.patterns.first?.title ?? line.name).font(.body.weight(.semibold))
                                        if line.patterns.count > 1 {
                                            Text("행선지 \(line.patterns.count)갈래").font(.body).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("노선")
            .navigationDestination(for: Line.self) { LineDetailView(line: $0) }
            .navigationDestination(for: Station.self) { StationView(station: $0) }
        }
    }
}

/// 노선 하나: 행선지 갈래를 고르면 그 열차가 서는 역을 차례로 보인다.
struct LineDetailView: View {
    let line: Line
    @State private var selected = 0

    var body: some View {
        let pattern = line.patterns[min(selected, line.patterns.count - 1)]
        let stations = Network.shared.stations(of: pattern)
        List {
            if line.patterns.count > 1 {
                Section {
                    Picker("행선지", selection: $selected) {
                        ForEach(Array(line.patterns.enumerated()), id: \.offset) { i, p in
                            Text(label(p)).tag(i)
                        }
                    }
                    .pickerStyle(.navigationLink)
                    .font(.body)
                } footer: {
                    Text("같은 노선이라도 행선지에 따라 서는 역이 달라요").font(.body)
                }
            }
            Section("\(stations.count)개 역") {
                ForEach(Array(stations.enumerated()), id: \.offset) { i, station in
                    NavigationLink(value: station) {
                        HStack(spacing: 12) {
                            rail(first: i == 0, last: i == stations.count - 1)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(station.name)
                                    .font(i == 0 || i == stations.count - 1 ? .body.weight(.heavy) : .body)
                                let others = Network.shared.lines(at: station).filter { $0 != line }
                                if !others.isEmpty { LineBadges(lines: others) }
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .listRowSeparator(.hidden)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(line.detail ?? line.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) { LineBadge(line: line) }
        }
    }

    private func label(_ pattern: Line.Pattern) -> String {
        guard let via = pattern.via else { return "\(pattern.title) (\(pattern.stops.count))" }
        return String(localized: "\(pattern.title), \(via) 경유")
    }

    /// 노선 색 세로줄과 역 점.
    private func rail(first: Bool, last: Bool) -> some View {
        ZStack {
            VStack(spacing: 0) {
                Rectangle().fill(first ? .clear : line.inkColor).frame(width: 5)
                Rectangle().fill(last ? .clear : line.inkColor).frame(width: 5)
            }
            Circle()
                .fill(Color(.systemBackground))
                .overlay(Circle().strokeBorder(line.inkColor, lineWidth: 3))
                .frame(width: 14, height: 14)
        }
        .frame(width: 16)
    }
}

/// 역 하나: 서는 노선과 그 노선의 행선지.
struct StationView: View {
    let station: Station
    @AppStorage("planner.from") private var fromID = ""
    @AppStorage("planner.to") private var toID = ""
    @AppStorage("planner.from.isPlace") private var fromIsPlace = false
    @AppStorage("planner.to.isPlace") private var toIsPlace = false
    @AppStorage("tab") private var tab = "planner"

    var body: some View {
        List {
            Section {
                Text(station.name).font(.largeTitle.weight(.heavy))
                if let zone = station.zone {
                    Text("요금 구역 \(zone)").font(.body).foregroundStyle(.secondary)
                }
            }
            Section {
                Button("여기서 출발") {
                    (fromID, fromIsPlace) = (station.id, false)
                    tab = "planner"
                }
                Button("여기로 도착") {
                    (toID, toIsPlace) = (station.id, false)
                    tab = "planner"
                }
            }
            .font(.body.weight(.bold))
            Section("이 역에 서는 노선") {
                ForEach(Network.shared.lines(at: station)) { line in
                    HStack(alignment: .top, spacing: 12) {
                        LineBadge(line: line)
                        VStack(alignment: .leading, spacing: 2) {
                            ForEach(ends(of: line), id: \.self) { Text($0).font(.body) }
                        }
                    }
                }
            }
            let linked = Network.shared.linked(to: station)
            if !linked.isEmpty {
                Section("걸어서 갈아탈 수 있는 역") {
                    ForEach(linked) { other in
                        NavigationLink(value: other) { StationRow(station: other) }
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    /// 이 역에서 탈 수 있는 열차의 행선지.
    private func ends(of line: Line) -> [String] {
        var ends: [String] = []
        for pattern in line.patterns where pattern.stops.contains(station.id) {
            for end in [pattern.from, pattern.to] where end != station.name && !ends.contains(end) { ends.append(end) }
        }
        return ends
    }
}
