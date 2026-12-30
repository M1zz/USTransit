import CoreLocation
import SwiftUI

struct Station: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let lat: Double
    let lng: Double
    /// 통로로 이어져 갈아탈 수 있는 역 묶음. 혼자면 자기 id.
    let group: String
    let zone: String?

    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lng) }
}

struct Line: Codable, Identifiable {
    /// 한 열차가 다니는 길: 같은 노선이라도 행선지에 따라 서는 역이 다르다.
    struct Pattern: Codable, Hashable {
        let from: String
        let to: String
        let via: String?
        let stops: [String]
    }

    let id: String
    let name: String
    let mode: String
    let color: String
    let detail: String?
    let patterns: [Pattern]

    var swiftColor: Color { Color(hex: color) }
    /// 노선 색 위에 올릴 글자 색: 밝은 바탕에는 검정.
    var textColor: Color { Color.luminance(hex: color) > 0.6 ? .black : .white }

    /// 흰 바탕에 그릴 때의 노선 색: 검정 노선은 어두운 화면에서 안 보이므로 글자 색을 따른다.
    var inkColor: Color { Color.luminance(hex: color) < 0.12 ? .primary : swiftColor }

    /// 교통수단 이름은 현지 표지판 그대로 둔다.
    var modeTitle: String {
        switch mode {
        case "tube": "Underground"
        case "dlr": "DLR"
        case "elizabeth-line": "Elizabeth line"
        case "overground": "Overground"
        case "subway": "Subway"
        case "metro": "Métro"
        case "rer": "RER"
        default: mode
        }
    }
}

extension Line {
    /// 고리 구간처럼 갈 때와 올 때 서는 역이 다른 갈래는 적힌 방향으로만 다닌다 (파리 7bis, 10호선).
    /// 다른 교통수단은 갈래가 여럿이거나 같은 역이 두 이름으로 들어 있어 이렇게 가릴 수 없다.
    func isOneWay(_ pattern: Pattern) -> Bool {
        mode == "metro" && patterns.contains { $0.from == pattern.to && $0.to == pattern.from && Set($0.stops) != Set(pattern.stops) }
    }
}

extension Line: Hashable {
    static func == (a: Line, b: Line) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// 이 도시의 노선과 역. 앱에 든 network.json 에서 읽는다 (만드는 법: scripts/make_network.py).
final class Network {
    static let shared = Network()

    let source: String
    let lines: [Line]
    let stations: [Station]
    private let byID: [String: Station]
    private let served: [String: [Line]]
    private let grouped: [String: [Station]]
    /// 역 이름을 쓰는 사람의 글자로 읽은 소리 (readings.json). 그 언어 자료가 없으면 비어 있다.
    private let readings: [String: String]

    private struct File: Codable {
        let source: String
        let lines: [Line]
        let stations: [Station]
    }

    init(bundle: Bundle = .main) {
        guard let url = bundle.url(forResource: "network", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(File.self, from: data) else {
            fatalError("network.json 을 읽지 못했다")
        }
        source = file.source
        lines = file.lines
        stations = file.stations
        byID = Dictionary(uniqueKeysWithValues: file.stations.map { ($0.id, $0) })
        var served: [String: [Line]] = [:]
        for line in file.lines {
            for id in Set(line.patterns.flatMap(\.stops)) { served[id, default: []].append(line) }
        }
        self.served = served
        grouped = Dictionary(grouping: file.stations, by: \.group)
        readings = Self.readings(in: bundle, languages: Locale.preferredLanguages)
    }

    /// 쓰는 사람의 언어에 맞는 읽는 소리 표. 중국어는 간체와 번체를 가린다.
    static func readings(in bundle: Bundle, languages: [String]) -> [String: String] {
        guard let url = bundle.url(forResource: "readings", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let all = try? JSONDecoder().decode([String: [String: String]].self, from: data),
              let language = languages.first else { return [:] }
        let locale = Locale(identifier: language)
        let code = locale.language.languageCode?.identifier ?? ""
        if code == "zh" {
            let traditional = locale.language.script == .hanTraditional || ["TW", "HK", "MO"].contains(locale.region?.identifier ?? "")
            return all[traditional ? "zh-Hant" : "zh-Hans"] ?? [:]
        }
        return all[code] ?? [:]
    }

    /// 표지판에 적힌 이름을 내 글자로 읽은 소리. 이름과 같거나 자료가 없으면 nil.
    func reading(of station: Station) -> String? {
        guard let reading = readings[station.id], reading != station.name else { return nil }
        return reading
    }

    func station(_ id: String) -> Station? { byID[id] }
    func lines(at station: Station) -> [Line] { served[station.id] ?? [] }
    /// 통로로 이어진 다른 역 (이름이 다른 역).
    func linked(to station: Station) -> [Station] { (grouped[station.group] ?? []).filter { $0 != station } }
    func stations(of pattern: Line.Pattern) -> [Station] { pattern.stops.compactMap { byID[$0] } }

    var modes: [String] {
        var seen: [String] = []
        for line in lines where !seen.contains(line.mode) { seen.append(line.mode) }
        return seen
    }
}

extension Line.Pattern {
    var title: String { "\(from) ↔ \(to)" }
}

extension Color {
    init(hex: String) {
        let v = UInt32(hex, radix: 16) ?? 0x808080
        self.init(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }

    static func luminance(hex: String) -> Double {
        let v = UInt32(hex, radix: 16) ?? 0x808080
        return (0.299 * Double((v >> 16) & 0xFF) + 0.587 * Double((v >> 8) & 0xFF) + 0.114 * Double(v & 0xFF)) / 255
    }
}
