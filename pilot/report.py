"""Local pilot report. Usage: python pilot/report.py trials.csv [ratings.csv]"""
import csv
from pathlib import Path
from statistics import mean, median
import sys


def read(path):
    with Path(path).open(encoding="utf-8-sig", newline="") as stream:
        yield from csv.DictReader(stream)


def percent(n, d):
    return f"{100*n/d:.1f}%" if d else "—"


def differences(values, name):
    pairs = [values[p, "B"] - values[p, "A"] for p in range(1, 9)
             if (p, "A") in values and (p, "B") in values]
    diff = f"{median(pairs):+.2f}" if pairs else "—"
    return f"{name} | B − A medyanı {diff} | n={len(pairs)}"


def code(row):
    pid = row["participant"]
    if pid not in {f"P{i}" for i in range(1, 9)} or row["design"] not in ("A", "B"):
        raise ValueError("Katılımcı P1–P8, tasarım A veya B olmalı.")
    return int(pid[1:]), row["design"]


def report(trials, ratings=()):
    times, counts, seen, lines = {}, {}, set(), []
    for r in trials:
        if r["result"] == "cancelled":
            continue
        p, d = code(r)
        task = r["task"]
        if task not in ("access", "approach", "walk-by") or (task != "access" and d != "B"):
            raise ValueError("Geçersiz görev veya tasarım")
        key = p, d, task
        if key in seen:
            lines.append(f"P{p} {d} {task} tekrarı dışlandı.")
            continue
        seen.add(key)
        if task == "access":
            ok = r["result"] == "success"
            if ok:
                times[p, d] = int(r["elapsed_ms"]) / 1000
            counts[d] = counts.get(d, 0) + int(ok)
            counts[d+"n"] = counts.get(d+"n", 0) + 1
        else:
            result = r["result"]
            if result not in (("TP", "FN") if task == "approach" else ("FP", "TN")):
                raise ValueError("Algılama etiketi görevle uyumsuz")
            counts[result] = counts.get(result, 0) + 1
            if result == "TP":
                kind = ("liste" if "|" in r["candidates"] else "tek")
                kind += " doğru" if r["target_present"] == "true" else " yanlış"
                counts[kind] = counts.get(kind, 0) + 1
    for d in "AB":
        lines.append(f"{d} yardımsız başarı {percent(counts.get(d,0), counts.get(d+'n',0))} (n={counts.get(d+'n',0)})")
    lines.append(differences(times, "Süre (sn)"))
    tp, fp, fn, tn = [counts.get(k, 0) for k in ["TP", "FP", "FN", "TN"]]
    lines.extend([f"TP={tp} FP={fp} FN={fn} TN={tn}",
                  f"Precision {percent(tp,tp+fp)} | Recall {percent(tp,tp+fn)} | Yanlış alarm {percent(fp,fp+tn)}",
                  "Yaklaşma önerileri | " + " | ".join(f"{k} {counts.get(k,0)}" for k in
                  ["tek doğru","tek yanlış","liste doğru","liste yanlış"])])
    effort, control, reward = {}, {}, {}
    for row in ratings:
        if not any(row.get(k) for k in ("mental","c1","c2","c3","c4","r1","r2","r3")):
            continue
        key = code(row)
        if key in effort or (*key,"access") not in seen:
            raise ValueError(f"Eşleşmeyen veya tekrar eden anket {key}")
        m = int(row["mental"])
        c = [int(row[f"c{i}"]) for i in range(1,5)]
        r = [int(row[f"r{i}"]) for i in range(1,4)]
        if not (0 <= m <= 100 and all(1 <= v <= 7 for v in c) and all(1 <= v <= 5 for v in r)):
            raise ValueError(f"Ölçek dışı yanıt {key}")
        effort[key], control[key], reward[key] = m, mean(c[:3]+[8-c[3]]), mean(r)
    if effort:
        lines += [differences(effort,"Zihinsel talep"), differences(control,"Kontrol"), differences(reward,"Ödüllendiricilik")]
    return "\n".join(lines)


if __name__ == "__main__":
    print(report(read(sys.argv[1]), read(sys.argv[2]) if len(sys.argv)>2 else ()))
