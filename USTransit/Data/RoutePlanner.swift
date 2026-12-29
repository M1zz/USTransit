import CoreLocation
import Foundation

/// 한 열차를 타고 가는 구간.
struct Ride: Hashable, Identifiable {
    let line: Line
    let stops: [Station]
    /// 타도 되는 열차의 행선지: 이 가운데 하나가 적힌 열차는 내릴 역까지 간다.
    let towards: [String]
    let minutes: Double

    var id: String { "\(line.id):\(stops.map(\.id).joined(separator: ","))" }
    var boarding: Station { stops[0] }
    var alighting: Station { stops[stops.count - 1] }
    var stopCount: Int { stops.count - 1 }
}

struct Route: Hashable, Identifiable {
    let rides: [Ride]

    var id: String { rides.map(\.id).joined(separator: "|") }
    var transfers: Int { rides.count - 1 }
    var stopCount: Int { rides.map(\.stopCount).reduce(0, +) }
    /// 거리로 어림한 시간: 타는 시간에 갈아탈 때마다 5분.
    var minutes: Int { Int((rides.map(\.minutes).reduce(0, +) + Double(transfers) * RoutePlanner.transferMinutes).rounded()) }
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
        // 갈아타는 값을 크게 치면 덜 갈아타는 길이 나온다
        for cost in [Self.transferMinutes, 30] {
            if let route = route(from: from, to: to, transferCost: cost), !found.contains(route) { found.append(route) }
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
                for v in atHub[u - nodes.count] { relax(v, transferCost / 2) }
            } else {
                let n = nodes[u]
                let count = network.lines[n.line].patterns[n.pattern].stops.count
                if let here = station(at: u) {
                    if let h = hub[here.group] { relax(h, transferCost / 2) }
                    for step in [-1, 1] where (0..<count).contains(n.index + step) {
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
        return rides.isEmpty ? nil : Route(rides: rides)
    }

    private func ride(_ run: [Int]) -> Ride {
        let line = network.lines[nodes[run[0]].line]
        let stops = run.compactMap(station(at:))
        var towards: [String] = []
        for pattern in line.patterns {
            guard let i = pattern.stops.firstIndex(of: stops[0].id),
                  let j = pattern.stops.lastIndex(of: stops[stops.count - 1].id), i != j else { continue }
            let end = i < j ? pattern.to : pattern.from
            if !towards.contains(end) { towards.append(end) }
        }
        let minutes = zip(stops, stops.dropFirst()).map { Self.minutes($0, $1) }.reduce(0, +)
        return Ride(line: line, stops: stops, towards: towards, minutes: minutes)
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
