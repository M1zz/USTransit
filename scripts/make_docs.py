#!/usr/bin/env python3
"""docs/ 의 소개 · 지원 · 개인정보 페이지를 만든다 (GitHub Pages). 한국어는 docs/, 영어는 docs/en/.

    python3 scripts/make_docs.py
"""
from pathlib import Path

REPO = 'USTransit'
CREDIT = 'Subway data obtained from the Metropolitan Transportation Authority (MTA) and redistributed by this app. 이 앱은 MTA 의 허가를 받았거나 MTA 와 관련된 앱이 아닙니다. This app is not licensed by or affiliated with the MTA.'
KO = {'app': '미국길찾기',
 'tagline': '뉴욕 지하철, 어느 행선지를 타야 할까',
 'headline': '뉴욕 지하철, 전광판의 행선지로 알려 드려요',
 'lead': '출발역과 도착역을 고르면 타는 노선과 전광판에 뜨는 행선지를 알려 드립니다.',
 'sign_eyebrow': '1 TRAIN',
 'sign_big': 'South Ferry 행을 타세요',
 'privacy_desc': '미국길찾기는 개인정보를 모으지 않습니다.',
 'credit_title': '자료 출처',
 'features': [('전광판 그대로', '뉴욕 지하철은 같은 승강장에 여러 노선이 옵니다. 내 역에 가는 열차의 노선과 행선지를 전광판에 뜨는 영어 그대로 보여 드립니다.'),
              ('갈아타는 곳', '어느 역에서 어느 노선으로 갈아타는지 차례대로 보여 드립니다.'),
              ('노선과 지도', '노선과 역을 노선 색 그대로 목록과 지도에서 볼 수 있습니다.'),
              ('인터넷 없이', '노선 정보가 앱 안에 있어 지하에서도 길을 찾습니다.')],
 'faq': [('어느 열차를 타야 하나요?', '출발역과 도착역을 고르면 타는 노선과 전광판에 뜨는 행선지를 알려 드립니다. 뉴욕은 행선지 이름이 줄여서 뜨기도 합니다(예: World Trade Ctr).'),
         ('"이 역까지만 가는 열차도 돼요"는 무엇인가요?', '끝까지 가지 않고 중간에서 끝나는 열차도 내릴 역을 지나면 타도 됩니다. 그런 행선지를 함께 보여 드립니다.'),
         ('시간이 실제와 달라요', '걸리는 시간은 역 사이 거리로 어림한 값입니다. 실제 시간표와 운행 상황은 역의 안내를 따라 주세요.'),
         ('요금은 안 나오나요?', '아직 없습니다. 요금은 다음 업데이트에 넣을 예정입니다.'),
         ('공사나 운행 변경도 알려 주나요?', '아니요. 실시간 운행 정보는 다루지 않습니다. 주말과 밤에는 운행이 바뀔 수 있으니 역의 안내를 함께 확인해 주세요.'),
         ('인터넷이 없어도 되나요?', '네. 노선과 역 정보가 앱 안에 들어 있어 길찾기는 인터넷 없이 됩니다. 지도 탭의 배경 지도만 인터넷이 필요합니다.'),
         ('역이나 노선이 틀렸어요', '앱의 정보 탭에서 의견 보내기로 알려 주시거나 메일로 보내 주시면 다음 업데이트에 고치겠습니다.')]}
EN = {'app': 'US Transit',
 'tagline': 'NYC subway, by the destination on the sign',
 'headline': 'Know which NYC subway train is yours',
 'lead': 'Pick two stations and see the line to take and the destination shown on the platform sign.',
 'sign_eyebrow': '1 TRAIN',
 'sign_big': 'Take the South Ferry train',
 'privacy_desc': 'US Transit does not collect personal information.',
 'credit_title': 'Data sources',
 'features': [('Matches the platform sign',
               'In New York, several lines share one platform. The app shows the line and the destinations that reach your stop, worded as they appear on the '
               'sign.'),
              ('Transfers', 'See where to change and which line to change to, step by step.'),
              ('Lines and map', 'Browse lines and stations in their line colors, as a list or on a map.'),
              ('Works offline', 'Network data is stored in the app, so it works underground.')],
 'faq': [('Which train should I take?',
          'Pick where you start and where you are going. The app shows the line to take and the destination shown on the platform sign. In New York, signs '
          'often shorten names, for example World Trade Ctr.'),
         ('What does "Trains ending here work too" mean?',
          'Some trains stop short of the end of the line. If they still pass your stop, you can board them. The app lists those destinations as well.'),
         ('The times do not match reality',
          'Journey times are estimates based on the distance between stations. For real timetables and service changes, follow the notices in the station.'),
         ('Does it show fares?', 'Not yet. Fares are planned for a later update.'),
         ('Does it know about closures or service changes?',
          'No. The app has no live service information. Service can change at night and on weekends, so check station notices too.'),
         ('Does it work offline?',
          'Yes. Lines and stations are stored in the app, so route finding works without a connection. Only the background map in the Map tab needs the '
          'internet.'),
         ('A station or line is wrong', 'Send feedback from the Info tab in the app, or email us, and it will be fixed in the next update.')]}

BASE = f"https://m1zz.github.io/{REPO}/"
DOCS = Path(__file__).resolve().parent.parent / "docs"

LANGS = {
    "ko": {
        "dir": "", "name": "한국어", "app": KO["app"], "tagline": KO["tagline"],
        "icon_alt": KO["app"] + " 앱 아이콘", "nav_label": "페이지", "lang_label": "언어",
        "pages": [("index.html", "홈"), ("support.html", "지원"), ("privacy.html", "개인정보 처리방침")],
        "contact": '궁금한 점이나 틀린 역 정보는 <a href="mailto:leeo@kakao.com">leeo@kakao.com</a> 으로 보내 주세요.',
    },
    "en": {
        "dir": "en/", "name": "English", "app": EN["app"], "tagline": EN["tagline"],
        "icon_alt": EN["app"] + " app icon", "nav_label": "Pages", "lang_label": "Language",
        "pages": [("index.html", "Home"), ("support.html", "Support"), ("privacy.html", "Privacy Policy")],
        "contact": 'Questions or wrong station info? Email <a href="mailto:leeo@kakao.com">leeo@kakao.com</a>.',
    },
}


def url(lang, name):
    return BASE + LANGS[lang]["dir"] + ("" if name == "index.html" else name)


def page(lang, name, title, description, body):
    L = LANGS[lang]
    up = "../" if L["dir"] else ""
    nav = "\n".join(
        f'    <a href="{n}"' + (' aria-current="page"' if n == name else "") + f">{label}</a>"
        for n, label in L["pages"]
    )
    alternates = "\n".join(f'<link rel="alternate" hreflang="{code}" href="{url(code, name)}">' for code in LANGS)
    switch = " · ".join(
        f'<a href="{up}{LANGS[code]["dir"]}{name}" hreflang="{code}" lang="{code}"'
        + (' aria-current="page"' if code == lang else "") + f'>{LANGS[code]["name"]}</a>'
        for code in LANGS
    )
    pages = dict(L["pages"])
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
    <img src="{up}icon.png" alt="{L["icon_alt"]}">
    <div>
      <div class="title">{L["app"]}</div>
      <div class="subtitle">{L["tagline"]}</div>
    </div>
  </header>

  <nav class="pages" aria-label="{L["nav_label"]}">
{nav}
  </nav>

  <main>
{body}
    <div class="contact">
      {L["contact"]}
    </div>
  </main>

  <footer class="site">
    © 2026 Leeo · <a href="support.html">{pages["support.html"]}</a> · <a href="privacy.html">{pages["privacy.html"]}</a>
    <nav aria-label="{L["lang_label"]}">{switch}</nav>
  </footer>
</div>
</body>
</html>
"""


def card(title, *paras):
    return '    <div class="card">\n      <h3>' + title + "</h3>\n" + "".join(f"      <p>{p}</p>\n" for p in paras) + "    </div>\n"


def home(lang):
    T = KO if lang == "ko" else EN
    out = f'    <h1>{T["headline"]}</h1>\n    <p class="lead">{T["lead"]}</p>\n'
    out += f'    <div class="sign"><div class="eyebrow">{T["sign_eyebrow"]}</div><div class="big">{T["sign_big"]}</div></div>\n'
    for t, p in T["features"]:
        out += card(t, p)
    out += f'    <h2>{T["credit_title"]}</h2>\n    <div class="card"><p>{CREDIT}</p></div>\n'
    return out


def support(lang):
    T = KO if lang == "ko" else EN
    out = f'    <h1>{"지원" if lang == "ko" else "Support"}</h1>\n    <p class="lead">{"자주 묻는 질문을 먼저 확인해 보세요." if lang == "ko" else "Check the common questions first."}</p>\n'
    for t, p in T["faq"]:
        out += card(t, p)
    return out


def privacy(lang):
    kit = (Path(__file__).resolve().parent / f"privacy-kit.{lang}.html").read_text(encoding="utf-8")
    if lang == "ko":
        out = f'    <h1>개인정보 처리방침</h1>\n    <p class="lead">{KO["app"]}는 계정, 광고, 추적이 없습니다. 위치와 카메라도 쓰지 않습니다.</p>\n'
        out += f'    <div class="card">{kit}</div>\n'
        out += card("위치 · 카메라", "이 앱은 위치와 카메라를 쓰지 않습니다. 권한을 묻지 않습니다.")
        out += card("기기에 남는 것", "마지막으로 고른 출발역과 도착역, 마지막으로 본 탭이 기기 안에 남습니다. 앱을 지우면 함께 지워집니다.")
        out += card("지도", "지도 탭은 Apple 지도를 씁니다. 지도를 그리는 데 필요한 요청은 Apple 의 개인정보 처리방침을 따릅니다.")
        out += card("의견 보내기", "앱에서 의견을 보내면 그 내용을 받습니다. 답장받을 이름과 이메일은 적었을 때만 받으며, 답하는 데만 씁니다.")
        out += card("바뀔 때", "이 방침이 바뀌면 이 페이지에 먼저 알립니다.", "시행일: 2026년 12월 30일")
    else:
        out = f'    <h1>Privacy Policy</h1>\n    <p class="lead">{EN["app"]} has no accounts, no ads and no tracking. It does not use your location or camera.</p>\n'
        out += f'    <div class="card">{kit}</div>\n'
        out += card("Location and camera", "This app does not use your location or camera, and never asks for those permissions.")
        out += card("What stays on your device", "The last stations you picked and the last tab you viewed stay on your device. Deleting the app removes them.")
        out += card("Maps", "The Map tab uses Apple Maps. Requests needed to draw the map are covered by Apple's privacy policy.")
        out += card("Sending feedback", "When you send feedback from the app, we receive what you wrote. A name and email are received only if you enter them, and are used only to reply.")
        out += card("Changes", "If this policy changes, this page is updated first.", "Effective: December 30, 2026")
    return out


def main():
    for lang in LANGS:
        T = KO if lang == "ko" else EN
        d = DOCS / LANGS[lang]["dir"]
        d.mkdir(parents=True, exist_ok=True)
        sep = " · "
        (d / "index.html").write_text(page(lang, "index.html", T["app"] + sep + T["tagline"], T["lead"], home(lang)), encoding="utf-8")
        (d / "support.html").write_text(page(lang, "support.html", ("지원" if lang == "ko" else "Support") + sep + T["app"], T["lead"], support(lang)), encoding="utf-8")
        (d / "privacy.html").write_text(page(lang, "privacy.html", ("개인정보 처리방침" if lang == "ko" else "Privacy Policy") + sep + T["app"], T["privacy_desc"], privacy(lang)), encoding="utf-8")
    print("docs 를 만들었습니다:", DOCS)


if __name__ == "__main__":
    main()
