import CoreLocation
import Foundation

/// 한 열차를 타고 가는 구간.
struct Ride: Hashable, Identifiable {
    let line: Line
    let stops: [Station]
    /// 타도 되는 열차의 행선지: 이 가운데 하나가 적힌 열차는 내릴 역까지 간다.
    /// 같은 끝으로 가도 내릴 역을 안 지나는 갈래가 있으면 전광판처럼 경유지를 붙인다 ("Morden via Bank").
    let towards: [String]
    /// 내릴 역 뒤의 역들. 끝까지 안 가고 여기서 멈추는 열차도 내릴 역까지는 간다 ("Tower Hill").
    let beyond: [String]
    /// 내릴 역을 지나는 갈래의 경유지. 비어 있으면 경유지를 가리지 않는다.
    let vias: [String]
    let minutes: Double

    var id: String { "\(line.id):\(stops.map(\.id).joined(separator: ","))" }
    var boarding: Station { stops[0] }
    var alighting: Station { stops[stops.count - 1] }
    var stopCount: Int { stops.count - 1 }

    /// 전광판에 적힌 행선지("Tower Hill", "Edgware via Bank")의 열차가 내릴 역까지 가는가.
    func takes(sign: String) -> Bool {
        let parts = Self.key(sign).components(separatedBy: " via ")
        if parts.count > 1, !vias.isEmpty, !vias.contains(where: { Self.key($0) == parts[1] }) { return false }
        return ([alighting.name] + beyond).contains { name in Self.names(name).contains(parts[0]) }
    }

    /// 전광판은 긴 이름의 한쪽만 적기도 한다: "Coney Island-Stillwell Av" 는 "Stillwell Av".
    private static func names(_ name: String) -> [String] {
        [key(name)] + name.split(separator: "-").map { key(String($0)) }
    }

    private static func key(_ text: String) -> String {
        text.lowercased().replacingOccurrences(of: "center", with: "ctr").trimmingCharacters(in: .whitespaces)
    }
}

struct Route: Hashable, Identifiable {
    /// 사람이 고른 역. 통로로 이어진 옆 역에서 타거나 내리는 길이면 rides 의 끝과 다르다.
    let from: Station
    let to: Station
    let rides: [Ride]

    var id: String { rides.map(\.id).joined(separator: "|") }
    var transfers: Int { rides.count - 1 }
    /// 고른 역이 아닌 옆 역에서 타야 하면 그 역
    var walkToBoard: Station? { rides[0].boarding == from ? nil : rides[0].boarding }
    /// 옆 역에서 내려 걸어가야 하면 참
    var walksAtEnd: Bool { rides[rides.count - 1].alighting != to }
    var stopCount: Int { rides.map(\.stopCount).reduce(0, +) }
    /// 거리로 어림한 시간: 타는 시간에 갈아탈 때마다 5분, 앞뒤로 옆 역까지 걷는 시간.
    var minutes: Int {
        let walk = RoutePlanner.walkMinutes(from, rides[0].boarding) + RoutePlanner.walkMinutes(rides[rides.count - 1].alighting, to)
        return Int((rides.map(\.minutes).reduce(0, +) + Double(transfers) * RoutePlanner.transferMinutes + walk).rounded())
    }
}

/// 가장 빠른 길과 덜 갈아타는 길을 찾는다.
/// 같은 노선이라도 행선지가 다른 열차로 옮겨 타면 갈아타기로 센다 (갈래가 나뉘는 노선).
struct RoutePlanner {
    static let transferMinutes = 5.0

    let network: Network
    /// 마디: 노선의 갈래마다 서는 역 하나씩. 그 뒤에 역 묶음마다 하나 (갈아타는 곳).
    private let nodes: [(line: Int, pattern: Int, index: Int)]
    private let hub: [String: Int]
    /// 역 묶음마다 거기 서는 마디
    private let atHub: [[Int]]

    init(network: Network = .shared) {
        self.network = network
        var nodes: [(Int, Int, Int)] = []
        for (l, line) in network.lines.enumerated() {
            for (p, pattern) in line.patterns.enumerated() {
                nodes += pattern.stops.indices.map { (l, p, $0) }
            }
        }
        self.nodes = nodes
        var hub: [String: Int] = [:]
        for station in network.stations where hub[station.group] == nil { hub[station.group] = nodes.count + hub.count }
        self.hub = hub
        var atHub = [[Int]](repeating: [], count: hub.count)
        for (i, n) in nodes.enumerated() {
            let id = network.lines[n.0].patterns[n.1].stops[n.2]
            if let s = network.station(id), let h = hub[s.group] { atHub[h - nodes.count].append(i) }
        }
        self.atHub = atHub
    }

    func routes(from: Station, to: Station) -> [Route] {
        guard from.group != to.group else { return [] }
        var found: [Route] = []
        // 갈아타는 값을 크게 치면 덜 갈아타는 길이 나온다. 보이는 것이 같은 길(id)은 한 번만 담는다
        for cost in [Self.transferMinutes, 30] {
            if let route = route(from: from, to: to, transferCost: cost), !found.contains(where: { $0.id == route.id }) { found.append(route) }
        }
        // 더 느린데 갈아타기도 줄지 않는 길은 보일 까닭이 없다
        return found
            .filter { r in !found.contains { $0 != r && $0.minutes <= r.minutes && $0.transfers <= r.transfers
                && ($0.minutes, $0.transfers) != (r.minutes, r.transfers) } }
            .sorted { ($0.minutes, $0.transfers) < ($1.minutes, $1.transfers) }
    }

    private func station(at node: Int) -> Station? {
        let n = nodes[node]
        return network.station(network.lines[n.line].patterns[n.pattern].stops[n.index])
    }

    private func route(from: Station, to: Station, transferCost: Double) -> Route? {
        guard let start = hub[from.group], let goal = hub[to.group] else { return nil }
        let total = nodes.count + hub.count
        var dist = [Double](repeating: .infinity, count: total)
        var prev = [Int](repeating: -1, count: total)
        var done = [Bool](repeating: false, count: total)
        dist[start] = 0
        var heap = Heap()
        heap.push(0, start)
        while let (d, u) = heap.pop() {
            if done[u] { continue }
            done[u] = true
            if u == goal { break }
            func relax(_ v: Int, _ w: Double) {
                if d + w < dist[v] {
                    dist[v] = d + w
                    prev[v] = u
                    heap.push(d + w, v)
                }
            }
            if u >= nodes.count {
                for v in atHub[u - nodes.count] {
                    let walk = u == start ? station(at: v).map { Self.walkMinutes(from, $0) } ?? 0 : 0
                    relax(v, transferCost / 2 + walk)
                }
            } else {
                let n = nodes[u]
                let line = network.lines[n.line], pattern = line.patterns[n.pattern]
                let count = pattern.stops.count
                if let here = station(at: u) {
                    if let h = hub[here.group] { relax(h, transferCost / 2 + (h == goal ? Self.walkMinutes(here, to) : 0)) }
                    for step in line.isOneWay(pattern) ? [1] : [-1, 1] where (0..<count).contains(n.index + step) {
                        if let next = station(at: u + step) { relax(u + step, Self.minutes(here, next)) }
                    }
                }
            }
        }
        guard dist[goal].isFinite else { return nil }
        var path: [Int] = []
        var at = goal
        while at != -1 {
            path.append(at)
            at = prev[at]
        }
        var rides: [Ride] = []
        var run: [Int] = []
        for node in path.reversed() {
            if node < nodes.count {
                run.append(node)
            } else if run.count > 1 {
                rides.append(ride(run))
                run = []
            } else {
                run = []
            }
        }
        return rides.isEmpty ? nil : Route(from: from, to: to, rides: rides)
    }

    private func ride(_ run: [Int]) -> Ride {
        ride(on: network.lines[nodes[run[0]].line], stops: run.compactMap(station(at:)))
    }

    /// 이 노선을 한 번 타고 가는 구간. 두 역을 잇는 갈래가 없으면 nil.
    func ride(on lineID: String, from: Station, to: Station) -> Ride? {
        guard let line = network.lines.first(where: { $0.id == lineID }) else { return nil }
        for pattern in line.patterns {
            guard let i = pattern.stops.firstIndex(of: from.id), let j = pattern.stops.lastIndex(of: to.id), i != j,
                  i < j || !line.isOneWay(pattern) else { continue }
            let ids = i < j ? Array(pattern.stops[i...j]) : Array(pattern.stops[j...i].reversed())
            return ride(on: line, stops: ids.compactMap(network.station))
        }
        return nil
    }

    private func ride(on line: Line, stops: [Station]) -> Ride {
        let first = stops[0].id, last = stops[stops.count - 1].id
        // 내릴 역까지 가는 갈래: 끝, 경유지, 내릴 역 뒤의 역들
        var reaching: [(end: String, via: String?, rest: [String])] = []
        // 타는 역은 지나지만 내릴 역에는 안 가는 갈래의 끝
        var elsewhere = Set<String>()
        for pattern in line.patterns {
            guard let i = pattern.stops.firstIndex(of: first) else { continue }
            guard let j = pattern.stops.lastIndex(of: last), i != j, i < j || !line.isOneWay(pattern) else {
                elsewhere.formUnion([pattern.from, pattern.to])
                continue
            }
            let rest = i < j ? Array(pattern.stops[(j + 1)...]) : Array(pattern.stops[..<j].reversed())
            reaching.append((i < j ? pattern.to : pattern.from, pattern.via, rest))
        }
        var towards: [String] = []
        var beyond: [String] = []
        var vias: [String] = []
        for r in reaching {
            // 끝 이름만으로 가릴 수 없을 때만 경유지를 붙인다
            let needsVia = elsewhere.contains(r.end)
            let label = needsVia ? r.via.map { "\(r.end) via \($0)" } ?? r.end : r.end
            if !towards.contains(label) { towards.append(label) }
            if needsVia, let via = r.via, !vias.contains(via) { vias.append(via) }
            for name in r.rest.compactMap({ network.station($0)?.name }) where !beyond.contains(name) { beyond.append(name) }
        }
        let minutes = zip(stops, stops.dropFirst()).map { Self.minutes($0, $1) }.reduce(0, +)
        return Ride(line: line, stops: stops, towards: towards, beyond: beyond, vias: vias, minutes: minutes)
    }

    /// 통로로 이어진 두 역 사이를 걷는 시간 어림: 1분에 75m.
    static func walkMinutes(_ a: Station, _ b: Station) -> Double {
        guard a != b else { return 0 }
        let meters = CLLocation(latitude: a.lat, longitude: a.lng).distance(from: CLLocation(latitude: b.lat, longitude: b.lng))
        return max(1, meters / 75)
    }

    /// 두 역 사이 시간 어림: 서 있는 30초에 시속 약 36km.
    static func minutes(_ a: Station, _ b: Station) -> Double {
        let meters = CLLocation(latitude: a.lat, longitude: a.lng).distance(from: CLLocation(latitude: b.lat, longitude: b.lng))
        return 0.5 + meters / 600
    }
}

/// 가장 작은 값부터 꺼내는 더미.
private struct Heap {
    private var items: [(Double, Int)] = []

    mutating func push(_ key: Double, _ value: Int) {
        items.append((key, value))
        var i = items.count - 1
        while i > 0, items[(i - 1) / 2].0 > items[i].0 {
            items.swapAt(i, (i - 1) / 2)
            i = (i - 1) / 2
        }
    }

    mutating func pop() -> (Double, Int)? {
        guard !items.isEmpty else { return nil }
        items.swapAt(0, items.count - 1)
        let top = items.removeLast()
        var i = 0
        while true {
            let l = 2 * i + 1, r = l + 1
            var m = i
            if l < items.count, items[l].0 < items[m].0 { m = l }
            if r < items.count, items[r].0 < items[m].0 { m = r }
            if m == i { break }
            items.swapAt(i, m)
            i = m
        }
        return top
    }
}
