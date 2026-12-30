import Foundation
import LeeoKit

/// LeeoKit 계약. 켜는 것은 앱 시작의 `LeeoKit.bootstrap` 한 줄: 실행 횟수 · 크래시 진단 · 사용 통계.
/// 의견 보내기는 정보 탭의 `LeeoSupportSection`.
enum USTransitSpec: LeeoAppSpec {
    static let appName = "미국길찾기"
    static let developerEmail = "leeo@kakao.com"
    static let feedback = LeeoFeedbackConfig(
        containerIdentifier: "iCloud.com.Ysoup.FeedbackHub",
        appIdentifier: "com.leeo.ustransit"
    )
    private static let site = "https://m1zz.github.io/USTransit/" + (Locale.preferredLanguages.first?.hasPrefix("ko") == true ? "" : "en/")
    static let legal = LeeoLegalConfig(
        privacyURL: URL(string: site + "privacy.html")!,
        supportURL: URL(string: site + "support.html")!
    )
    static let monetization = LeeoMonetization.free
    /// 익명 사용 통계: 하루 한 번 연 날 · 사용현황을 피드백 허브로
    static let analytics: any LeeoAnalytics = LeeoUsageAnalytics(spec: USTransitSpec.self)
    /// 앞으로 만들 것 (정보 ▸ 앞으로 만들 기능). 사용자가 기다릴 만한 것만 적는다.
    static var roadmap: [LeeoRoadmapItem] {[
        .init(id: "board.camera", status: .planned,
              title: NSLocalizedString("전광판을 비춰서 확인", comment: "Roadmap item"),
              detail: NSLocalizedString("승강장에서 전광판을 비추면 이 열차를 타도 되는지 알려 드려요.", comment: "Roadmap item detail")),
        .init(id: "fares", status: .planned,
              title: NSLocalizedString("요금을 금액으로", comment: "Roadmap item"),
              detail: NSLocalizedString("가는 길마다 얼마가 드는지 보여 드려요.", comment: "Roadmap item detail")),
        .init(id: "times", status: .planned,
              title: NSLocalizedString("실제 시간표로 걸리는 시간", comment: "Roadmap item"),
              detail: NSLocalizedString("지금은 거리로 어림한 시간이에요. 시간표를 넣어 더 맞게 알려 드려요.", comment: "Roadmap item detail")),
    ]}
}
