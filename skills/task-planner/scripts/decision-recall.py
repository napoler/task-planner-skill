#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""decision-recall.py — 历史裁决确定性召回助手（Rule 32.2 / 80.8 / 122.1 消费面）

What: 扫描当前计划 user-session-log.md、同项目 plans/*/user-session-log.md 与
      authority/auth-*.jsonl，把用户一手裁决按「肯定锚 POSITIVE / 否定锚 NEGATIVE」
      二分输出为 JSON，供方案呈报前生成 [decision-recall:<id>] 召回卡。
Why:  事故形态=肯定面（12-05 指定格式）被召回、否定面（另一计划 uslog 里「毫无意义的
      机械标记=恶意引导」）没被召回，已否方案被当作正确候选呈给用户。人工 grep 不可靠，
      故把召回范围与极 classifications 固定为确定性脚本输出（判例只作验证载体，机制零写死）。
Usage: python3 decision-recall.py --plan-dir <dir> [--project-root <dir>] [--topic <词>] [--format json|md]
Exit:  0=成功 / 2=输入或环境错误（fail-loud）
"""
import argparse
import json
import re
import sys
from pathlib import Path

# 否定判定只收「对方案的否决/禁令」强信号；泛词「错误/不能」会误伤
# 「确保后期不会出现错误」这类肯定诉求，故不入表。
NEG_PATTERNS = (
    "不要", "不许", "禁止", "不允许", "别再", "完全错误", "严重错误",
    "这是错误", "毫无意义", "恶意", "投毒", "否决", "撤回", "作废",
    "取消", "改成", "换掉", "惰性", "推倒", "去掉", "删掉", "反对",
    "不采用", "不要用", "恶意引导", "不合理", "非常差", "不符合",
    "重大缺陷", "乱七八糟", "都是错", "严重的错误",
)
POS_PATTERNS = (
    "必须", "需要", "应该", "指定", "固定", "确保", "一定要", "定下来", "要求",
)
ENTRY_RE = re.compile(r"^## #(\d+)\s*\|")
CUT_RE = re.compile(r"[，,。；;！!？?：:]")


def classify(text):
    """返回 (polarity, subject)；否定优先于肯定（否定裁决不被字面肯定掩盖）。"""
    if any(p in text for p in NEG_PATTERNS):
        polarity = "NEGATIVE"
    elif any(p in text for p in POS_PATTERNS):
        polarity = "POSITIVE"
    else:
        return None, ""
    clause = CUT_RE.split(text, maxsplit=1)[0].strip()
    if not clause:
        clause = text.strip()
    return polarity, clause[:40]


def parse_uslog(path, anchors, topic):
    """逐条解析 uslog 的 `## #N` 引用块；quote 保持逐字（仅归一换行与行首 >）。"""
    try:
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
    except OSError as exc:
        print("[decision-recall] WARN: 无法读取 %s: %s" % (path, exc), file=sys.stderr)
        return
    num, buf = None, []
    for line in lines + ["## EOF"]:
        m = ENTRY_RE.match(line)
        if m:
            if num is not None and buf:
                quote = " ".join(x.strip() for x in buf if x.strip())
                add_anchor(anchors, "uslog", "%s#%s" % (path, num), quote, topic)
            num, buf = m.group(1), []
            continue
        # 理解镜像是模型转译面（非用户一手），禁作为裁决锚：遇到 ### 镜像标题即停收
        if num is not None and line.startswith("### "):
            if buf:
                quote = " ".join(x.strip() for x in buf if x.strip())
                add_anchor(anchors, "uslog", "%s#%s" % (path, num), quote, topic)
            num, buf = None, []
            continue
        if num is not None and line.startswith(">"):
            buf.append(line.lstrip(">").strip())
    # 末条无 `###` 镜像时显式 flush（最新纠正最易在此被静默丢弃）
    if num is not None and buf:
        quote = " ".join(x.strip() for x in buf if x.strip())
        add_anchor(anchors, "uslog", "%s#%s" % (path, num), quote, topic)
    return


def add_anchor(anchors, kind, source, quote, topic):
    if not quote or len(quote) < 4:
        return
    if topic and not any(t in quote for t in topic):
        return
    polarity, subject = classify(quote)
    if polarity is None:
        return
    idx = sum(1 for a in anchors if a["polarity"] == polarity) + 1
    # 否定锚附 terms（逐字出自 quote），供门做候选↔否锚独立命中比对；自报 LEGAL 不能绕过
    terms = ""
    if polarity == "NEGATIVE":
        hits = [p for p in NEG_PATTERNS if p in quote][:3]
        terms = ",".join(hits) if hits else quote[:8]
    anchors.append({
        "id": "%s-%d" % ("POS" if polarity == "POSITIVE" else "NEG", idx),
        "polarity": polarity,
        "source": source,
        "kind": kind,
        "quote": quote,
        "subject": subject,
        "terms": terms,
    })


def parse_authority(root, anchors, topic):
    auth_dir = root / "authority"
    files = sorted(auth_dir.glob("auth-*.jsonl")) if auth_dir.is_dir() else []
    for path in files:
        try:
            for lineno, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
                if not line.strip():
                    continue
                try:
                    obj = json.loads(line)
                except ValueError:
                    continue
                if str(obj.get("status", "active")) != "active":
                    continue  # revoked/superseded 不再是当前裁决，不进锚（Rule 80.13）
                quote = str(obj.get("quote", ""))
                _id = str(obj.get("id", "line%d" % lineno))
                add_anchor(anchors, "authority", "%s:%d#%s" % (path, lineno, _id), quote, topic)
        except OSError as exc:
            print("[decision-recall] WARN: 无法读取 %s: %s" % (path, exc), file=sys.stderr)
    return files


def main():
    ap = argparse.ArgumentParser(description="历史裁决确定性召回（肯定/否定二分）")
    ap.add_argument("--plan-dir", required=True)
    ap.add_argument("--project-root", default=None)
    ap.add_argument("--topic", default="", help="逗号分隔的主题词；缺省=全量")
    ap.add_argument("--format", choices=("json", "md"), default="json")
    ap.add_argument("--max-anchors", type=int, default=200)
    args = ap.parse_args()

    plan_dir = Path(args.plan_dir).resolve()
    if not plan_dir.is_dir():
        print("[decision-recall] ERROR: plan-dir 不存在: %s" % plan_dir, file=sys.stderr)
        return 2
    if args.project_root:
        root = Path(args.project_root).resolve()
    elif plan_dir.parent.name == "plans":
        root = plan_dir.parent.parent
    else:
        root = plan_dir.parent
    if not root.is_dir():
        print("[decision-recall] ERROR: project-root 不存在: %s" % root, file=sys.stderr)
        return 2

    topic = [t.strip() for t in args.topic.split(",") if t.strip()]
    uslogs = []
    current = plan_dir / "user-session-log.md"
    if current.is_file():
        uslogs.append(current)
    for p in sorted((root / "plans").glob("*/user-session-log.md")):
        rp = p.resolve()
        if rp not in uslogs:
            uslogs.append(rp)
    if not uslogs:
        print("[decision-recall] ERROR: 未找到任何 user-session-log.md（fail-loud）: %s" % plan_dir, file=sys.stderr)
        return 2

    anchors = []
    for p in uslogs:
        parse_uslog(p, anchors, topic)
    auth_files = parse_authority(root, anchors, topic)
    truncated = len(anchors) > args.max_anchors
    anchors = anchors[:args.max_anchors]

    result = {
        "topic": topic,
        "scan_manifest": {
            "project_root": str(root),
            "current_uslog": str(current) if current.is_file() else None,
            "uslog_files": [str(p) for p in uslogs],
            "uslogs_scanned": len(uslogs),
            "authority_files": [str(p) for p in auth_files],
            "authority_scanned": len(auth_files),
        },
        "counts": {
            "positive": sum(1 for a in anchors if a["polarity"] == "POSITIVE"),
            "negative": sum(1 for a in anchors if a["polarity"] == "NEGATIVE"),
        },
        "truncated": truncated,
        "anchors": anchors,
    }
    if args.format == "json":
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        print("# 历史裁决召回（%s）" % (", ".join(topic) or "全量"))
        print("- 扫描 uslog=%d authority=%d" % (len(uslogs), len(auth_files)))
        for a in anchors:
            extra = " | terms=%s" % a["terms"] if a["polarity"] == "NEGATIVE" and a["terms"] else ""
            print("- anchor@%s | source=%s | quote=%s%s" % (a["polarity"], a["source"], a["quote"], extra))
    return 0


if __name__ == "__main__":
    sys.exit(main())
