#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""spec-contract.py — 格式契约权威源消费器（render/sync/check/list）。

What: 把 spec/format-contracts.json（唯一权威源）渲染为「加载期固定格式契约」内联区块，
      sync 写入源 SKILL.md 与 lib/install-stub.sh（薄壳生成模板）两处嵌入段；check 校验
      三方一致性（JSON 自洽 / 两处嵌入段 sha 锚 / enforced_by 门锚正则在位）。
Why: 格式契约（如 S-unit 行首 | S<纯数字> |）此前只存在于门脚本正则与维护注记，模型加载
     技能时不可见，写出 SU1 等变体被门拒锁返工（task-v076 判例，用户 2026-12-05 裁决改造：
     契约 JSON 化 + 加载初期内联，非点状补丁）。
约束: stdlib-only（Python 3.8+，对齐 planctl.py 规范）；退出码 0 成功 / 2 用法错误 / 3 校验失败。
用法: python3 spec-contract.py <render|sync|check|list> [--root <skill-root>] [--tier hard|all]
"""
import argparse
import hashlib
import json
import os
import re
import sys
import tempfile  # atomic_write 的 mkstemp（修复：sync 首跑 NameError——子代理判例 2026-12-05）

BEGIN_MARK = "<!-- SPEC-INLINE:BEGIN"
END_MARK = "<!-- SPEC-INLINE:END -->"
DEFAULT_ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
# 源 SKILL.md 插入锚：P0 禁令行（区块须位于正文最前部，保证加载初期可见）
SKILL_ANCHOR = "**[P0]** 禁止跨项目污染"
# 薄壳生成器两处锚：区块变量定义插入点 / heredoc 拼装点（置于 TOP0 之前=最靠前）
STUB_DEF_ANCHOR = "# Per-tool SKILL.md frontmatter template generator"
STUB_ASSEMBLE_LINE = "${TOP0_BLOCK}"


def err(msg):
    print("[spec-contract] " + msg, file=sys.stderr)


def fail(msg):
    err(msg)
    sys.exit(3)


def load_contracts(root):
    """读 JSON 权威源并做基础自洽校验（字段齐备/tier 枚举/id 唯一）。"""
    path = os.path.join(root, "spec", "format-contracts.json")
    if not os.path.isfile(path):
        fail("权威源缺失: " + path)
    try:
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)
    except (json.JSONDecodeError, UnicodeDecodeError) as e:
        # [CR P2-3 修复 2026-12-05] JSON 损坏走 fail() 统一出口（原裸抛 traceback）
        fail("权威源 JSON 损坏: %s（%s）" % (path, e))
    seen = set()
    for c in data.get("contracts", []):
        for key in ("id", "scope", "requirement", "tier", "pattern", "good", "bad", "enforced_by", "rule_anchor"):
            if key not in c:
                fail("契约 %s 缺字段 %s" % (c.get("id", "?"), key))
        if c["tier"] not in ("hard", "advisory"):
            fail("契约 %s tier 非法: %s" % (c["id"], c["tier"]))
        if c["id"] in seen:
            fail("契约 id 重复: %s" % c["id"])
        seen.add(c["id"])
    return data


def esc(s):
    """markdown 表格单元格转义：竖线会破坏表格结构。"""
    return s.replace("|", "\\|")


# [2026-12-07 task-inject-slim-20261207 3b] 渲染分层 digest 集：加载面（SKILL.md/部署位薄壳）只嵌
# 3 条写计划最高频拒锁契约，全表（hard 全量）下沉 references/format-contracts-full.md——
# 机器门仍读权威源 JSON，不受影响；选择依据=写计划期最高频返工点（行格式/区块缺失/终验结论）。
DIGEST_IDS = ("s-unit-row", "goal-table-block-header", "verdict-outcome-line")


def render_block(data, tier="hard", digest=False):
    """从权威源渲染内联区块（含 BEGIN/END 锚行，sha 锚=区段正文 sha256 前 6 位）。

    digest=True（task-inject-slim-20261207 3b）: 只渲染 DIGEST_IDS 三条 + 全表指针，
    用于加载面瘦身（SKILL.md 10.2KB → ~4KB 目标）；digest=False 为全表（references 用）。
    """
    rows = []
    for c in data["contracts"]:
        # [CR P2-2 修复 2026-12-05] tier 精确过滤（原条件 advisory 与 all 语义相同）
        if tier != "all" and c["tier"] != tier:
            continue
        if digest and c["id"] not in DIGEST_IDS:
            continue
        bad = " ".join("`%s`" % esc(b) for b in c["bad"][:4])  # bad 同走 esc（裸 | 破坏表格列——2026-12-05 复核判例）
        rows.append("| %s | %s | `%s` | %s |" % (esc(c["scope"]), esc(c["requirement"]), esc(c["good"]), bad))
    tail = (
        "其余契约（含全部反例判例）见 `${TASK_PLANNER_ROOT}/references/format-contracts-full.md`（sync 同步生成）；"
        if digest
        else "反例即门拒锁判例（如 SU1 不被门正则识别→数据行 0→拒锁）；提示级（不阻断）契约用 "
        "`python3 scripts/spec-contract.py list` 查看。"
    )
    body = (
        "### 加载期固定格式契约（P0 — 与机器门同源；写计划前必读）\n\n"
        "| 契约 | 格式要求 | 正例 | 反例（写出即 attest 拒锁返工） |\n"
        "|---|---|---|---|\n" + "\n".join(rows) + "\n\n"
        + tail
        + "权威源 `spec/format-contracts.json`，"
        "本区块由其渲染（sync 写入），禁手工编辑本区段。\n"
    )
    sha = hashlib.sha256(body.encode("utf-8")).hexdigest()[:6]
    head = "%s v=%s sha=%s generated=spec-contract.py -->" % (BEGIN_MARK, data.get("version", 1), sha)
    return head + "\n" + body + END_MARK + "\n"


def sync(root, tier):
    """把 render 产物写入三处（SKILL.md digest / install-stub.sh digest / references 全表），幂等。"""
    data = load_contracts(root)
    # [2026-12-07 task-inject-slim-20261207 3b] 加载面写 digest 版（瘦身）；全表另落 references
    block = render_block(data, tier, digest=True)
    # 1) 源 SKILL.md：已有区段则替换，否则在 P0 禁令锚行后插入
    skill_path = os.path.join(root, "SKILL.md")
    with open(skill_path, "r", encoding="utf-8") as f:
        skill = f.read()
    if BEGIN_MARK in skill:
        # 位置切片替换（Why: re.sub 的 repl 会把 esc() 转义的 \| 当正则转义吃掉——2026-12-05 sync 损坏判例）
        m = re.search(re.escape(BEGIN_MARK) + r"[^\n]*\n.*?" + re.escape(END_MARK) + r"\n?", skill, flags=re.S)
        skill = skill[: m.start()] + block + skill[m.end():]
    else:
        idx = skill.find(SKILL_ANCHOR)
        if idx < 0:
            fail("SKILL.md 缺插入锚行: " + SKILL_ANCHOR)
        eol = skill.find("\n", idx)
        skill = skill[: eol + 1] + "\n" + block + skill[eol + 1:]
    atomic_write(skill_path, skill)
    # 2) install-stub.sh：变量定义（DEF 锚前插）+ 拼装引用（TOP0 行前插，3 处 heredoc 各一次）
    stub_path = os.path.join(root, "lib", "install-stub.sh")
    with open(stub_path, "r", encoding="utf-8") as f:
        stub = f.read()
    inner = block[:-1]  # 去尾换行；单引号壳包裹
    if "SPEC_BLOCK='" not in stub:
        header = (
            "# [2026-12-05 task-format-contract-spec-20261205] What: 四薄壳模板注入「加载期固定格式契约」段（SPEC_BLOCK）。\n"
            "# Why: 格式契约（S-unit 行首 | S<纯数字> | 等）此前只在门正则里，薄壳加载面不可见——SU1 拒锁判例（task-v076，2026-12-05 用户裁决）。\n"
            "#   契约文本=spec/format-contracts.json 渲染产物（spec-contract.py sync 写入），sha 锚防漂移；置于 TOP0 之前=加载最靠前。\n"
        )
        stub = stub.replace(
            STUB_DEF_ANCHOR, header + "SPEC_BLOCK='" + inner + "'\n\n" + STUB_DEF_ANCHOR, 1
        )
    else:
        # 同上：位置切片替换，禁 re.sub repl（转义损坏判例）
        m2 = re.search(r"SPEC_BLOCK='" + re.escape(BEGIN_MARK) + r"[^\n]*\n.*?" + re.escape(END_MARK) + r"'", stub, flags=re.S)
        stub = stub[: m2.start()] + "SPEC_BLOCK='" + inner + "'" + stub[m2.end():]
    lines = stub.split("\n")
    out = []
    for ln in lines:
        if ln == STUB_ASSEMBLE_LINE and (not out or out[-1] != "${SPEC_BLOCK}"):
            out.append("${SPEC_BLOCK}")
        out.append(ln)
    stub = "\n".join(out)
    atomic_write(stub_path, stub)
    # 3) [task-inject-slim-20261207 3b] references 全表（渲染分层另一半；sync 幂等生成）。
    #    [CR-r1 MINOR-2] 三处写入非整体事务：若中途失败可出现「加载面新/全表旧」半态，
    #    check 第 5 项会 rc=3 暴露（可检出、重跑 sync 即愈），不静默——接受此弱事务性。
    full_doc = render_full_doc(data, tier)
    full_path = os.path.join(root, "references", "format-contracts-full.md")
    os.makedirs(os.path.dirname(full_path), exist_ok=True)
    atomic_write(full_path, full_doc)
    print("[spec-contract] sync 完成: SKILL.md(digest) + lib/install-stub.sh(digest) + references/format-contracts-full.md（v=%s sha=%s）" % (data.get("version", 1), re.search(r"sha=([0-9a-f]{6})", block).group(1)))
    return 0


def render_full_doc(data, tier):
    """构造 references/format-contracts-full.md 完整文档。

    [CR-r1 MAJOR-1] sync 写入与 check 比对必须同源（原 check 侧独立构造导致漂移面分叉）；
    返回整文档（含谱系头），供精确比对——防「追加/前置伪造行」类子串判定漏检。
    """
    full_body = render_block(data, tier, digest=False)
    full_body = re.sub(re.escape(BEGIN_MARK) + r"[^\n]*\n", "", full_body)
    full_body = full_body.replace(END_MARK + "\n", "")
    return (
        "<!-- 由 scripts/spec-contract.py sync 从 spec/format-contracts.json 渲染（禁手工编辑）；\n"
        "     加载面 digest 版嵌入 SKILL.md 与 lib/install-stub.sh（渲染分层，2026-12-07 注入瘦身批次） -->\n\n"
        "# 加载期固定格式契约·全表\n\n" + full_body
    )


def atomic_write(path, text):
    """原子写（tmp + os.replace，对齐 planctl.py 范式）。

    2026-12-05 修复：mkstemp 默认 0644 会丢原执行位（install-stub.sh 755→644 判例），
    故写前取原文件 mode 并 chmod 到 tmp 再 replace（新文件保留默认 644）。
    """
    d = os.path.dirname(path)
    fd, tmp = tempfile.mkstemp(dir=d, suffix=".tmp")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)
    try:
        os.chmod(tmp, os.stat(path).st_mode & 0o777)
    except FileNotFoundError:
        pass  # 新文件：保留 mkstemp 默认权限（0600——CR INFO 修正措辞）
    os.replace(tmp, path)


def check(root, tier="hard"):
    """五项一致性校验；任一失败 exit 3。"""
    problems = []
    data = load_contracts(root)  # 第 1 项: JSON 自洽（load_contracts 内含基础校验，fail 即 exit 3）
    # [task-inject-slim-20261207 3b] 第 2/3 项比对对象改为 digest 版（加载面产物形态）
    block = render_block(data, tier, digest=True)
    expect_body = block[len(re.search(r"[^\n]*\n", block).group(0)):-len(END_MARK) - 1]
    expect_sha = hashlib.sha256(expect_body.encode("utf-8")).hexdigest()[:6]
    # 第 2 项: 源 SKILL.md 嵌入段
    with open(os.path.join(root, "SKILL.md"), "r", encoding="utf-8") as f:
        skill = f.read()
    if BEGIN_MARK not in skill:
        problems.append("SKILL.md 未嵌入格式契约区块")
    else:
        m = re.search(re.escape(BEGIN_MARK) + r" v=(\d+) sha=([0-9a-f]{6})[^\n]*\n(.*?)" + re.escape(END_MARK), skill, re.S)
        if not m:
            problems.append("SKILL.md 嵌入段锚行格式损坏")
        else:
            body = m.group(3)
            sha = hashlib.sha256(body.encode("utf-8")).hexdigest()[:6]
            if sha != m.group(2):
                problems.append("SKILL.md 嵌入段 sha 不匹配（锚=%s 实算=%s）——被手工编辑或 JSON 已更新未 sync" % (m.group(2), sha))
            if body != expect_body:
                problems.append("SKILL.md 嵌入段正文与当前 render 输出不一致")
    # 第 3 项: install-stub.sh 嵌入段 + 拼装引用
    with open(os.path.join(root, "lib", "install-stub.sh"), "r", encoding="utf-8") as f:
        stub = f.read()
    m2 = re.search(r"SPEC_BLOCK='" + re.escape(BEGIN_MARK) + r" v=(\d+) sha=([0-9a-f]{6})[^\n]*\n(.*?)" + re.escape(END_MARK) + r"'", stub, re.S)
    if not m2:
        problems.append("install-stub.sh 缺 SPEC_BLOCK 定义（薄壳生成器未携带格式契约段）")
    else:
        # [CR P1 修复 2026-12-05] 锚值与实算双向比对（对齐 SKILL.md 侧对称性——原实现只比 body 实算，
        # stub 锚行 sha 被篡改仍 4/4 通过，违反 Rule 128.3 三方 sha 锚承诺）
        body2 = m2.group(3)
        sha2 = hashlib.sha256(body2.encode("utf-8")).hexdigest()[:6]
        if sha2 != m2.group(2):
            problems.append("install-stub.sh SPEC_BLOCK 锚 sha 不匹配（锚=%s 实算=%s）——被手工编辑" % (m2.group(2), sha2))
        if sha2 != expect_sha:
            problems.append("install-stub.sh SPEC_BLOCK sha 不匹配（期望=%s 实算=%s）——JSON 已更新未 sync" % (expect_sha, sha2))
    # 拼装引用行（^${SPEC_BLOCK}$）应恰 3 处 heredoc
    refs = len(re.findall(r"^\$\{SPEC_BLOCK\}$", stub, re.M))
    if refs != 3:
        problems.append("install-stub.sh 拼装引用 ${SPEC_BLOCK} 应为 3 处 heredoc，实际 %d" % refs)
    # 第 4 项: enforced_by 门锚在位（path:line 存在 + 行内含 probe 字面量）
    # ref 形态: "path:line"（用契约级 pattern_probe）或 "path:line#probe"（条目级覆盖——
    # 各门正则方言不同: bash =~ S([0-9]+) / awk S[0-9]+ / grep -oE 'S[0-9]+'，故允许逐锚指定）
    for c in data["contracts"]:
        for ref in c["enforced_by"]:
            try:
                if "#" in ref:
                    fpath_lno, probe = ref.split("#", 1)
                else:
                    fpath_lno, probe = ref, c.get("pattern_probe", "")
                fpath, lno = fpath_lno.rsplit(":", 1)
                fp = os.path.normpath(os.path.join(root, fpath))
                with open(fp, "r", encoding="utf-8") as f:
                    lines = f.readlines()
                line = lines[int(lno) - 1]
                if probe and probe not in line:
                    problems.append("门锚漂移: %s 行内未命中 probe「%s」——门正则变更后未同步 JSON" % (fpath_lno, probe))
            except Exception as e:  # noqa: BLE001 — 统一转 FAIL 项曝光，非静默
                problems.append("门锚不可解析: %s（%s）" % (ref, e))
    # 第 5 项: [task-inject-slim-20261207 3b] references 全表与 render 一致（防全表漂移）。
    # [CR-r1 MAJOR-1] 精确整文档比对（原子串判定对「追加伪造行/前置段落」漏检，CR 实测复现）
    full_path = os.path.join(root, "references", "format-contracts-full.md")
    if not os.path.isfile(full_path):
        problems.append("references/format-contracts-full.md 缺失——请跑 spec-contract.py sync（渲染分层产物）")
    else:
        with open(full_path, "r", encoding="utf-8") as f:
            full_txt = f.read()
        if full_txt != render_full_doc(data, tier):
            problems.append("references/format-contracts-full.md 与 render 全表不一致——JSON 已更新未 sync 或文件被改")
    if problems:
        for p in problems:
            err("FAIL " + p)
        err("check: %d 项不一致" % len(problems))
        return 3
    print("[spec-contract] check: 5/5 一致（JSON 自洽 / SKILL.md digest 嵌入段 / install-stub.sh digest+3 拼装 / enforced_by 门锚在位 / references 全表一致）")
    return 0


def list_contracts(root):
    """全量契约清单（含 advisory 提示级）。"""
    data = load_contracts(root)
    for c in data["contracts"]:
        print("%-22s [%s] %s" % (c["id"], c["tier"], c["requirement"]))
        print("%-22s      门锚: %s | 条款: %s" % ("", ", ".join(c["enforced_by"]), c["rule_anchor"]))
    return 0


def main():
    ap = argparse.ArgumentParser(description="格式契约权威源消费器（render/sync/check/list）")
    ap.add_argument("cmd", choices=["render", "sync", "check", "list"])
    ap.add_argument("--root", default=DEFAULT_ROOT, help="task-planner skill 根目录（默认脚本上级目录）")
    ap.add_argument("--tier", default="hard", choices=["hard", "advisory", "all"], help="render/sync/check 渲染层（默认 hard=拒锁级）")
    ap.add_argument("--full", action="store_true", help="render 输出全表（默认 digest=与加载面嵌入一致）")
    args = ap.parse_args()
    if args.cmd == "render":
        # [CR-r1 MINOR-1] render=预览「将被嵌入的内容」，默认与加载面一致（digest）；--full 预览全表
        sys.stdout.write(render_block(load_contracts(args.root), args.tier, digest=not args.full))
        return 0
    if args.cmd == "sync":
        return sync(args.root, args.tier)
    if args.cmd == "check":
        return check(args.root, args.tier)
    return list_contracts(args.root)


if __name__ == "__main__":
    sys.exit(main())
