#!/usr/bin/env python3
"""docs/ 의 소개 · 지원 · 개인정보 페이지를 만든다 (GitHub Pages).

한국어는 docs/, 나머지 언어는 docs/<언어>/. 글은 모두 TEXT[언어] 한 곳에 있다.
언어를 늘릴 때는 TEXT 에 사전 하나와 scripts/privacy-kit.<언어>.html 을 더한다.

    python3 scripts/make_docs.py
"""
from pathlib import Path

REPO = 'USTransit'
# 자료 출처 표기는 원문 그대로 둔다. 언어마다 "공식 앱이 아니다" 를 그 언어로 덧붙인다(credit_note).
CREDIT = 'Subway data obtained from the Metropolitan Transportation Authority (MTA) and redistributed by this app.'
CREDIT_EN = 'This app is not licensed by or affiliated with the MTA.'
MAIL = '<a href="mailto:leeo@kakao.com">leeo@kakao.com</a>'

TEXT = {
    'ko': {
        'dir': '', 'name': '한국어', 'app': '미국길찾기',
        'tagline': '뉴욕 지하철, 어느 행선지를 타야 할까',
        'headline': '뉴욕 지하철, 전광판의 행선지로 알려 드려요',
        'lead': '출발역과 도착역을 고르면 타는 노선과 전광판에 뜨는 행선지를 알려 드립니다.',
        'sign_eyebrow': '1 TRAIN', 'sign_big': 'South Ferry 행을 타세요',
        'icon_alt': '미국길찾기 앱 아이콘', 'nav_label': '페이지', 'lang_label': '언어',
        'home': '홈', 'support': '지원', 'privacy': '개인정보 처리방침',
        'contact': f'궁금한 점이나 틀린 역 정보는 {MAIL} 으로 보내 주세요.',
        'credit_title': '자료 출처',
        'credit_note': '이 앱은 MTA 의 허가를 받았거나 MTA 와 관련된 앱이 아닙니다.',
        'features': [
            ('전광판 그대로', '뉴욕 지하철은 같은 승강장에 여러 노선이 옵니다. 내 역에 가는 열차의 노선과 행선지를 전광판에 뜨는 영어 그대로 보여 드립니다.'),
            ('처음 타는 분을 위한 안내', '개찰구에서 카드를 어떻게 대는지, Uptown 과 Downtown, Local 과 Express 가 무슨 뜻인지 타기 전에 알려 드립니다.'),
            ('공항과 가 볼 곳', 'JFK 공항이나 타임스 스퀘어처럼 가려는 곳 이름으로 역을 고를 수 있습니다.'),
            ('한글로 읽는 역 이름', '영어 역 이름 아래에 한글로 읽은 소리를 함께 보여 드립니다.'),
            ('갈아타는 곳', '어느 역에서 어느 노선으로 갈아타는지 차례대로 보여 드립니다.'),
            ('노선과 지도', '노선과 역을 노선 색 그대로 목록과 지도에서 볼 수 있습니다.'),
            ('인터넷 없이', '노선 정보가 앱 안에 있어 지하에서도 길을 찾습니다.'),
        ],
        'support_lead': '자주 묻는 질문을 먼저 확인해 보세요.',
        'faq': [
            ('어느 열차를 타야 하나요?', '출발역과 도착역을 고르면 타는 노선과 전광판에 뜨는 행선지를 알려 드립니다. 뉴욕은 행선지 이름이 줄여서 뜨기도 합니다(예: World Trade Ctr).'),
            ('"이 역까지만 가는 열차도 돼요"는 무엇인가요?', '끝까지 가지 않고 중간에서 끝나는 열차도 내릴 역을 지나면 타도 됩니다. 그런 행선지를 함께 보여 드립니다.'),
            ('시간이 실제와 달라요', '걸리는 시간은 역 사이 거리로 어림한 값입니다. 실제 시간표와 운행 상황은 역의 안내를 따라 주세요.'),
            ('요금은 안 나오나요?', '아직 없습니다. 요금은 다음 업데이트에 넣을 예정입니다.'),
            ('공사나 운행 변경도 알려 주나요?', '아니요. 실시간 운행 정보는 다루지 않습니다. 주말과 밤에는 운행이 바뀔 수 있으니 역의 안내를 함께 확인해 주세요.'),
            ('인터넷이 없어도 되나요?', '네. 노선과 역 정보가 앱 안에 들어 있어 길찾기는 인터넷 없이 됩니다. 지도 탭의 배경 지도만 인터넷이 필요합니다.'),
            ('역이나 노선이 틀렸어요', '앱의 정보 탭에서 의견 보내기로 알려 주시거나 메일로 보내 주시면 다음 업데이트에 고치겠습니다.'),
        ],
        'privacy_desc': '미국길찾기는 개인정보를 모으지 않습니다.',
        'privacy_lead': '미국길찾기는 계정, 광고, 추적이 없습니다. 위치와 카메라도 쓰지 않습니다.',
        'privacy_cards': [
            ('위치 · 카메라', '이 앱은 위치와 카메라를 쓰지 않습니다. 권한을 묻지 않습니다.'),
            ('기기에 남는 것', '마지막으로 고른 출발역과 도착역, 마지막으로 본 탭이 기기 안에 남습니다. 앱을 지우면 함께 지워집니다.'),
            ('지도', '지도 탭은 Apple 지도를 씁니다. 지도를 그리는 데 필요한 요청은 Apple 의 개인정보 처리방침을 따릅니다.'),
            ('의견 보내기', '앱에서 의견을 보내면 그 내용을 받습니다. 답장받을 이름과 이메일은 적었을 때만 받으며, 답하는 데만 씁니다.'),
            ('바뀔 때', '이 방침이 바뀌면 이 페이지에 먼저 알립니다.', '시행일: 2026년 12월 30일'),
        ],
    },
    'en': {
        'dir': 'en/', 'name': 'English', 'app': 'US Transit',
        'tagline': 'NYC subway, by the destination on the sign',
        'headline': 'Know which NYC subway train is yours',
        'lead': 'Pick two stations and see the line to take and the destination shown on the platform sign.',
        'sign_eyebrow': '1 TRAIN', 'sign_big': 'Take the South Ferry train',
        'icon_alt': 'US Transit app icon', 'nav_label': 'Pages', 'lang_label': 'Language',
        'home': 'Home', 'support': 'Support', 'privacy': 'Privacy Policy',
        'contact': f'Questions or wrong station info? Email {MAIL}.',
        'credit_title': 'Data sources',
        'features': [
            ('Matches the platform sign', 'In New York, several lines share one platform. The app shows the line and the destinations that reach your stop, worded as they appear on the sign.'),
            ('First-time rider guide', 'How to tap in at the turnstile, and what Uptown, Downtown, Local and Express mean, explained before you ride.'),
            ('Airports and sights', 'Pick a station by where you are going, such as JFK Airport or Times Square.'),
            ('Transfers', 'See where to change and which line to change to, step by step.'),
            ('Lines and map', 'Browse lines and stations in their line colors, as a list or on a map.'),
            ('Works offline', 'Network data is stored in the app, so it works underground.'),
        ],
        'support_lead': 'Check the common questions first.',
        'faq': [
            ('Which train should I take?', 'Pick where you start and where you are going. The app shows the line to take and the destination shown on the platform sign. In New York, signs often shorten names, for example World Trade Ctr.'),
            ('What does "Trains ending here work too" mean?', 'Some trains stop short of the end of the line. If they still pass your stop, you can board them. The app lists those destinations as well.'),
            ('The times do not match reality', 'Journey times are estimates based on the distance between stations. For real timetables and service changes, follow the notices in the station.'),
            ('Does it show fares?', 'Not yet. Fares are planned for a later update.'),
            ('Does it know about closures or service changes?', 'No. The app has no live service information. Service can change at night and on weekends, so check station notices too.'),
            ('Does it work offline?', 'Yes. Lines and stations are stored in the app, so route finding works without a connection. Only the background map in the Map tab needs the internet.'),
            ('A station or line is wrong', 'Send feedback from the Info tab in the app, or email us, and it will be fixed in the next update.'),
        ],
        'privacy_desc': 'US Transit does not collect personal information.',
        'privacy_lead': 'US Transit has no accounts, no ads and no tracking. It does not use your location or camera.',
        'privacy_cards': [
            ('Location and camera', 'This app does not use your location or camera, and never asks for those permissions.'),
            ('What stays on your device', 'The last stations you picked and the last tab you viewed stay on your device. Deleting the app removes them.'),
            ('Maps', "The Map tab uses Apple Maps. Requests needed to draw the map are covered by Apple's privacy policy."),
            ('Sending feedback', 'When you send feedback from the app, we receive what you wrote. A name and email are received only if you enter them, and are used only to reply.'),
            ('Changes', 'If this policy changes, this page is updated first.', 'Effective: December 30, 2026'),
        ],
    },
    'ja': {
        'dir': 'ja/', 'name': '日本語', 'app': 'アメリカ路線ナビ',
        'tagline': 'ニューヨーク地下鉄、どの行き先に乗る？',
        'headline': 'ニューヨーク地下鉄を、案内表示の行き先でご案内',
        'lead': '出発駅と到着駅を選ぶと、乗る路線とホームの案内表示に出る行き先がわかります。',
        'sign_eyebrow': '1 TRAIN', 'sign_big': 'South Ferry 行きに乗ります',
        'icon_alt': 'アメリカ路線ナビのアプリアイコン', 'nav_label': 'ページ', 'lang_label': '言語',
        'home': 'ホーム', 'support': 'サポート', 'privacy': 'プライバシーポリシー',
        'contact': f'ご質問や駅情報の誤りは {MAIL} までお知らせください。',
        'credit_title': 'データの出典',
        'credit_note': 'このアプリは MTA の許諾を受けたものでも、MTA と関係のあるものでもありません。',
        'features': [
            ('案内表示そのまま', 'ニューヨークの地下鉄は、同じホームにいくつもの路線が来ます。目的の駅に行く列車の路線と行き先を、表示に出る英語のまま見せます。'),
            ('はじめて乗る方へのガイド', '改札でのタッチのしかたや、Uptown と Downtown、Local と Express の意味を、乗る前に確認できます。'),
            ('空港と観光スポット', 'JFK空港やタイムズスクエアなど、行きたい場所の名前で駅を選べます。'),
            ('駅名にカタカナの読み', '英語の駅名の下に、カタカナの読みを表示します。'),
            ('乗り換え', 'どの駅でどの路線に乗り換えるかを、順番に表示します。'),
            ('路線とマップ', '路線と駅を、路線の色のままリストとマップで見られます。'),
            ('オフラインでも', '路線データはアプリに入っているので、地下でもルートを調べられます。'),
        ],
        'support_lead': 'まずは、よくある質問をご確認ください。',
        'faq': [
            ('どの列車に乗ればいいですか？', '出発駅と到着駅を選ぶと、乗る路線とホームの案内表示に出る行き先をお伝えします。ニューヨークでは行き先が省略して表示されることがあります（例：World Trade Ctr）。'),
            ('「この駅止まりの列車でも大丈夫です」とは？', '終点まで行かず途中で終わる列車でも、降りる駅を通るなら乗って大丈夫です。そうした行き先もあわせて表示します。'),
            ('時間が実際と違います', '所要時間は駅間の距離から計算した目安です。実際の時刻表や運行状況は、駅の案内に従ってください。'),
            ('運賃は表示されますか？', 'まだ対応していません。今後のアップデートで追加する予定です。'),
            ('工事や運行の変更もわかりますか？', 'いいえ。リアルタイムの運行情報は扱っていません。週末と夜は運行が変わることがあるので、駅の案内もあわせてご確認ください。'),
            ('インターネットがなくても使えますか？', 'はい。路線と駅のデータはアプリに入っているので、ルート検索は通信なしで使えます。インターネットが必要なのは、マップタブの背景地図だけです。'),
            ('駅や路線が間違っています', 'アプリの情報タブからご意見を送るか、メールでお知らせください。次のアップデートで修正します。'),
        ],
        'privacy_desc': 'アメリカ路線ナビは個人情報を集めません。',
        'privacy_lead': 'アメリカ路線ナビには、アカウントも広告もトラッキングもありません。位置情報とカメラも使いません。',
        'privacy_cards': [
            ('位置情報とカメラ', 'このアプリは位置情報とカメラを使いません。許可を求めることもありません。'),
            ('デバイスに残るもの', '最後に選んだ出発駅と到着駅、最後に見たタブがデバイス内に残ります。アプリを削除すると一緒に消えます。'),
            ('マップ', 'マップタブは Apple のマップを使います。地図の表示に必要な通信には、Apple のプライバシーポリシーが適用されます。'),
            ('ご意見の送信', 'アプリからご意見を送ると、その内容を受け取ります。返信用の名前とメールアドレスは入力した場合のみ受け取り、返信にだけ使います。'),
            ('変更について', 'このポリシーを変更するときは、まずこのページでお知らせします。', '施行日：2026年12月30日'),
        ],
    },
    'zh-Hans': {
        'dir': 'zh-Hans/', 'name': '简体中文', 'app': '美国地铁指南',
        'tagline': '纽约地铁，该上哪个终点站的车',
        'headline': '纽约地铁，按显示屏上的终点站告诉你怎么坐',
        'lead': '选好出发站和到达站，就告诉你该坐哪条线路，以及站台显示屏上的终点站。',
        'sign_eyebrow': '1 TRAIN', 'sign_big': '乘坐开往 South Ferry 的列车',
        'icon_alt': '美国地铁指南 App 图标', 'nav_label': '页面', 'lang_label': '语言',
        'home': '首页', 'support': '支持', 'privacy': '隐私政策',
        'contact': f'有疑问或发现车站信息有误，请发邮件到 {MAIL}。',
        'credit_title': '数据来源',
        'credit_note': '本 App 未获得 MTA 授权，与 MTA 没有关联。',
        'features': [
            ('和显示屏一模一样', '纽约地铁的同一个站台会来好几条线路的车。能到你那一站的列车，线路和终点站都按显示屏上的英文原样显示。'),
            ('新手乘车指南', '闸机怎么刷，Uptown 和 Downtown、Local 和 Express 是什么意思，上车前先看一遍。'),
            ('机场和景点', '肯尼迪机场、时代广场，直接按想去的地方选车站。'),
            ('站名配中文读音', '英文站名下方会显示中文读音。'),
            ('换乘', '在哪一站换乘哪条线路，一步一步列出来。'),
            ('线路和地图', '线路和车站按线路颜色显示，可以看列表，也可以看地图。'),
            ('没有网络也能用', '线路数据都在 App 里，在地下也能查路线。'),
        ],
        'support_lead': '请先看看常见问题。',
        'faq': [
            ('我该上哪一趟车？', '选好出发站和到达站，App 会告诉你该坐哪条线路，以及站台显示屏上的终点站。纽约的显示屏有时会把站名缩写，例如 World Trade Ctr。'),
            ('“只开到以下车站的列车也可以坐”是什么意思？', '有些列车不开到终点，中途就到站。只要它经过你要下的站，就可以坐。这类终点站也会一并列出来。'),
            ('时间和实际不一样', '用时是按站间距离估算的。实际的时刻表和运行情况，请以车站内的通知为准。'),
            ('能查票价吗？', '目前还不能。票价计划在之后的更新中加入。'),
            ('能知道施工或线路调整吗？', '不能。App 不提供实时运行信息。周末和夜间线路可能有变化，请同时留意车站内的通知。'),
            ('没有网络也能用吗？', '可以。线路和车站数据都在 App 里，查路线不需要网络。只有地图页的底图需要联网。'),
            ('车站或线路有错误', '请在 App 的“关于”页发送反馈，或发邮件告诉我们，下次更新时会改正。'),
        ],
        'privacy_desc': '美国地铁指南不收集个人信息。',
        'privacy_lead': '美国地铁指南没有账号，没有广告，不做跟踪，也不使用位置和相机。',
        'privacy_cards': [
            ('位置和相机', '本 App 不使用位置和相机，也不会请求这些权限。'),
            ('留在设备上的内容', '你最后选的出发站和到达站，以及最后查看的页面，会保存在设备上。删除 App 时会一并删除。'),
            ('地图', '地图页使用 Apple 地图。显示地图所需的请求适用 Apple 的隐私政策。'),
            ('发送反馈', '你在 App 中发送反馈时，我们会收到你写的内容。只有在你填写时才会收到用于回复的姓名和邮箱，并且只用于回复。'),
            ('政策变更', '本政策如有变更，会先在此页面公布。', '生效日期：2026年12月30日'),
        ],
    },
    'zh-Hant': {
        'dir': 'zh-Hant/', 'name': '繁體中文', 'app': '美國地鐵指南',
        'tagline': '紐約地鐵，該搭往哪個終點的車',
        'headline': '紐約地鐵，照看板上的終點告訴你怎麼搭',
        'lead': '選好出發站和抵達站，就告訴你該搭哪條路線，以及月台看板上的終點。',
        'sign_eyebrow': '1 TRAIN', 'sign_big': '搭乘開往 South Ferry 的列車',
        'icon_alt': '美國地鐵指南 App 圖像', 'nav_label': '頁面', 'lang_label': '語言',
        'home': '首頁', 'support': '支援', 'privacy': '隱私權政策',
        'contact': f'有疑問或發現車站資訊有誤，請寄信到 {MAIL}。',
        'credit_title': '資料來源',
        'credit_note': '本 App 未獲 MTA 授權，與 MTA 沒有關聯。',
        'features': [
            ('和看板一模一樣', '紐約地鐵的同一個月台會來好幾條路線的車。能到你那一站的列車，路線和終點都照看板上的英文原樣顯示。'),
            ('第一次搭車指南', '閘門怎麼感應，Uptown 和 Downtown、Local 和 Express 是什麼意思，上車前先看一遍。'),
            ('機場與景點', '甘迺迪機場、時代廣場，直接用想去的地方選車站。'),
            ('站名附中文讀音', '英文站名下方會顯示中文讀音。'),
            ('轉乘', '在哪一站轉乘哪條路線，一步一步列出來。'),
            ('路線和地圖', '路線和車站依路線顏色顯示，可以看列表，也可以看地圖。'),
            ('沒有網路也能用', '路線資料都在 App 裡，在地下也能查路線。'),
        ],
        'support_lead': '請先看看常見問題。',
        'faq': [
            ('我該搭哪一班車？', '選好出發站和抵達站，App 會告訴你該搭哪條路線，以及月台看板上的終點。紐約的看板有時會把站名縮寫，例如 World Trade Ctr。'),
            ('「只開到這些站的列車也可以搭」是什麼意思？', '有些列車不開到終點，中途就到站。只要它經過你要下的站，就可以搭。這類終點也會一併列出來。'),
            ('時間和實際不一樣', '乘車時間是依站間距離估算的。實際的時刻表和營運狀況，請以車站公告為準。'),
            ('可以查票價嗎？', '目前還不行。票價預計在之後的更新中加入。'),
            ('會顯示施工或路線調整嗎？', '不會。App 不提供即時營運資訊。週末和深夜路線可能變動，請同時留意車站公告。'),
            ('沒有網路也能用嗎？', '可以。路線和車站資料都在 App 裡，查路線不需要網路。只有地圖頁的底圖需要連線。'),
            ('車站或路線有錯誤', '請在 App 的「關於」頁傳送意見，或寄信告訴我們，下次更新時會修正。'),
        ],
        'privacy_desc': '美國地鐵指南不蒐集個人資料。',
        'privacy_lead': '美國地鐵指南沒有帳號，沒有廣告，不做追蹤，也不使用位置和相機。',
        'privacy_cards': [
            ('位置和相機', '本 App 不使用位置和相機，也不會要求這些權限。'),
            ('留在裝置上的內容', '你最後選的出發站和抵達站，以及最後查看的頁面，會儲存在裝置上。刪除 App 時會一併刪除。'),
            ('地圖', '地圖頁使用 Apple 地圖。顯示地圖所需的要求適用 Apple 的隱私權政策。'),
            ('傳送意見', '你在 App 中傳送意見時，我們會收到你寫的內容。只有在你填寫時才會收到用於回覆的姓名和電子郵件，而且只用於回覆。'),
            ('政策變更', '本政策如有變更，會先在此頁面公布。', '生效日期：2026年12月30日'),
        ],
    },
    'es': {
        'dir': 'es/', 'name': 'Español', 'app': 'US Transit',
        'tagline': 'Metro de Nueva York, por el destino del panel',
        'headline': 'Sabrás qué tren del metro de Nueva York es el tuyo',
        'lead': 'Elige dos estaciones y verás la línea que debes tomar y el destino que aparece en el panel del andén.',
        'sign_eyebrow': '1 TRAIN', 'sign_big': 'Sube al tren a South Ferry',
        'icon_alt': 'Icono de la app US Transit', 'nav_label': 'Páginas', 'lang_label': 'Idioma',
        'home': 'Inicio', 'support': 'Ayuda', 'privacy': 'Política de privacidad',
        'contact': f'¿Dudas o algún dato de estación incorrecto? Escribe a {MAIL}.',
        'credit_title': 'Fuente de los datos',
        'credit_note': 'Esta app no cuenta con licencia de la MTA ni está afiliada a ella.',
        'features': [
            ('Igual que en el panel', 'En Nueva York, varias líneas comparten andén. La app muestra la línea y los destinos que llegan a tu estación, escritos como en el panel.'),
            ('Guía para tu primer viaje', 'Cómo pasar el torniquete y qué significan Uptown, Downtown, Local y Express, explicado antes de entrar.'),
            ('Aeropuertos y lugares de interés', 'Elige la estación por el sitio al que vas, como el aeropuerto JFK o Times Square.'),
            ('Transbordos', 'Verás paso a paso dónde cambiar y a qué línea.'),
            ('Líneas y mapa', 'Consulta líneas y estaciones con el color de cada línea, en lista o en el mapa.'),
            ('Funciona sin conexión', 'Los datos de la red están en la app, así que funciona bajo tierra.'),
        ],
        'support_lead': 'Consulta primero las preguntas frecuentes.',
        'faq': [
            ('¿Qué tren tengo que tomar?', 'Elige de dónde sales y adónde vas. La app muestra la línea que debes tomar y el destino que aparece en el panel del andén. En Nueva York los paneles suelen abreviar los nombres, por ejemplo World Trade Ctr.'),
            ('¿Qué significa «También te sirven los trenes que terminan en estas estaciones»?', 'Algunos trenes no llegan al final de la línea. Si aun así pasan por tu estación, puedes subir. La app también indica esos destinos.'),
            ('Los tiempos no coinciden con la realidad', 'Los tiempos de viaje son estimaciones basadas en la distancia entre estaciones. Para los horarios reales y los cambios de servicio, sigue los avisos de la estación.'),
            ('¿Muestra las tarifas?', 'Todavía no. Están previstas para una actualización posterior.'),
            ('¿Avisa de obras o cambios de servicio?', 'No. La app no tiene información del servicio en tiempo real. El servicio puede cambiar por la noche y los fines de semana, así que consulta también los avisos de la estación.'),
            ('¿Funciona sin conexión?', 'Sí. Las líneas y estaciones están guardadas en la app, así que puedes buscar rutas sin conexión. Solo el mapa de fondo de la pestaña Mapa necesita internet.'),
            ('Una estación o una línea está mal', 'Envíanos tu comentario desde la pestaña Información de la app, o escríbenos por correo, y lo corregiremos en la próxima actualización.'),
        ],
        'privacy_desc': 'US Transit no recopila información personal.',
        'privacy_lead': 'US Transit no tiene cuentas, anuncios ni seguimiento. No usa tu ubicación ni la cámara.',
        'privacy_cards': [
            ('Ubicación y cámara', 'Esta app no usa tu ubicación ni la cámara, y nunca pide esos permisos.'),
            ('Lo que queda en tu dispositivo', 'Las últimas estaciones que elegiste y la última pestaña que viste se guardan en tu dispositivo. Al eliminar la app, se borran.'),
            ('Mapas', 'La pestaña Mapa usa Mapas de Apple. Las solicitudes necesarias para dibujar el mapa se rigen por la política de privacidad de Apple.'),
            ('Envío de comentarios', 'Cuando envías un comentario desde la app, recibimos lo que has escrito. El nombre y el correo solo se reciben si los indicas, y solo se usan para responderte.'),
            ('Cambios', 'Si esta política cambia, esta página se actualiza primero.', 'En vigor desde el 30 de diciembre de 2026'),
        ],
    },
    'fr': {
        'dir': 'fr/', 'name': 'Français', 'app': 'US Transit',
        'tagline': 'Métro de New York, selon la destination affichée',
        'headline': 'Sachez quel métro prendre à New York',
        'lead': 'Choisissez deux stations et voyez la ligne à prendre ainsi que la destination affichée sur le quai.',
        'sign_eyebrow': '1 TRAIN', 'sign_big': 'Prenez le train pour South Ferry',
        'icon_alt': 'Icône de l’app US Transit', 'nav_label': 'Pages', 'lang_label': 'Langue',
        'home': 'Accueil', 'support': 'Assistance', 'privacy': 'Politique de confidentialité',
        'contact': f'Une question ou une erreur sur une station ? Écrivez à {MAIL}.',
        'credit_title': 'Source des données',
        'credit_note': 'Cette app n’est ni agréée par la MTA ni affiliée à celle-ci.',
        'features': [
            ('Comme sur le panneau', 'À New York, plusieurs lignes partagent le même quai. L’app affiche la ligne et les destinations qui desservent votre station, écrites comme sur le panneau.'),
            ('Guide du premier trajet', 'Comment passer le tourniquet et ce que veulent dire Uptown, Downtown, Local et Express, expliqué avant le départ.'),
            ('Aéroports et lieux à visiter', 'Choisissez une station d’après l’endroit où vous allez, comme l’aéroport JFK ou Times Square.'),
            ('Correspondances', 'Voyez étape par étape où changer et quelle ligne prendre ensuite.'),
            ('Lignes et plan', 'Parcourez les lignes et les stations aux couleurs de chaque ligne, en liste ou sur le plan.'),
            ('Fonctionne hors ligne', 'Les données du réseau sont enregistrées dans l’app : elle fonctionne aussi sous terre.'),
        ],
        'support_lead': 'Consultez d’abord les questions fréquentes.',
        'faq': [
            ('Quel train dois-je prendre ?', 'Choisissez votre station de départ et votre station d’arrivée. L’app indique la ligne à prendre et la destination affichée sur le quai. À New York, les panneaux abrègent souvent les noms, par exemple World Trade Ctr.'),
            ('Que signifie « Les trains dont le terminus est l’une de ces stations conviennent aussi » ?', 'Certains trains n’atteignent pas le bout de la ligne. S’ils passent quand même par votre station, vous pouvez les prendre. L’app indique aussi ces destinations.'),
            ('Les durées ne correspondent pas à la réalité', 'Les durées de trajet sont des estimations calculées d’après la distance entre les stations. Pour les horaires réels et les changements de service, suivez les informations affichées en station.'),
            ('Les tarifs sont-ils indiqués ?', 'Pas encore. Ils sont prévus pour une prochaine mise à jour.'),
            ('L’app signale-t-elle les travaux ou les changements de service ?', 'Non. L’app ne propose pas d’info trafic en temps réel. Le service peut changer la nuit et le week-end : consultez aussi les affiches en station.'),
            ('Fonctionne-t-elle hors ligne ?', 'Oui. Les lignes et les stations sont enregistrées dans l’app : la recherche de trajet fonctionne sans connexion. Seul le fond de carte de l’onglet Plan a besoin d’Internet.'),
            ('Une station ou une ligne est incorrecte', 'Envoyez-nous un avis depuis l’onglet À propos de l’app, ou écrivez-nous par e-mail : ce sera corrigé dans la prochaine mise à jour.'),
        ],
        'privacy_desc': 'US Transit ne collecte aucune donnée personnelle.',
        'privacy_lead': 'US Transit n’a ni compte, ni publicité, ni suivi. L’app n’utilise ni votre position ni l’appareil photo.',
        'privacy_cards': [
            ('Position et appareil photo', 'Cette app n’utilise ni votre position ni l’appareil photo, et ne demande jamais ces autorisations.'),
            ('Ce qui reste sur votre appareil', 'Les dernières stations choisies et le dernier onglet consulté restent sur votre appareil. Ils sont effacés lorsque vous supprimez l’app.'),
            ('Plans', 'L’onglet Plan utilise Plans d’Apple. Les requêtes nécessaires à l’affichage de la carte relèvent de la politique de confidentialité d’Apple.'),
            ('Envoi d’avis', 'Lorsque vous envoyez un avis depuis l’app, nous recevons ce que vous avez écrit. Le nom et l’e-mail ne sont reçus que si vous les indiquez, et ne servent qu’à vous répondre.'),
            ('Modifications', 'Si cette politique change, cette page est mise à jour en premier.', 'En vigueur depuis le 30 décembre 2026'),
        ],
    },
    'de': {
        'dir': 'de/', 'name': 'Deutsch', 'app': 'US Transit',
        'tagline': 'New Yorker Subway, nach dem Fahrtziel auf der Anzeige',
        'headline': 'Welcher Zug der New Yorker Subway ist deiner?',
        'lead': 'Wähle zwei Stationen und sieh die Linie, die du nimmst, und das Fahrtziel, das auf der Anzeige am Bahnsteig steht.',
        'sign_eyebrow': '1 TRAIN', 'sign_big': 'Nimm den Zug nach South Ferry',
        'icon_alt': 'App-Symbol von US Transit', 'nav_label': 'Seiten', 'lang_label': 'Sprache',
        'home': 'Start', 'support': 'Hilfe', 'privacy': 'Datenschutz',
        'contact': f'Fragen oder falsche Angaben zu einer Station? Schreib an {MAIL}.',
        'credit_title': 'Datenquelle',
        'credit_note': 'Diese App ist weder von der MTA lizenziert noch mit ihr verbunden.',
        'features': [
            ('Wie auf der Anzeige', 'In New York halten mehrere Linien am selben Bahnsteig. Die App zeigt die Linie und die Fahrtziele, die zu deiner Station fahren, im Wortlaut der Anzeige.'),
            ('Tipps für die erste Fahrt', 'Wie du durchs Drehkreuz kommst und was Uptown, Downtown, Local und Express bedeuten, erklärt vor der Fahrt.'),
            ('Flughäfen und Sehenswürdigkeiten', 'Wähle die Station nach deinem Ziel, zum Beispiel Flughafen JFK oder Times Square.'),
            ('Umsteigen', 'Sieh Schritt für Schritt, wo du umsteigst und in welche Linie.'),
            ('Linien und Karte', 'Linien und Stationen in ihren Linienfarben, als Liste oder auf der Karte.'),
            ('Funktioniert offline', 'Die Netzdaten sind in der App gespeichert, sie funktioniert also auch im Untergrund.'),
        ],
        'support_lead': 'Sieh dir zuerst die häufigen Fragen an.',
        'faq': [
            ('Welchen Zug muss ich nehmen?', 'Wähle Start und Ziel. Die App zeigt die Linie, die du nimmst, und das Fahrtziel, das auf der Anzeige am Bahnsteig steht. In New York kürzen die Anzeigen Namen oft ab, zum Beispiel World Trade Ctr.'),
            ('Was bedeutet „Züge, die an diesen Stationen enden, passen auch“?', 'Manche Züge fahren nicht bis zum Ende der Linie. Wenn sie trotzdem an deiner Station halten, kannst du einsteigen. Die App nennt auch diese Fahrtziele.'),
            ('Die Zeiten stimmen nicht mit der Wirklichkeit überein', 'Fahrzeiten sind Schätzungen anhand der Entfernung zwischen den Stationen. Für echte Fahrpläne und Änderungen im Betrieb gelten die Hinweise in der Station.'),
            ('Zeigt die App Fahrpreise?', 'Noch nicht. Fahrpreise sind für ein späteres Update geplant.'),
            ('Kennt die App Sperrungen oder Änderungen im Betrieb?', 'Nein. Die App hat keine Live-Betriebsinfos. Nachts und am Wochenende kann sich der Betrieb ändern, achte deshalb auch auf die Hinweise in der Station.'),
            ('Funktioniert die App offline?', 'Ja. Linien und Stationen sind in der App gespeichert, die Routensuche klappt also ohne Verbindung. Nur die Hintergrundkarte im Tab Karte braucht Internet.'),
            ('Eine Station oder Linie ist falsch', 'Sende Feedback über den Tab Info in der App oder schreib uns eine E-Mail. Wir korrigieren es im nächsten Update.'),
        ],
        'privacy_desc': 'US Transit erhebt keine personenbezogenen Daten.',
        'privacy_lead': 'US Transit hat keine Konten, keine Werbung und kein Tracking. Die App nutzt weder deinen Standort noch die Kamera.',
        'privacy_cards': [
            ('Standort und Kamera', 'Diese App nutzt weder deinen Standort noch die Kamera und fragt nie nach diesen Berechtigungen.'),
            ('Was auf deinem Gerät bleibt', 'Die zuletzt gewählten Stationen und der zuletzt geöffnete Tab bleiben auf deinem Gerät. Wenn du die App löschst, werden sie entfernt.'),
            ('Karten', 'Der Tab Karte nutzt Apple Karten. Für Anfragen, die zum Zeichnen der Karte nötig sind, gilt die Datenschutzrichtlinie von Apple.'),
            ('Feedback senden', 'Wenn du Feedback aus der App sendest, erhalten wir deinen Text. Name und E-Mail erhalten wir nur, wenn du sie angibst, und nutzen sie nur für die Antwort.'),
            ('Änderungen', 'Wenn sich diese Erklärung ändert, wird zuerst diese Seite aktualisiert.', 'Gültig ab: 30. Dezember 2026'),
        ],
    },
}

BASE = f"https://m1zz.github.io/{REPO}/"
ROOT = Path(__file__).resolve().parent
DOCS = ROOT.parent / "docs"
PAGES = [("index.html", "home"), ("support.html", "support"), ("privacy.html", "privacy")]


def url(lang, name):
    return BASE + TEXT[lang]["dir"] + ("" if name == "index.html" else name)


def page(lang, name, title, description, body):
    T = TEXT[lang]
    up = "../" if T["dir"] else ""
    nav = "\n".join(
        f'    <a href="{n}"' + (' aria-current="page"' if n == name else "") + f">{T[key]}</a>"
        for n, key in PAGES
    )
    alternates = "\n".join(f'<link rel="alternate" hreflang="{code}" href="{url(code, name)}">' for code in TEXT)
    switch = " · ".join(
        f'<a href="{up}{TEXT[code]["dir"]}{name}" hreflang="{code}" lang="{code}"'
        + (' aria-current="page"' if code == lang else "") + f'>{TEXT[code]["name"]}</a>'
        for code in TEXT
    )
    return f"""<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>{title}</title>
<meta name="description" content="{description}">
<link rel="canonical" href="{url(lang, name)}">
{alternates}
<link rel="stylesheet" href="{up}style.css">
<link rel="icon" href="{up}icon.png">
<link rel="apple-touch-icon" href="{up}icon.png">
</head>
<body>
<div class="container">

  <header class="site">
    <img src="{up}icon.png" alt="{T["icon_alt"]}">
    <div>
      <div class="title">{T["app"]}</div>
      <div class="subtitle">{T["tagline"]}</div>
    </div>
  </header>

  <nav class="pages" aria-label="{T["nav_label"]}">
{nav}
  </nav>

  <main>
{body}
    <div class="contact">
      {T["contact"]}
    </div>
  </main>

  <footer class="site">
    © 2026 Leeo · <a href="support.html">{T["support"]}</a> · <a href="privacy.html">{T["privacy"]}</a>
    <nav aria-label="{T["lang_label"]}">{switch}</nav>
  </footer>
</div>
</body>
</html>
"""


def card(title, *paras):
    return '    <div class="card">\n      <h3>' + title + "</h3>\n" + "".join(f"      <p>{p}</p>\n" for p in paras) + "    </div>\n"


def home(T):
    out = f'    <h1>{T["headline"]}</h1>\n    <p class="lead">{T["lead"]}</p>\n'
    out += f'    <div class="sign"><div class="eyebrow">{T["sign_eyebrow"]}</div><div class="big">{T["sign_big"]}</div></div>\n'
    for t, p in T["features"]:
        out += card(t, p)
    credit = " ".join(filter(None, [CREDIT, T.get("credit_note"), CREDIT_EN]))
    out += f'    <h2>{T["credit_title"]}</h2>\n    <div class="card"><p>{credit}</p></div>\n'
    return out


def support(T):
    out = f'    <h1>{T["support"]}</h1>\n    <p class="lead">{T["support_lead"]}</p>\n'
    for t, p in T["faq"]:
        out += card(t, p)
    return out


def privacy(lang, T):
    kit = (ROOT / f"privacy-kit.{lang}.html").read_text(encoding="utf-8")
    out = f'    <h1>{T["privacy"]}</h1>\n    <p class="lead">{T["privacy_lead"]}</p>\n'
    out += f'    <div class="card">{kit}</div>\n'
    for c in T["privacy_cards"]:
        out += card(*c)
    return out


def main():
    sep = " · "
    for lang, T in TEXT.items():
        d = DOCS / T["dir"]
        d.mkdir(parents=True, exist_ok=True)
        (d / "index.html").write_text(page(lang, "index.html", T["app"] + sep + T["tagline"], T["lead"], home(T)), encoding="utf-8")
        (d / "support.html").write_text(page(lang, "support.html", T["support"] + sep + T["app"], T["lead"], support(T)), encoding="utf-8")
        (d / "privacy.html").write_text(page(lang, "privacy.html", T["privacy"] + sep + T["app"], T["privacy_desc"], privacy(lang, T)), encoding="utf-8")
    print("docs 를 만들었습니다:", DOCS)


if __name__ == "__main__":
    main()
