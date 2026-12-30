import MapKit
import SwiftUI

/// 이 앱이 다루는 도시. 화면 코드는 길찾기 시리즈가 같고 여기만 다르다.
enum City {
    struct Fear {
        let symbol: String
        let text: LocalizedStringKey
    }

    static let appName: LocalizedStringKey = "미국길찾기"
    static let fearsTitle: LocalizedStringKey = "뉴욕에서 헷갈리는 것"
    /// 이 도시에서 처음 타는 사람이 무서워하는 것 (조사로 확인하기 전의 가정). 앱이 하나씩 답해야 할 목록이다.
    static let fears: [Fear] = [
        Fear(symbol: "forward.fill", text: "급행은 내 역을 지나쳐요"),
        Fear(symbol: "arrow.up.arrow.down", text: "방향마다 입구가 다른 역이 있어요"),
        Fear(symbol: "calendar.badge.exclamationmark", text: "주말과 밤에는 노선이 바뀌어요"),
        Fear(symbol: "tram.fill", text: "같은 승강장에 여러 노선이 와요"),
    ]
    /// 자료를 쓰는 조건으로 보여야 하는 출처 표시.
    static let credit = "Subway data obtained from the Metropolitan Transportation Authority (MTA) and redistributed by this app. This app is not licensed by or affiliated with the MTA."
    static let region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.73, longitude: -73.95),
        span: MKCoordinateSpan(latitudeDelta: 0.35, longitudeDelta: 0.35))
}
