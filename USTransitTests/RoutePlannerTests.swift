import XCTest
@testable import USTransit

/// 길찾기가 지켜야 하는 것: 찾은 길은 실제로 이어져 있고, 탈 열차의 행선지를 말한다.
final class RoutePlannerTests: XCTestCase {
    private let network = Network.shared
    private lazy var planner = RoutePlanner(network: network)

    func testEveryStopIsAKnownStation() {
        XCTAssertFalse(network.lines.isEmpty)
        for line in network.lines {
            XCTAssertFalse(line.patterns.isEmpty, line.id)
            for pattern in line.patterns {
                XCTAssertGreaterThan(pattern.stops.count, 1, line.id)
                for id in pattern.stops { XCTAssertNotNil(network.station(id), "\(line.id) \(id)") }
            }
        }
        for station in network.stations { XCTAssertFalse(network.lines(at: station).isEmpty, station.name) }
    }

    func testKnownTripIsFound() throws {
        let from = try XCTUnwrap(network.station("701")), to = try XCTUnwrap(network.station("142"))
        let routes = planner.routes(from: from, to: to)
        XCTAssertFalse(routes.isEmpty)
        XCTAssertEqual(routes.first?.minutes, routes.map(\.minutes).min())
        XCTAssertTrue(planner.routes(from: from, to: from).isEmpty)
    }

    /// 역을 고르게 뽑아 길을 찾고, 길마다 끊긴 데가 없는지 본다.
    func testRoutesAreConnected() {
        let stations = network.stations
        let step = max(1, stations.count / 12)
        let sample = stride(from: 0, to: stations.count, by: step).map { stations[$0] }
        var found = 0
        for from in sample {
            for to in sample where from.group != to.group {
                for route in planner.routes(from: from, to: to) {
                    found += 1
                    let label = "\(from.name) → \(to.name)"
                    XCTAssertEqual(route.rides.first?.boarding.group, from.group, label)
                    XCTAssertEqual(route.rides.last?.alighting.group, to.group, label)
                    for (a, b) in zip(route.rides, route.rides.dropFirst()) {
                        XCTAssertEqual(a.alighting.group, b.boarding.group, label)
                    }
                    for ride in route.rides {
                        XCTAssertFalse(ride.towards.isEmpty, label)
                        XCTAssertGreaterThan(ride.stops.count, 1, label)
                        XCTAssertTrue(runs(ride), "\(label): \(ride.line.id)")
                    }
                }
            }
        }
        XCTAssertGreaterThan(found, sample.count)
    }

    /// 탄 구간이 그 노선의 한 갈래 위에 순서대로 놓여 있는가.
    private func runs(_ ride: Ride) -> Bool {
        let ids = ride.stops.map(\.id)
        return ride.line.patterns.contains { pattern in
            [pattern.stops, pattern.stops.reversed()].contains { stops in
                guard let start = stops.firstIndex(of: ids[0]), start + ids.count <= stops.count else { return false }
                return Array(stops[start..<start + ids.count]) == ids
            }
        }
    }
}
