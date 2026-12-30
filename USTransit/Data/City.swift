import MapKit
import SwiftUI

/// 이 앱이 다루는 도시. 화면 코드는 길찾기 시리즈가 같고 여기만 다르다.
enum City {
    struct Fear {
        let symbol: String
        let text: LocalizedStringKey
    }

    /// 역 이름을 몰라도 고를 수 있는 곳: 공항과 여행자가 많이 가는 곳. `id` 는 내릴 역.
    struct Place {
        let id: String
        let symbol: String
        let name: LocalizedStringResource
    }

    /// 처음 타는 사람 안내의 한 단계.
    struct GuideStep {
        let symbol: String
        let title: LocalizedStringKey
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
    static let guideTitle: LocalizedStringKey = "뉴욕 지하철 처음 타기"
    /// 이 나라에 처음 온 사람이 타기 전에 알아야 하는 것. 요금처럼 자주 바뀌는 숫자는 적지 않는다.
    static let guide: [GuideStep] = [
        GuideStep(symbol: "creditcard", title: "카드나 휴대폰을 대면 타요",
                  text: "개찰구의 OMNY 화면에 비접촉 결제가 되는 카드나 휴대폰을 대세요. 나갈 때는 찍지 않습니다."),
        GuideStep(symbol: "safari", title: "Uptown 과 Downtown",
                  text: "맨해튼에서 Uptown 은 북쪽(브롱크스, 퀸스 쪽), Downtown 은 남쪽(브루클린 쪽)으로 가는 열차입니다."),
        GuideStep(symbol: "door.left.hand.open", title: "방향마다 입구가 따로인 역이 있어요",
                  text: "계단 위 표지판에 Uptown only 나 Downtown only 라고 적혀 있으면 그 방향 승강장으로만 갑니다. 카드를 대기 전에 확인하세요."),
        GuideStep(symbol: "forward", title: "Local 과 Express",
                  text: "Express 는 큰 역에만 서고 Local 은 모든 역에 섭니다. 같은 색 노선이라도 글자나 숫자가 다르면 서는 역이 달라요."),
        GuideStep(symbol: "calendar.badge.exclamationmark", title: "주말과 밤에는 다니는 길이 바뀌어요",
                  text: "공사로 노선이 바뀌는 일이 잦습니다. 역에 붙은 안내문과 방송을 함께 확인하세요."),
        GuideStep(symbol: "airplane", title: "공항은 지하철이 바로 가지 않아요",
                  text: "JFK 공항은 에어트레인으로, 라과디아 공항은 버스로 갈아타야 합니다."),
    ]
    static let places: [Place] = [
        Place(id: "H03", symbol: "airplane", name: "JFK 공항 (A 열차, 에어트레인으로 갈아타요)"),
        Place(id: "G06", symbol: "airplane", name: "JFK 공항 (E, J, Z 열차, 에어트레인으로 갈아타요)"),
        Place(id: "G14", symbol: "airplane", name: "라과디아 공항 (Q70 버스로 갈아타요)"),
        Place(id: "127", symbol: "building.2", name: "타임스 스퀘어"),
        Place(id: "631", symbol: "train.side.front.car", name: "그랜드 센트럴 터미널"),
        Place(id: "D17", symbol: "building.2", name: "엠파이어 스테이트 빌딩"),
        Place(id: "142", symbol: "ferry", name: "자유의 여신상 배 타는 곳"),
        Place(id: "E01", symbol: "building.2", name: "9/11 메모리얼, 원 월드 트레이드 센터"),
        Place(id: "A21", symbol: "building.columns", name: "센트럴 파크, 자연사박물관"),
        Place(id: "626", symbol: "building.columns", name: "메트로폴리탄 미술관"),
        Place(id: "F12", symbol: "building.columns", name: "뉴욕 현대미술관 (MoMA)"),
        Place(id: "640", symbol: "figure.walk", name: "브루클린 브리지"),
        Place(id: "D43", symbol: "beach.umbrella", name: "코니아일랜드"),
    ]
    /// 자료를 쓰는 조건으로 보여야 하는 출처 표시.
    static let credit = "Subway data obtained from the Metropolitan Transportation Authority (MTA) and redistributed by this app. This app is not licensed by or affiliated with the MTA."
    static let region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.73, longitude: -73.95),
        span: MKCoordinateSpan(latitudeDelta: 0.35, longitudeDelta: 0.35))
}
