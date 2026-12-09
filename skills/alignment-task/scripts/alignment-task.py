#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""变更集驱动的对齐核查（机械面）。

从本次改动推导四族关联面（字面 / 引用 / 部署镜像 / 断言），产出结构化报告：
  <output>.json  机器判据面（open_count / issues[]，供 --check 与 VC 断言）
  <output>.md    人读面（逐文件 × 四族核对表 + 缺项清单）

职责边界：本脚本不调用任何审查技能，只做发现与报告；编排与缺项处置由 SKILL.md 承担。
通用性：四族靠通用路径模式与 token 模式推导，不绑定任何内容类型；部署位可由
--deploy-slots 显式覆盖；不设默认宿主路径，缺失报错。
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

# 宿主部署位不设默认常量：由 --deploy-slots 或 ALIGNMENT_DEPLOY_SLOTS 显式注入，
# 缺失即报错（禁把某台机器的宿主目录写进可迁移 skill）。
DEFAULT_SLOTS = ()

TOKEN_RES = (
    re.compile(r"\b[A-Z]\d+\b(?!-\d)"),        # G1 / VC2 / S3；排除 P2-2 这类子编号
    re.compile(r"\b[A-Z][A-Z0-9_]{2,}\b"),    # 大写锚名
    re.compile(r"\bv\d+(?:\.\d+)*\b"),        # 版本字面
    re.compile(r"\bRule\s+\d+\b"),            # 规则号
)
SKIP_TOKENS = frozenset({"HEAD", "GATE", "PASS", "FAIL", "NONE", "TRUE", "FALSE", "TODO", "JSON", "MD"})


def git(root: Path, *args: str) -> str:
    r = subprocess.run(["git", *args], cwd=str(root), text=True, capture_output=True)
    if r.returncode:
        raise RuntimeError("git %s failed: %s" % (" ".join(args), r.stderr.strip()))
    return r.stdout


def find_root(plan_dir: Path) -> Path:
    for cand in (plan_dir,) + tuple(plan_dir.parents):
        if (cand / ".git").exists():
            return cand
    raise SystemExit("ROOT_NOT_FOUND: 未找到 git 仓库根，显式报错不静默降级")


def resolve_base(root: Path, plan_dir: Path, base: str) -> str:
    """基线解析优先级：显式参数 > 计划 B9 快照 > 报错。禁猜测、禁全量 diff 冒充。"""
    ref = base
    if not ref:
        state = plan_dir / "plan-state.json"
        if not state.exists():
            raise SystemExit("BASE_REQUIRED: 未提供 --base 且计划无 plan-state.json")
        d = json.loads(state.read_text(encoding="utf-8"))
        iso = d.get("isolation") or {}
        gb = iso.get("git_baseline") if isinstance(iso, dict) else None
        ref = gb.get("base_commit") if isinstance(gb, dict) else (gb if isinstance(gb, str) else "")
        if not ref:
            sidecar = plan_dir / ".git-baseline.json"
            if sidecar.exists():
                sd = json.loads(sidecar.read_text(encoding="utf-8"))
                # git-baseline.sh 实际写的是 baseline_sha；兼容三种键名，禁因此静默降级。
                ref = str(sd.get("baseline_sha") or sd.get("base_commit") or sd.get("base") or "")
        if not ref:
            raise SystemExit("BASE_REQUIRED: 未提供 --base 且计划无基线提交；禁止猜测")
    r = subprocess.run(["git", "rev-parse", "--verify", ref + "^{commit}"],
                       cwd=str(root), text=True, capture_output=True)
    if r.returncode:
        raise SystemExit("BASE_INVALID: %s" % ref)
    return r.stdout.strip()[:12]


def changed_files(root: Path, base: str) -> list:
    """变更集 = base..工作树（含未提交） + 未跟踪文件。

    终裁 B1：只取 base..HEAD 会在提交前得到空集（假绿）、提交后得到另一集合（假红）。
    统一为工作树口径，提交前后一致。
    """
    tracked = git(root, "diff", "--name-only", base)
    untracked = git(root, "ls-files", "--others", "--exclude-standard")
    seen, result = set(), []
    for line in (tracked + "\n" + untracked).splitlines():
        x = line.strip()
        if x and x not in seen:
            seen.add(x)
            result.append(x)
    return result


def is_compact_source(path: Path) -> bool:
    """单行压缩 JSON 整行改写成删加行，逐 token 比对无语义，字面/引用族跳过。"""
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
        return len(lines) <= 2 and len(lines[0]) > 2000
    except OSError:
        return False


def diff_text(root: Path, base: str, rel: str) -> str:
    return git(root, "diff", base + "..HEAD", "--", rel)


def tokens(lines: str, added: bool) -> list:
    found = set()
    for line in lines.splitlines():
        want = "+" if added else "-"
        if not line.startswith(want) or line.startswith(want * 3):
            continue
        for rgx in TOKEN_RES:
            for m in rgx.finditer(line[1:]):
                tok = m.group(0).strip()
                if tok not in SKIP_TOKENS and len(tok) >= 2:
                    found.add(tok)
    return sorted(found)


def json_types(root: Path) -> dict:
    """通用权威源索引：JSON 模板的 meta.template_type -> 相对路径。"""
    found = {}
    for p in (root / "templates" / "json").glob("*.template.json"):
        try:
            d = json.loads(p.read_text(encoding="utf-8"))
            typ = (d.get("meta") or {}).get("template_type") or ""
            if typ:
                found[typ] = str(p.relative_to(root))
        except (OSError, ValueError):
            continue
    return found


def paired(root: Path, rel: str) -> str:
    """通用路径对推导：variant <-> JSON 权威源（按 template_type，不猜文件名）。"""
    m = re.match(r"^(.*/)?templates/variant/(.+)-type\.md$", rel)
    if m:
        typ = m.group(2)
        return json_types(root).get(typ, (m.group(1) or "") + "templates/json/" + typ + ".template.json")
    m = re.match(r"^(.*/)?templates/json/([^/]+)\.template\.json$", rel)
    if m:
        return (m.group(1) or "") + "templates/variant/" + m.group(2) + "-type.md"
    return ""


def md5(path: Path) -> str:
    try:
        return hashlib.md5(path.read_bytes()).hexdigest()
    except OSError:
        return ""


def issue(issues: list, rel: str, family: str, evidence: str, status: str = "open") -> None:
    """status=pending 用于部署前尚未部署的项：可见但不计 open（终裁 B2 镜像族）。"""
    issues.append({"id": "O%d" % (len(issues) + 1), "file": rel,
                   "family": family, "evidence": evidence, "status": status})


def net_tokens(diff: str, added: bool) -> list:
    """只取净增减 token：整行改写导致 add/rem 同集合时净增减为空（终裁 B2）。"""
    add, rem = set(tokens(diff, True)), set(tokens(diff, False))
    return sorted(add - rem if added else rem - add)


def check_literal(root: Path, base: str, rel: str, issues: list) -> list:
    """旧值残留：只看净减少的版本/规则字面（整行改写不产生假残留）。"""
    if is_compact_source(root / rel):
        return []
    old = [t for t in net_tokens(diff_text(root, base, rel), added=False)
           if re.match(r"^(v\d+(?:\.\d+)*|Rule\s+\d+)$", t)]
    stale = []
    body = ""
    try:
        body = (root / rel).read_text(encoding="utf-8")
    except OSError:
        pass
    for tok in old:
        if tok in body:
            stale.append(tok)
            issue(issues, rel, "literal", "旧值 %s 仍在本文件" % tok)
    return stale


def check_reference(root: Path, base: str, rel: str, issues: list) -> list:
    """引用面：改动净增的锚字面须在配对权威源中出现，否则即“改一半”。"""
    if is_compact_source(root / rel):
        return []
    missing = []
    peer = paired(root, rel)
    if not peer:
        return missing
    peer_path = root / peer
    if not peer_path.exists():
        issue(issues, rel, "reference", "配对权威源不存在: %s" % peer)
        return [peer]
    try:
        peer_body = peer_path.read_text(encoding="utf-8")
    except OSError:
        return missing
    for tok in net_tokens(diff_text(root, base, rel), added=True):
        if tok not in peer_body:
            missing.append(tok)
            # 终裁 M1：缺项同时回标源文件与配对文件，报告表格两行都可见。
            issue(issues, rel, "reference", "净增锚 %s 未同步至 %s" % (tok, peer))
            issue(issues, peer, "reference", "配对权威源缺锚 %s（源=%s）" % (tok, rel))
    return missing


def check_mirror(root: Path, rel: str, slots: list, issues: list) -> list:
    """部署镜像面：受管文件在已注册位存在时须与 canonical 同内容。"""
    if not rel.startswith("skills/"):
        return []
    sub = rel[len("skills/"):]
    src = root / rel
    src_md5 = md5(src)
    if not src_md5:
        return []
    drifted = []
    for slot in slots:
        target = Path(slot) / sub
        if not target.exists():
            # 终裁 B2：未部署项在终验前必然存在，标 pending 可见但不计 open。
            issue(issues, rel, "mirror", "部署位尚无此文件（待部署）: %s" % target,
                  status="pending")
            continue
        # 与 verify.sh:101-104 同口径：薄壳位 SKILL.md 不比 md5（正文被裁掉）。
        if target.name == "SKILL.md":
            try:
                if target.stat().st_size < src.stat().st_size * 0.7:
                    continue
            except OSError:
                continue
        if md5(target) != src_md5:
            drifted.append(str(target))
            issue(issues, rel, "mirror", "部署位内容漂移: %s" % target)
    return drifted


def check_assertion(root: Path, base: str, rel: str, issues: list) -> list:
    """断言面：被改动的规则号须在 selftest 中被点名，防“改了规则断言没跟上”。"""
    rules = [t for t in net_tokens(diff_text(root, base, rel), added=True)
             if re.match(r"^Rule\s+\d+$", t)]
    if not rules:
        return []
    # 终裁 B2/C4：只看 canonical skills/ 下的真实守卫；排除 tmp 与 plans/archive 副本。
    guards = [p for p in (root / "skills").rglob("selftest-*.sh")
              if "tmp" not in p.relative_to(root).parts]
    missing = []
    for rule in rules:
        num = rule.split()[-1]
        needle = re.compile(r"Rule\s*" + re.escape(num))
        hit = False
        for g in guards:
            try:
                if needle.search(g.read_text(encoding="utf-8", errors="ignore")):
                    hit = True
                    break
            except OSError:
                continue
        if not hit:
            missing.append(rule)
            issue(issues, rel, "assertion", "规则号 %s 无 selftest 守卫" % rule)
    return missing


def render_md(data: dict) -> str:
    lines = [
        "# 对齐任务报告 · %s" % data["task_id"],
        "",
        "- 基线: `%s`" % data["base"],
        "- 变更集: %d 文件" % data["changed_count"],
        "- open_count: **%d**" % data["open_count"],
        "",
        "## 逐文件 × 四族核对",
        "",
        "| 文件 | 字面面 | 引用面 | 部署镜像面 | 断言面 | 状态 |",
        "|---|---|---|---|---|---|",
    ]
    per = {}
    for it in data["issues"]:
        per.setdefault(it["file"], {}).setdefault(it["family"], []).append(it["evidence"])
    # 终裁 M1：配对文件没有变更行也要出现在表里，缺项才能回标到权威源。
    shown = list(data["changed_files"])
    for it in data["issues"]:
        if it["file"] not in shown:
            shown.append(it["file"])
    states = {}
    for it in data["issues"]:
        states.setdefault(it["file"], set()).add(it["status"])
    for rel in shown:
        f = per.get(rel, {})
        cells = ["✓" if not f.get(k) else "✗ " + f[k][0][:40]
                 for k in ("literal", "reference", "mirror", "assertion")]
        st = states.get(rel, set())
        state = "open" if "open" in st else ("pending" if st else "closed")
        lines.append("| %s | %s | %s | %s | %s | %s |" % (rel, *cells, state))
    lines += ["", "## 缺项清单", ""]
    if data["issues"]:
        for it in data["issues"]:
            lines.append("- [%s] %s / %s — %s → %s" %
                         (it["id"], it["file"], it["family"], it["evidence"], it["status"]))
    else:
        lines.append("无缺项（open_count=0）")
    return "\n".join(lines) + "\n"


def main() -> None:
    ap = argparse.ArgumentParser(description="变更集驱动的对齐核查机械面")
    ap.add_argument("--plan-dir", required=True, help="被对齐任务的计划目录")
    ap.add_argument("--base", default="", help="变更基线提交；缺省从计划基线快照解析")
    ap.add_argument("--output", required=True, help="结构化 JSON 输出路径（MD 同前缀 .md）")
    ap.add_argument("--deploy-slots", default="", help="逗号分隔部署位根目录；覆盖默认实例")
    ap.add_argument("--check-open", default="", help="给定时：open_count 不等于该值则 exit 1")
    a = ap.parse_args()

    plan_dir = Path(a.plan_dir).resolve()
    if not plan_dir.is_dir():
        raise SystemExit("PLAN_DIR_NOT_FOUND: %s" % plan_dir)
    root = find_root(plan_dir)
    base = resolve_base(root, plan_dir, a.base)
    # 只排除过程/临时面；受管源码与设计文档都算对齐对象（终裁 C1）。
    process_prefixes = ("plans/", "tmp/", ".zcode/", "tmp-")
    changed = [x for x in changed_files(root, base)
               if not x.startswith(process_prefixes)]
    if not changed:
        raise SystemExit("EMPTY_CHANGESET: 含未提交/未跟踪后变更集仍为空；禁止空报告冒充通过")
    raw_slots = a.deploy_slots or os.environ.get("ALIGNMENT_DEPLOY_SLOTS", "")
    slots = [x.strip() for x in raw_slots.split(",") if x.strip()]
    if not slots:
        # 未显式提供部署位 → 跳过镜像面并显式告知（非静默）；其余三面照常执行。
        print("[alignment-task] SKIP 部署镜像面：未传 --deploy-slots / ALIGNMENT_DEPLOY_SLOTS",
              file=sys.stderr)

    issues = []
    for rel in changed:
        check_literal(root, base, rel, issues)
        check_reference(root, base, rel, issues)
        check_mirror(root, rel, slots, issues)
        check_assertion(root, base, rel, issues)

    open_issues = [i for i in issues if i.get("status") == "open"]
    pending_issues = [i for i in issues if i.get("status") == "pending"]
    data = {"task_id": plan_dir.name, "base": base, "changed_files": changed,
            "changed_count": len(changed), "open_count": len(open_issues),
            "pending_count": len(pending_issues), "issues": issues}
    out = Path(a.output).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    md = out.with_suffix(".md")
    md.write_text(render_md(data), encoding="utf-8")
    print("[alignment-task] base=%s files=%d open_count=%d pending=%d json=%s md=%s" %
          (base, len(changed), len(open_issues), len(pending_issues), out, md))
    if a.check_open and str(len(open_issues)) != str(a.check_open):
        raise SystemExit("OPEN_COUNT_MISMATCH: got %d expected %s" %
                         (len(open_issues), a.check_open))


if __name__ == "__main__":
    try:
        main()
    except RuntimeError as exc:
        print("[alignment-task] ERROR: %s" % exc, file=sys.stderr)
        sys.exit(2)
