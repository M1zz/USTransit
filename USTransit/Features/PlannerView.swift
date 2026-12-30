import SwiftUI

/// 길찾기: 출발역과 도착역을 고르면 가는 길을 보인다.
struct PlannerView: View {
    @AppStorage("planner.from") private var fromID = ""
    @AppStorage("planner.to") private var toID = ""
    /// 가 볼 곳 이름으로 골랐는가: 누른 이름을 그대로 보여 준다
    @AppStorage("planner.from.isPlace") private var fromIsPlace = false
    @AppStorage("planner.to.isPlace") private var toIsPlace = false
    @State private var picking: Field?
    @State private var path: [Route] = []

    private enum Field: Identifiable {
        case from, to
        var id: Self { self }
    }

    private static let planner = RoutePlanner()
    private var from: Station? { Network.shared.station(fromID) }
    private var to: Station? { Network.shared.station(toID) }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    field("출발", station: from, isPlace: fromIsPlace) { picking = .from }
                    field("도착", station: to, isPlace: toIsPlace) { picking = .to }
                }
                if let from, let to {
                    let routes = Self.planner.routes(from: from, to: to)
                    if routes.isEmpty {
                        Section { Text(noRouteText(from, to)).font(.body).foregroundStyle(.secondary) }
                    } else {
                        Section {
                            ForEach(Array(routes.enumerated()), id: \.element.id) { i, route in
                                NavigationLink(value: route) { RouteCard(route: route, isFastest: i == 0) }
                            }
                        } footer: {
                            Text("시간은 거리로 어림한 값이에요. 실제 시간표와 달라요").font(.body)
                        }
                    }
                } else {
                    Section {
                        Text("출발역과 도착역을 고르면 가는 길을 알려 드려요")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
                Section { GuideLink() }
            }
            .navigationTitle(City.appName)
            .navigationDestination(for: Route.self) { RouteDetailView(route: $0) }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        (fromID, toID) = (toID, fromID)
                        (fromIsPlace, toIsPlace) = (toIsPlace, fromIsPlace)
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                    }
                    .accessibilityLabel("출발과 도착 바꾸기")
                    .disabled(from == nil && to == nil)
                }
            }
            .sheet(item: $picking) { field in
                StationPicker(title: field == .from ? "출발" : "도착") { station, isPlace in
                    if field == .from { (fromID, fromIsPlace) = (station.id, isPlace) } else { (toID, toIsPlace) = (station.id, isPlace) }
                }
            }
            #if DEBUG
            // 스토어 그림용: `-openFirstRoute` 로 켜면 첫 번째 길을 바로 연다
            .task {
                guard ProcessInfo.processInfo.arguments.contains("-openFirstRoute"), let from, let to,
                      let first = Self.planner.routes(from: from, to: to).first else { return }
                path = [first]
            }
            #endif
        }
    }

    private func noRouteText(_ from: Station, _ to: Station) -> LocalizedStringKey {
        if from == to { return "출발과 도착이 같은 역이에요" }
        return from.group == to.group ? "통로로 이어진 역이에요. 열차를 타지 않고 걸어가세요" : "길을 찾지 못했어요"
    }

    private func field(_ title: LocalizedStringKey, station: Station?, isPlace: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.body).foregroundStyle(.secondary)
                if let station {
                    if isPlace, let place = City.places.first(where: { $0.id == station.id }) {
                        Text(place.name).font(.title2.weight(.heavy)).foregroundStyle(.primary)
                        Text(station.name).font(.body).foregroundStyle(.secondary)
                    } else {
                        Text(station.name).font(.title2.weight(.heavy)).foregroundStyle(.primary)
                    }
                    StationReading(station: station)
                } else {
                    Text("역을 고르세요").font(.title2.weight(.heavy)).foregroundStyle(.tint)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// 길 하나: 갈아타는지가 가장 크게, 시간과 역 수는 옅게.
struct RouteCard: View {
    let route: Route
    let isFastest: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isFastest ? "가장 빠른 길" : "덜 갈아타는 길")
                .font(.body.weight(.bold))
                .foregroundStyle(.tint)
            Text(route.transferText)
                .font(.title2.weight(.heavy))
            HStack(spacing: 6) {
                ForEach(Array(route.rides.enumerated()), id: \.offset) { i, ride in
                    if i > 0 { Image(systemName: "chevron.right").font(.body).foregroundStyle(.secondary) }
                    LineBadge(line: ride.line)
                }
            }
            Text("약 \(route.minutes)분, \(route.stopCount)개 역")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

/// 길 자세히: 어느 행선지 열차를 타고 어디서 내리는지 구간마다.
struct RouteDetailView: View {
    let route: Route

    var body: some View {
        List {
            if let station = route.walkToBoard {
                walk("걸어서 \(station.name) 역으로 가서 타세요")
            }
            ForEach(Array(route.rides.enumerated()), id: \.element.id) { i, ride in
                if i > 0 { transfer(from: route.rides[i - 1].alighting, to: ride.boarding) }
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            LineBadge(line: ride.line)
                            Text(ride.boarding.name).font(.title3.weight(.heavy))
                        }
                        StationReading(station: ride.boarding)
                        Text("이 행선지가 적힌 열차를 타세요").font(.body).foregroundStyle(.secondary)
                        ForEach(ride.towards, id: \.self) { end in
                            Label {
                                Text(end).font(.body.weight(.bold))
                            } icon: {
                                Image(systemName: "arrow.right.circle.fill").foregroundStyle(ride.line.inkColor)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    // 끝까지 안 가는 열차: 내릴 역 뒤에서 멈추면 타도 된다
                    if ride.beyond.count > 1 {
                        DisclosureGroup {
                            ForEach(ride.beyond.dropLast(), id: \.self) { Text($0).font(.body) }
                        } label: {
                            Text("이 역까지만 가는 열차도 돼요").font(.body)
                        }
                    }
                    DisclosureGroup {
                        ForEach(ride.stops.dropFirst().dropLast()) { Text($0.name).font(.body) }
                    } label: {
                        Text("\(ride.stopCount)개 역을 가요").font(.body)
                    }
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(ride.alighting.name)에서 내려요").font(.title3.weight(.heavy))
                            StationReading(station: ride.alighting)
                        }
                    } icon: {
                        Image(systemName: "figure.walk.departure")
                    }
                }
            }
            if route.walksAtEnd {
                walk("걸어서 \(route.to.name) 역까지 가세요")
            }
        }
        .navigationTitle(route.transferText)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// 타기 전이나 내린 뒤, 통로로 이어진 옆 역까지 걷는 한 줄
    private func walk(_ text: LocalizedStringKey) -> some View {
        Section {
            Label { Text(text).font(.body.weight(.bold)) } icon: { Image(systemName: "figure.walk") }
        }
    }

    private func transfer(from: Station, to: Station) -> some View {
        Section {
            Label {
                if from == to {
                    Text("같은 역에서 갈아타요").font(.body.weight(.bold))
                } else {
                    Text("걸어서 \(to.name) 역으로 가서 갈아타요").font(.body.weight(.bold))
                }
            } icon: {
                Image(systemName: "arrow.triangle.swap")
            }
        }
    }
}

extension Route {
    var transferText: LocalizedStringKey { transfers == 0 ? "갈아타지 않아요" : "\(transfers)번 갈아타요" }
}
