#!/usr/bin/env python3
"""뉴욕 지하철 노선과 역 자료를 만든다: USTransit/Resources/network.json

  python3 scripts/make_network.py <GTFS 를 푼 폴더>

출처: MTA New York City Transit 의 지하철 GTFS (gtfs_subway.zip, mta.info/developers).
평일 시간표에서 노선마다 자주 다니는 정차 순서를 고른다. 드물게 다니는 갈래
(출퇴근 시간에만 가는 행선지 등)는 빠진다: 전체 열차의 15% 에 못 미치는 것.
"""
import collections, csv, json, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
SHARE = 0.15


def rows(path):
    with open(path, encoding="utf-8-sig", newline="") as f:
        yield from csv.DictReader(f)


def contains(long, short):
    """short 가 long 안에 이어진 그대로 들어 있나 (중간에서 끊는 열차)."""
    n = len(short)
    return any(long[i:i + n] == short for i in range(len(long) - n + 1))


def main(gtfs):
    parent, stations = {}, {}
    for s in rows(gtfs / "stops.txt"):
        parent[s["stop_id"]] = s["parent_station"] or s["stop_id"]
        if not s["parent_station"]:
            stations[s["stop_id"]] = {"id": s["stop_id"], "name": s["stop_name"],
                                      "lat": round(float(s["stop_lat"]), 5), "lng": round(float(s["stop_lon"]), 5)}
    # 갈아타는 통로로 이어진 역은 한 묶음 (Times Sq-42 St 와 42 St-Port Authority)
    group = {s: s for s in stations}

    def find(s):
        while group[s] != s:
            group[s] = group[group[s]]
            s = group[s]
        return s
    for t in rows(gtfs / "transfers.txt"):
        a, b = find(parent[t["from_stop_id"]]), find(parent[t["to_stop_id"]])
        if a != b:
            group[max(a, b)] = min(a, b)

    # 한 묶음 안에서 이름이 같으면 한 역이다 (Times Sq-42 St 는 노선마다 따로 적혀 있다)
    same = {}
    for sid in sorted(stations):
        same[sid] = same.setdefault((find(sid), stations[sid]["name"]), sid)
    parent = {k: same[v] for k, v in parent.items() if v in same}

    trips = {t["trip_id"]: t["route_id"] for t in rows(gtfs / "trips.txt")
             if t["service_id"] == "Weekday" and t["direction_id"] == "1"}
    seqs = collections.defaultdict(list)
    for st in rows(gtfs / "stop_times.txt"):
        if st["trip_id"] in trips:
            seqs[st["trip_id"]].append((int(st["stop_sequence"]), parent[st["stop_id"]]))
    count = collections.defaultdict(collections.Counter)
    for trip, seq in seqs.items():
        count[trips[trip]][tuple(s for _, s in sorted(seq))] += 1

    lines = []
    for r in sorted(rows(gtfs / "routes.txt"), key=lambda r: int(r["route_sort_order"] or 0)):
        seen = count.get(r["route_id"])
        if not seen:
            continue
        total, kept = sum(seen.values()), []
        for stops, n in sorted(seen.items(), key=lambda kv: (-len(kv[0]), -kv[1])):
            if n >= total * SHARE and not any(contains(k, list(stops)) for k in kept):
                kept.append(list(stops))
        lines.append({"id": r["route_id"], "name": r["route_short_name"] or r["route_id"], "detail": r["route_long_name"],
                      "mode": "subway", "color": r["route_color"] or "808183", "express": r["route_id"].endswith("X"),
                      "patterns": [{"from": stations[k[0]]["name"], "to": stations[k[-1]]["name"], "via": None, "stops": k}
                                   for k in kept]})
    used = {s for l in lines for p in l["patterns"] for s in p["stops"]}
    out = {"source": "MTA New York City Transit GTFS", "lines": lines,
           "stations": sorted(({**s, "group": find(s["id"]), "zone": None} for s in stations.values() if s["id"] in used),
                              key=lambda s: s["name"])}
    path = ROOT / "USTransit/Resources/network.json"
    path.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf8")
    print(path, "노선", len(lines), "역", len(out["stations"]), "행선지 갈래", sum(len(l["patterns"]) for l in lines))


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]))
