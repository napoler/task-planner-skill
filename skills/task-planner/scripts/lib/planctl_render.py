# -*- coding: utf-8 -*-
"""planctl_render.py — planctl MD 派生视图渲染层（机械拆分 2/3）。

What: 从 planctl.py 迁出的 4 视图渲染函数、模板块渲染、cmd_render 与 render-self 子进程辅助。
Why: 2026-12-03 task-gate-fix-20261203-e 条15（按功能拆文件，命令行用法不变，以全量自测为准）。
     渲染层只负责“从 plan-state.json 派生 MD 视图”；状态流转/校验/门控留在主文件与 gates。

约束：
- 函数体逐字节保留；仅做 import 接线与模块边界必要改动。
- 禁止循环 import：本模块不在顶层 import planctl.py；对 main 侧符号用懒绑定。
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

from planctl_common import (
    SCRIPT_DIR,
    PlanctlError,
    _arr,
    _cell,
    _obj,
    atomic_write,
    check_plan_dir,
    read_state,
)

# ── main 侧懒绑定（避免 planctl_render -> planctl 循环 import） ─────────────
# What: cmd_render 需要 derive_next_step/commit_state/read_tag_index/emit，它们定义在主文件。
# Why: 主文件从本模块 import 渲染函数（单向）；反向依赖用 sys.modules 懒取，兼容 subprocess
#      以 `python planctl.py ...` 运行（__main__）与模块导入两种形态。
# 注意：模块内全局名查找不触发 __getattr__，故用显式薄包装，保持 cmd_render 函数体逐字节不变。


def _main_mod():
    for name in ("planctl", "__main__"):
        m = sys.modules.get(name)
        if m is not None and hasattr(m, "derive_next_step"):
            return m
    import importlib
    return importlib.import_module("planctl")


def derive_next_step(*args, **kwargs):
    return _main_mod().derive_next_step(*args, **kwargs)


def commit_state(*args, **kwargs):
    return _main_mod().commit_state(*args, **kwargs)


def read_tag_index(*args, **kwargs):
    return _main_mod().read_tag_index(*args, **kwargs)


def emit(*args, **kwargs):
    return _main_mod().emit(*args, **kwargs)



# [2026-12-03 S42] 常量归属：以下常量仅 render 层使用，随迁至本模块（主文件不再定义同名常量，
# 通过 from planctl_render import ... 复用；见回报常量归属清单）。
# [2026-12-03 task-analysis-delegation-20261203 S2] What: 内置 ID 白名单与终验 gate 集合纳入 A1（分析/调研/提案委派登记或N/A）。
# Why: config/builtin-steps.tsv 已新增 A1；硬编码集合不同步会让 A1 在 task_plan.md 渲染与终验消费链中被静默丢弃。lock/phase 分组不变。
# [2026-12-04 task-gate-fix-20261203-e 合并移植] 原 planctl.py:57，随 S42 拆分迁至本模块。
BUILTIN_STEP_IDS = {"S0","B6","B8","B9","B12","B13","B14","B19","R1","B1","B10","B11","B3","B4","B7","B17","B18","B5","B16","B19F","A1"}
GENERATED_HEADER = "<!-- 本文件由 planctl.py 从 plan-state.json 生成，勿直接编辑 -->"
VIEW_NAMES = ("task_plan.md", "progress.md", "verification.md", "findings.md")

def _md_table(headers: list[str], rows: list[list[Any]]) -> str:
    """生成 Markdown 表格；单元格内半角竖线转全角「｜」，避免破坏列边界。"""
    # [2026-11-26 task-spec-consumption-chain gate-fix3] What: 单元格里的半角 | 替换为全角 ｜（原为反斜杠转义 \|）。
    # Why: \| 仍保留半角 |，下游按 | split 时列数错位（含管道符的判定式会把 9 列撑成更多列）；全角字符不再是分隔符。
    # 所有表（_table/_kv_table/直接 _md_table 调用）统一经此单元格函数；无管道符的既有计划 replace 无命中，render 输出逐字节不变。
    def cell(v: Any) -> str:
        s = ", ".join(str(x) for x in v) if isinstance(v, list) else ("" if v is None else str(v))
        return s.replace("|", "｜").replace("\n", " ")
    out = ["| " + " | ".join(headers) + " |",
           "|" + "|".join(["---"] * len(headers)) + "|"]
    out.extend("| " + " | ".join(cell(c) for c in row) + " |" for row in rows)
    return "\n".join(out)


# ── [2026-11-22 task-jsonderive-deploy-20261122] MD 视图派生辅助 ────────────────
# What: 为 4 个 MD 视图提供统一的「可选段安全读取 + 显式空占位 + Phase 号归一」原语。
# Why: 原 cmd_render 只输出 7 段简表，模板全部语义段（Error Log/5Q/Research/Gate 等）无法从
#       JSON 派生；新语义段对存量空壳是可选的，缺字段/类型异常必须退化为「无数据」而非崩溃。


def _arr(doc: dict[str, Any], key: str) -> list[dict[str, Any]]:
    """取可选数组段；缺字段或非数组时返回空表（fail-loud 由 validate 负责，render 只读）。"""
    value = doc.get(key)
    return value if isinstance(value, list) else []


def _obj(doc: dict[str, Any], key: str) -> dict[str, Any]:
    """取可选对象段；缺字段或非对象时返回空字典。"""
    value = doc.get(key)
    return value if isinstance(value, dict) else {}


def _phase_no(ident: Any) -> str:
    """把 phase id（P1/1/p2）归一为模板 `### Phase N:` 的纯数字 N。

    check-3file-gate.sh 以 `^#+ Phase [0-9]+:` 定位 Phase 段，若输出 `### Phase P1:` 则
    永远匹配不到 —— 这是 Started mtime 锚点失效的直接成因，故此处统一剥掉 P 前缀。
    """
    m = re.match(r"^[Pp]?(\d+)$", str(ident))
    return m.group(1) if m else str(ident)


def _phase_match(value: Any, ident: Any) -> bool:
    """按 phase 关联 actions/files/test_results 等条目；兼容 P1 / 1 / 1 三种写法。"""
    no = _phase_no(ident)
    return str(value) in {str(ident), no, f"P{no}"}


def _cell(v: Any) -> str:
    """把数组/None 转成可读单元格文本（_md_table 亦做此处理，便于段内自由文本拼接）。"""
    if isinstance(v, list):
        return ", ".join(str(x) for x in v)
    return "" if v is None else str(v)


def _table(headers: list[str], rows: list[list[Any]], empty: str) -> str:
    """空数据补一行显式占位（Rule 71 / check-complete 3-File stub 判定的共同要求）。"""
    return _md_table(headers, rows if rows else [[empty] + [""] * (len(headers) - 1)])


def _bullets(items: list[str], empty: str, indent: str = "") -> list[str]:
    """bullet 列表；无条目时输出显式占位行，不用空段。"""
    return [f"{indent}- {x}" for x in items] if items else [f"{indent}- {empty}"]


def _kv_table(obj: dict[str, Any], keys: tuple[str, ...], labels: tuple[str, ...] | None = None,
              empty: str = "（本任务暂无记录）") -> str:
    """把对象字段渲染为「字段|值」2 列表；无任何非空字段时输出占位行。"""
    labels = labels or keys
    rows = [[label, _cell(obj.get(k, ""))] for k, label in zip(keys, labels) if obj.get(k, "") not in (None, "", [], {})]
    return _table(["字段", "值"], rows, empty)


# S-unit 表 10 列固定列序（与 templates/task_plan.md:362 逐字一致）：
# check-plan-dispatch.sh 用 awk -F'|' 的 $4/$5/$7/$8 定位执行体/输入/时长/粒度，列序不可改。
SUNIT_HEADERS = ["ID", "目标(≤1 句)", "执行体(subagent_type(model))",
                 "输入(路径 + ≤10 行摘要)", "验收(可观察)", "预估时长",
                 "粒度(三值)", "伴飞技能", "前置依赖", "状态"]

# 空段占位统一前缀（Rule 71：显式占位合法，禁推测填充）
_EMPTY = "（本任务暂无%s）"


# [2026-11-25 task-json-template P1] JSON 原生模板派生渲染：核心段仍由既有代码生成，
# 模板 kind=blocks 的锚段在核心段之后按序追加。勾选只读 template_checks（MD 勾选不回读），
# 彻底消除「MD 手改勾选」与 JSON 双源漂移。
def _template_check_index(doc: dict[str, Any]) -> tuple[dict[tuple[str, str, str], dict[str, Any]],
                                                        dict[str, dict[str, Any]]]:
    """构造 (section, block, id) → 勾选条目 索引，以及 id → 条目 的单键兜底索引。"""
    by_key: dict[tuple[str, str, str], dict[str, Any]] = {}
    by_id: dict[str, dict[str, Any]] = {}
    for check in _arr(doc, "template_checks"):
        if not isinstance(check, dict):
            continue
        cid = str(check.get("id", ""))
        if not cid:
            continue
        by_key[(str(check.get("section", "")), str(check.get("block", "")), cid)] = check
        by_id.setdefault(cid, check)
    return by_key, by_id


def _render_template_block(section: dict[str, Any], block: dict[str, Any],
                           by_key: dict[tuple[str, str, str], dict[str, Any]],
                           by_id: dict[str, dict[str, Any]]) -> list[str]:
    """把单个模板块渲染为 MD 行；checklist 的 checked 从 JSON 索引取（不读 MD 勾选）。"""
    kind = block.get("kind")
    if kind in ("markdown", "raw"):
        return str(block.get("text", "")).splitlines()
    if kind == "table":
        # [2026-11-25 task-json-template] header=columns 兼容：to-json 转换器从 MD 表头
        # 产出 header 字段，渲染器原仅认 columns，导致领域表被渲染成空段。
        columns = block.get("columns") or block.get("header")
        rows = block.get("rows")
        if not isinstance(columns, list) or not isinstance(rows, list):
            return [str(block.get("text", ""))]
        names = [str(c) for c in columns]
        normalized = [[_cell(r.get(c, "")) for c in names] if isinstance(r, dict)
                      else [_cell(c) for c in r] for r in rows]
        return [_md_table(names, normalized)]
    if kind == "checklist":
        sec_id, block_id = str(section.get("id", "")), str(block.get("id", ""))
        out: list[str] = []
        items = block.get("items")
        if not isinstance(items, list):
            return out
        for item in items:
            if not isinstance(item, dict):
                continue
            cid = str(item.get("id", ""))
            check = by_key.get((sec_id, block_id, cid)) or by_id.get(cid)
            # 缺登记时退回模板项自身的初始 checked（init 时与 JSON 一致）；绝不解析 MD 勾选。
            source = check if check is not None else item
            mark = "x" if source.get("checked") is True else " "
            text = _cell(source.get("text", item.get("text", "")))
            note = _cell(source.get("note", item.get("note", "")))
            out.append(f"- [{mark}] {text}" + (f"（{note}）" if note else ""))
        return out
    return []


def _append_template_sections(doc: dict[str, Any], lines: list[str]) -> None:
    """在核心段之后按 template_doc.sections 顺序追加 kind=blocks 的锚段；mini/l0-lite 轻量档豁免。"""
    tpl = _obj(doc, "template_doc")
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不追加复杂模板域段，保持派生视图精简。
    if not tpl or doc.get("plan_tier") in ("mini", "l0-lite"):
        return
    sections = tpl.get("sections")
    if not isinstance(sections, list):
        return
    by_key, by_id = _template_check_index(doc)
    for section in sections:
        if not isinstance(section, dict) or section.get("kind") != "blocks":
            continue
        anchor = str(section.get("anchor", "")).strip().lstrip("#").strip()
        lines += ["", f"## {anchor or section.get('id', '')}"]
        blocks = section.get("blocks")
        if not isinstance(blocks, list):
            continue
        for block in blocks:
            if isinstance(block, dict):
                lines.extend(_render_template_block(section, block, by_key, by_id))


def _render_builtin_steps(doc: dict[str, Any]) -> list[str]:
    """Render builtin steps (B1-B19+S0/R1) into task_plan.md as fixed sections."""
    checks = [c for c in _arr(doc, 'template_checks') if isinstance(c, dict) and str(c.get('id','')) in BUILTIN_STEP_IDS]
    if not checks:
        return []
    by_id = {str(c.get('id')): c for c in checks}
    def row(ids: list[str]) -> list[list[str]]:
        out = []
        for sid in ids:
            c = by_id.get(sid)
            if not c:
                continue
            mark = 'x' if c.get('checked') is True else ' '
            out.append([sid, c.get('text',''), f"[{mark}]", c.get('note','')])
        return out
    lock = ["S0","B6","B8","B9","B12","B13","B14","B19"]
    phase = ["R1","B1","B10","B11"]
    # [2026-12-03 task-analysis-delegation-20261203 S2] What: task_plan.md 收尾期渲染分组纳入 A1。
    # Why: A1 已是内置必选步骤，仅注入 plan-state 而不渲染会让计划文档与门控口径不一致；lock/phase 分组保持原样。
    final = ["B3","B4","B7","B17","B18","B5","B16","B19F","A1"]
    lines = ["", "## ✅ 内置必选步骤（计划内固定步骤；todo 从 plan-state 派生）",
             "> 证据以 plan-state/侧车/标记为准；todo 只是镜像。S0/R1/B4 为“回顾用户原话”固定步骤。",
             "", "### 计划期（写计划→锁定前）",
             _md_table(["步骤","内容","状态","证据/说明"], row(lock)),
             "", "### 每个 Phase（开工→翻转）",
             _md_table(["步骤","内容","状态","证据/说明"], row(phase)),
             "", "### 收尾期（outcome 前）",
             _md_table(["步骤","内容","状态","证据/说明"], row(final))]
    return lines

def _render_activations(doc: dict[str, Any]) -> list[str]:
    """渲染 Skill Activations 节：已激活卫星一行一条，无激活时输出 (none) 占位。

    What: 从 plan-state.json activations 段派生 `- <skill_id>: <reason> | <phases> | <trigger>`。
    Why: 核心 SKILL.md 去规则编号后靠模板/计划声明激活卫星；render 为唯一输出面，空态必须显式
         占位（避免下游把「段缺失」误判为「未声明」）；机制零内容域写死，条目内容完全由数据驱动。
    """
    items = _arr(doc, "activations")
    lines: list[str] = []
    for x in items:
        if not isinstance(x, dict):
            continue
        skill_id = _cell(x.get("skill_id", "")).strip()
        if not skill_id:
            continue
        reason = _cell(x.get("reason", "")).strip()
        phases = _cell(x.get("phases", "")).strip()
        trigger = _cell(x.get("trigger", "")).strip()
        lines.append(f"- {skill_id}: {reason} | {phases} | {trigger}")
    return lines or ["- (none): 无额外卫星激活"]

def _render_task_plan(doc: dict[str, Any], tid: str, stamp: str, meta: str,
                      top_tags: str, idx: dict[str, list[str]]) -> str:
    """重建 task_plan.md：恒输出 Requirements/Goals/Phases/R→VC/VC，其余段按数据在位追加。

    What: 原视图仅 4 张简表；本函数把 JSON 中 20+ 个语义段映射为模板同构段落。
    Why: 「MD 全派生」要求模板语义段可从 JSON 重建；空段不输出以保持视图精简（与验收条款一致）。
    """
    acc = _obj(doc, "acceptance")
    acc_badge = f"验收: {acc.get('status','awaiting')}" if acc and acc.get("status") else "验收: awaiting"
    scope_boundary = _obj(doc, "scope_boundary")
    scope_line = ""
    if scope_boundary:
        sb_enabled = bool(scope_boundary.get("enabled", False))
        sb_inc = scope_boundary.get("include", [])
        sb_exc = scope_boundary.get("exclude", [])
        inc_txt = ",".join(str(x) for x in sb_inc) if isinstance(sb_inc, list) else str(sb_inc)
        exc_txt = ",".join(str(x) for x in sb_exc) if isinstance(sb_exc, list) else str(sb_exc)
        if sb_enabled:
            scope_line = f"- scope_boundary: enabled include={inc_txt or '-'} exclude={exc_txt or '-'}"
        else:
            scope_line = f"- scope_boundary: disabled include={inc_txt or '-'} exclude={exc_txt or '-'}"
    header_lines = [
        GENERATED_HEADER, f"# Task Plan: {tid}", "", stamp.rstrip(), meta.rstrip(),
        f"- 顶层 tags: {top_tags}", f"- {acc_badge}",
    ]
    if scope_line:
        header_lines.append(scope_line)
    # [2026-12-03 task-stop-causes-20261203] 下一步置顶：模型读计划第一屏就看到可执行命令，
    # 而不是把“Next Step 散文”复述成回合最后一条消息（判例 sess_9c5898ff）。
    _next_step = str(doc.get("next_step") or "").strip()
    if _next_step:
        header_lines += [f"> {_next_step}", ""]
    header_lines.append("")
    lines: list[str] = header_lines + [
        # [2026-11-22 task-planctl-exec-surface-20261122] What: 补「🎯 用户需求原文」+R 行区块。
        # Why: attest Rule 51.1 硬门四锚（fail-closed 无 --skip 逃生口）按标题行 + R 需求行
        #   正则 ^[[:space:]]*[-*][[:space:]]+\*\*R[0-9] 校验；原 render 缺失 → 纯 CLI 流
        #   过不了 51.1（F4 闭环断裂同类）。数据源=requirements 逐条派生。
        "## 🎯 用户需求原文",
        *[f"- **{r.get('id', '')}（{r.get('type', '')}）** {r.get('text', '')}"
          for r in _arr(doc, "requirements")],
        *_render_builtin_steps(doc),
        "",
        # [2026-12-07 task-satellite-migration-20261207] What: 输出模板声明激活的卫星列表。
        # Why: 核心 SKILL.md 去规则编号后，卫星按需激活；该节是激活机制的唯一可读输出面。
        "## Skill Activations",
        *_render_activations(doc),
        "",
        "## Requirements（用户需求）",
        _md_table(["id", "type", "text", "vc", "tags"],
                  [[r.get("id"), r.get("type"), r.get("text"), r.get("vc", []), r.get("tags", [])]
                   for r in _arr(doc, "requirements")]),
        "", "## Goals（目标单元）",
        _md_table(["id", "text", "evidence", "tags"],
                  [[g.get("id"), g.get("text"), g.get("evidence", ""), g.get("tags", [])]
                   for g in _arr(doc, "goals")]),
        # [2026-11-22 task-planctl-exec-surface-20261122] What: 补「🎯 Goal 单元表」六列锚区块。
        # Why: check-plan-dispatch.sh Rule 66.5（attest 拒锁门）按本区块表头六列关键词+G<n> 连续数据行
        #   校验；原 render 缺失 → 纯 CLI 流（add→render→attest）结构性过不了 attest（F4 闭环断裂）。
        #   字段：goal 新增可选 name/verify/s_units/status；存量 goal 无 verify 时回退指向 VC 全集
        #   （诚实描述、非占位符，避免 66.5「完整验证方式列为空/占位」误伤存量数据）。
        "", "## 🎯 Goal 单元表",
        _md_table(["goal-id", "任务名", "目标", "完整验证方式", "对应 S-unit", "状态"],
                  [[g.get("id"), g.get("name", ""), g.get("text"),
                    g.get("verify", "") or "见下方 ✅ Verification Contract 区块（VC 全集）",
                    ", ".join(g.get("s_units", [])) or "-", g.get("status", "pending")]
                   for g in _arr(doc, "goals")]),
        "", "## Phases（阶段状态）",
        _md_table(["id", "status", "s_units", "v_checks", "name", "started", "tags"],
                  [[p.get("id"), p.get("status"), p.get("s_units", []), p.get("v_checks", []),
                    p.get("name", ""), p.get("started", ""), p.get("tags", [])]
                   for p in _arr(doc, "phases")]),
        "", "## R→VC 映射",
        # [2026-11-22 task-planctl-exec-surface-20261122] What: 标题去空格（原「R → VC 映射」不命中
        # attest 51.1 第 3 锚 ^#{2,3}.*R→VC 映射）；并在其后补「🧮 根源覆盖表」（第 4 锚 ^##[^#].*根源覆盖表，
        # 数据源=root_causes 五列；未登记时输出补登指引行，禁静默空表）。
        _md_table(["requirement", "vcs"],
                  [[r.get("id"), r.get("vc", [])] for r in _arr(doc, "requirements")]),
        "## 🧮 根源覆盖表（Rule 53.1 — 结果级需求全链工序审计）",
        _md_table(["工序", "缺陷面", "修复点", "VC"],
                  [[rc.get("process"), rc.get("defect"), rc.get("fix"), rc.get("vc", "-")]
                   for rc in _arr(doc, "root_causes")] or
                  [["（root_causes 未登记）",
                    "结果级需求须 planctl add --section root_causes 逐工序补登；非结果级任务在本行写「不适用（非结果级）」+定性理由",
                    "-", "-"]]),
        "", "## ✅ Verification Contract（VC 状态与判据）",
        _md_table(["#", "判定标准", "验证方式", "证据路径/命令"],
                  [[v.get("id"), v.get("criterion"), v.get("command"), v.get("evidence")]
                   for v in _arr(doc, "vcs")]),
    ]
    # [2026-11-25 task-output-example-contract] What: 渲染 Rule 113「🧩 输出示例与格式契约」区块。
    # Why: task_plan.md 由本函数全量重建，模板 MD 中的示例区块会被抹掉；必须在此从 JSON 派生，
    #      否则用户「看不到可直接查看的示例」= 改造无效。mini/L0-lite 不豁免（Rule 113.2）。
    out_examples = _arr(doc, "output_examples")
    lines += ["", "## 🧩 输出示例与格式契约（Rule 113）"]
    if out_examples:
        lines += [_md_table(["id", "交付物", "格式", "对应 VC", "完整示例", "可复用模板"],
                           [[_cell(ex.get("id", "")), _cell(ex.get("deliverable", "")),
                             _cell(ex.get("format", "")),
                             ", ".join(str(x) for x in ex.get("vc_refs", [])) or "-",
                             "见下方「完整示例」代码块", "见下方「可复用模板」代码块"]
                            for ex in out_examples])]
        for ex in out_examples:
            lines += ["", f"### 示例 {_cell(ex.get('id', ''))} · {_cell(ex.get('deliverable', ''))}",
                      f"- **格式**：{_cell(ex.get('format', ''))}",
                      f"- **对应 VC**：{', '.join(str(x) for x in ex.get('vc_refs', [])) or '-'}",
                      "", "**完整示例（可直接查看）**：", "",
                      str(ex.get("example", "")).rstrip() or "（未填写 example —— Rule 113.2 违规）",
                      "", "**可复用模板（占位符版）**：", "",
                      str(ex.get("template", "")).rstrip() or "（未填写 template —— Rule 113.2 违规）"]
    else:
        lines += ["（尚未登记 output_examples —— Rule 113.1：凡声明输出格式的交付物必须给出完整示例+可复用模板，"
                  "经 `planctl add --section output_examples` 登记；无格式交付物须显式写 none-justified 并附理由）"]
    # [2026-11-22 task-planctl-exec-surface-20261122] What: 补「🔍 调研需求与检索计划」区块（Rule 75.1）。
    # Why: check-plan-dispatch 75.1 advisory 按区块字面存在检测；数据源=research_status 对象。
    #   mini/l0-lite 轻量档豁免不输出；无数据时输出显式 LOCAL-ONLY 声明行（诚实非空段，非占位符）。
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不强制调研区块，避免轻任务噪音。
    if doc.get("plan_tier") not in ("mini", "l0-lite"):
        rs = _obj(doc, "research_status")
        if rs and (rs.get("unit") or rs.get("state")):
            rs_rows = [[rs.get("unit", "全局"), rs.get("state", "LOCAL-ONLY"),
                        rs.get("keywords", "") or "（无 NET-* 检索项）",
                        rs.get("channels", "") or "-", rs.get("output", "") or "-"]]
        else:
            rs_rows = [["全局", "LOCAL-ONLY",
                        "（无 NET-* 检索项；执行期新增外部调研须先 planctl set --section research_status 补登）", "-", "-"]]
        lines += ["", "## 🔍 调研需求与检索计划",
                  _md_table(["unit", "三态(LOCAL-ONLY/NET-RESEARCH/NET-DATA-DEPENDENT)",
                             "检索关键词", "渠道", "预期产出形态"], rs_rows)]
    phases = _arr(doc, "phases")
    # [2026-11-22 task-jsonderive-deploy-20261122] What: 逐 Phase 输出 ### 标题 + Status/Started 行。
    # Why: check-3file-gate.sh 从 task_plan.md 取 in_progress Phase、从 progress.md取 Started 锚点；
    #       简表无法提供 `### Phase N:` 标题，门控会静默退化为「无活动 Phase」。
    # [C-1 修复] What: 每 Phase 块内追加 `- **Executor:**` 行 + 该 Phase 的 S-unit 表（10 列锁序）。
    # Why: check-plan-dispatch.sh:59 以全文级 `^- \*\*Executor:\*\*` 判现代计划，:47/:51 以 `## ` 收段
    #       ——S-unit 表必须在 ### Phase 块内（下一个 ## 之前）才落解析面；独立顶层段被跳过（CR-1）。
    s_units_all = _arr(doc, "s_units")
    if phases:
        lines += ["", "## Phase 锚点明细（3file-gate/plan-dispatch 解析面）"]
        for p in phases:
            pid = _cell(p.get("id", ""))
            ph_sus = [s for s in s_units_all if s.get("phase") == pid]
            executors = "、".join(dict.fromkeys(
                str(s.get("executor", "")).strip() for s in ph_sus if str(s.get("executor", "")).strip()
            )) or "-"
            su_rows = []
            for s in ph_sus:
                name = _cell(s.get("name", ""))
                actions = _cell(s.get("actions", ""))
                goal = f"[{_cell(pid)}] {name}" + (f"（{actions}）" if actions else "")
                # [2026-11-24 task-sp-driven-invocation H5] What: 第8列「伴飞技能」改渲染 escort_skills 的 .md
                #   路径（空→「无」）；parallel 组标识从第8列移出，落第9列「前置依赖」行内注解。
                # Why: 原第8列填 parallel 使 Rule 59.2「路径+首动作 Read」无承载列；前置依赖列原恒渲 "-"
                #   恰好可复用，零列变更、不动 SUNIT_HEADERS/31 个 variant。注解用 [parallel-group:<值>]
                #   中性 token：check-plan-dispatch.sh 的 rule68_expand_deps 对非 ID token 原样输出，
                #   H4 只查 ID→组映射，不会把注解误判为非法 S-unit ID（审计 H3 风险规避）。
                _escort = _cell(s.get("escort_skills", "")).strip() or "无"
                _parallel = _cell(s.get("parallel", "")).strip()
                _deps = f"- [parallel-group:{_parallel}]" if _parallel else "-"
                # [2026-11-25 task-json-template P1] What: S-unit 第 10 列状态由 s_units[].status 派生，
                # Why: 原恒写 pending 使 JSON 中 pass/in_progress 状态在视图里永远不可见；缺省仍 pending。
                _su_status = _cell(s.get("status") or "pending")
                su_rows.append([_cell(s.get("id", "")), goal, _cell(s.get("executor", "")),
                                _cell(s.get("files", "")), _cell(s.get("verify", "")),
                                _cell(s.get("duration", "")), _cell(s.get("granularity", "")),
                                _escort, _deps, _su_status])
            _pno = _phase_no(p.get("id"))
            lines += ["", f"### Phase {_pno}: {_cell(p.get('name', ''))}".rstrip(),
                      f"- **Status:** {_cell(p.get('status', 'pending'))}",
                      f"- **Started:** {_cell(p.get('started', ''))}",
                      f"- **Executor:** {executors}"]
            # [2026-12-01 task-git-version-control] goal-gate v168 逻辑层：每个 Phase 段须有
            # `- **R 锚定**：` 行（逐段在案、计数对齐）。数据源=phases[].r_anchor（可选）。
            if str(p.get("r_anchor") or "").strip():
                lines.append(f"- **R 锚定**：{_cell(p.get('r_anchor'))}")
            # [2026-12-02 task-todo-plan-integration] 每个 Phase 固定提示回顾与必选步骤。
            lines.append(f"- **Phase必选步骤**：开工前回顾本Phase服务哪条用户原话（actions 记 R1）；修改后写 [recheck]；翻转前做 B10/B11。")
            # [2026-11-22 task-template-json-compat-20261122] R-1：V-N 映射行（check-complete
            #   VC-GATE 按 `^- \[[ xX]\] V-<P号>.<N>\s*[:：]` 计数且校验 VC-x ∈ VC 定义集）；
            #   数据源=phases[].v_checks（JSON 已有）。无 v_checks 时不输出（门按缺映射判缺口，
            #   与旧行为一致，不开逃生口）。P 号必须与 Phase 标题一致，否则门 Skipped。
            # [2026-11-25 task-json-template P1] What: V-N 映射 checkbox 由对应 vcs[].status 派生
            #   （pass→[x]；pending/fail→[ ]）；找不到对应 VC 时保持旧 [x] 兼容存量计划。
            # Why: 原恒写 [x] 使未验证 VC 在 task_plan.md 显示为已通过，check-complete 的 VC-GATE
            #   只数映射行不验真实状态，形成假绿；勾选唯一权威源是 JSON 的 vcs[].status。
            _vc_by_id = {str(v.get("id")): v for v in _arr(doc, "vcs") if isinstance(v, dict)}
            for _vni, _vcid in enumerate(p.get("v_checks", []) or [], 1):
                _vc_entry = _vc_by_id.get(str(_vcid))
                _vc_mark = "x" if _vc_entry is None or _vc_entry.get("status") == "pass" else " "
                lines.append(f"- [{_vc_mark}] V-{_pno}.{_vni}: {_cell(_vcid)}（Phase {_pno} 验证契约映射）")
            if su_rows:
                lines += [_md_table(SUNIT_HEADERS, su_rows)]

    understanding = _obj(doc, "understanding")
    if understanding:
        lines += ["", "## 🧭 指令理解迭代草稿",
                  _kv_table(understanding, ("original", "model", "options", "direction"),
                            ("① 原始指令复述", "② 模型理解", "③ 思路与候选", "④ 大体执行方向"))]

    root_causes = _arr(doc, "root_causes")
    if root_causes:
        lines += ["", "## 🧮 根源覆盖表",
                  _table(["工序", "缺陷面", "修复点", "VC"],
                         [[x.get("process"), x.get("defect"), x.get("fix"), x.get("vc")]
                          for x in root_causes], _EMPTY % "根源记录")]

    invariants = _arr(doc, "invariants")
    if invariants:
        lines += ["", "## 🔒 不变量声明区",
                  _table(["三态", "条目", "来源锚"],
                         [[x.get("state"), x.get("item"), x.get("anchor")] for x in invariants],
                         _EMPTY % "不变量")]

    spec_baseline = _arr(doc, "spec_baseline")
    if spec_baseline:
        # [2026-11-26 task-spec-consumption-chain S3] What: 既有 5 列顺序原样保留，右侧追加
        #   槽/校验命令/适用S-unit/结果 4 列（取 S3 新增 STR_FIELD，空值渲染空单元格）。
        # Why: check-spec-baseline.sh 与人工复核需在同一表内看到判定式、验证命令与最终结论，
        #   前 5 列是历史门控消费面，改序会破坏存量计划；追加列对旧行保持空值兼容。
        lines += ["", "## 🔒 规范基线（Spec-Baseline）",
                  _table(["spec_id", "约束原文(verbatim)", "来源锚(path:line)", "双向判定式", "来源 sha256",
                          "槽", "校验命令", "适用S-unit", "结果"],
                         [[x.get("id"), x.get("verbatim"), x.get("anchor"), x.get("rule"), x.get("sha"),
                           x.get("kind"), x.get("check"), x.get("applies"), x.get("result")]
                          for x in spec_baseline], _EMPTY % "规范基线")]

    progress_baseline = _arr(doc, "progress_baseline")
    if progress_baseline:
        lines += ["", "## 📦 进度产出基线",
                  _table(["基线项", "动工前快照", "关键产出/指标", "禁倒退清单", "状态"],
                         [[x.get("item"), x.get("snapshot"), x.get("metric"), x.get("ban"), x.get("status")]
                          for x in progress_baseline], _EMPTY % "进度基线")]

    scope_boundary = _obj(doc, "scope_boundary")
    if scope_boundary:
        sb_enabled = bool(scope_boundary.get("enabled", False))
        sb_include = scope_boundary.get("include", [])
        sb_exclude = scope_boundary.get("exclude", [])
        sb_by = _cell(scope_boundary.get("declared_by", ""))
        sb_at = _cell(scope_boundary.get("updated_at", ""))
        lines += ["", "## ⚠️ 执行范围限制",
                  _table(["enabled", "include", "exclude", "declared_by", "updated_at"],
                         [["true" if sb_enabled else "false",
                           ", ".join(str(x) for x in sb_include) if isinstance(sb_include, list) else _cell(sb_include),
                           ", ".join(str(x) for x in sb_exclude) if isinstance(sb_exclude, list) else _cell(sb_exclude),
                           sb_by, sb_at]],
                         _EMPTY % "范围限制")]
    scope_limits = _arr(doc, "scope_limits")
    if scope_limits:
        lines += ["", "## scope_limits 明细（兼容旧表）",
                  _table(["类别", "允许的文件", "禁止"],
                         [[x.get("category"), x.get("allow", []), x.get("deny", [])]
                          for x in scope_limits], _EMPTY % "范围限制")]

    changes = _arr(doc, "changes")
    if changes:
        lines += ["", "## 📋 变更标注表",
                  _table(["编号", "对象（文件+锚点）", "类型", "吸收判定", "用户原话（逐字）", "依据（证据）", "执行动作"],
                         [[x.get("id"), x.get("object"), x.get("type"), x.get("absorb"),
                           x.get("quote"), x.get("basis"), x.get("action")] for x in changes],
                         _EMPTY % "变更标注")]

    knowledge = _arr(doc, "knowledge")
    if knowledge:
        lines += ["", "## 📚 必要知识储备（任务知识库对齐）",
                  _table(["类别", "名称/主题", "定位（路径/URL/版本/commit SHA）", "必读级别", "已确认"],
                         [[x.get("category"), x.get("name"), x.get("loc"), x.get("level"),
                           x.get("confirmed")] for x in knowledge], _EMPTY % "知识储备")]

    core_question = _obj(doc, "core_question")
    if core_question:
        lines += ["", "## ⚠️ 核心问题定义",
                  _kv_table(core_question, ("text", "checks", "verdict"),
                            ("核心问题", "核心问题判断", "裁决"))]

    evidence_faces = _arr(doc, "evidence_faces")
    if evidence_faces:
        lines += ["", "## 🔍 证据面清单",
                  _table(["证据面", "取证对象（可指名）", "取证方式", "落盘锚", "状态"],
                         [[x.get("face"), x.get("target"), x.get("method"), x.get("anchor"),
                           x.get("status")] for x in evidence_faces], _EMPTY % "证据面")]

    active_phase = next((p for p in phases if p.get("status") == "in_progress"), None)
    if active_phase:
        lines += ["", "## Current Phase", f"Phase {_phase_no(active_phase.get('id'))}"]
    if doc.get("next_step"):
        lines += ["", "## Next Step", _cell(doc["next_step"])]

    tool_use = _arr(doc, "tool_use")
    if tool_use:
        lines += ["", "## 🧰 工具选择与编排",
                  _table(["Phase", "命中工具面（40.1 六类）", "选择理由"],
                         [[x.get("phase"), x.get("tools"), x.get("why")] for x in tool_use],
                         _EMPTY % "工具选择")]


    anti_regress = _arr(doc, "anti_regress")
    if anti_regress:
        lines += ["", "## 🛡 防倒退终检",
                  _table(["检查项", "判定方法（机器/可复核）", "证据锚", "结果"],
                         [[x.get("item"), x.get("method"), x.get("anchor"), x.get("result")]
                          for x in anti_regress], _EMPTY % "防倒退终检")]

    # 收尾对齐与清理板块：在 outcome 判定与合并回前核对口径并清理 Skill 说明 Markdown 中的新增痕迹旁注，证据落 progress。
    # 边界：代码文件注释属保护对象（不进 Agent 上下文、便于后期理解），禁止列入清理。
    _lane = str(doc.get("execution_lane", "L1"))
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不追加收尾对齐板块，保持轻任务收敛面最小。
    if doc.get("plan_tier") not in ("mini", "l0-lite") and _lane not in ("L0", "L0-T", "L0-E"):
        lines += ["", "## 🧹 收尾对齐与清理（交付前必填）",
                  _table(["类别", "检查项", "判据", "证据"],
                         [["对齐", "口径计数 / 冲突条款 / 行数快照", "冲突锚 grep 无本任务新增命中", "progress `[align-final]` 行"],
                          ["清理", "Skill 说明 Markdown 中的历史旁注 / 过期注 / 残留物；代码文件注释不在清理范围、受保护", "本任务新增痕迹注为 0（代码注释不计入）", "progress `[cleanup-final]` 行"],
                          ["精简", "新增重复/死代码/双源真相（D1-D8，Rule 124）", "零新增或已登记 KEEP/DEFER；报告含 E1-E3", "`lean-refine-report.md` + progress `[lean-refine]` 行"]],
                         _EMPTY % "收尾对齐与清理"),
                  "", "范围：只清会被 Agent 读进上下文的 Skill 说明文件；代码文件（.py/.sh/.ts 等）里的注释属保护对象，禁止清理。执行时机：outcome 判定之前、合并回动作之前；mini / L0-lite 档豁免本板块。"]

    isolation = _obj(doc, "isolation")
    if isolation:
        lines += ["", "## 🔀 隔离决策",
                  _kv_table(isolation, ("conflict", "path", "branch", "merge_back"),
                            ("conflict_scan", "isolation/worktree_path", "branch", "merge_back"))]

    fmea = _arr(doc, "fmea")
    if fmea:
        lines += ["", "## 📊 FMEA 预演",
                  _table(["Phase", "失败模式", "S(1-10)", "O(1-10)", "D(1-10)", "RPN=S×O×D", "预设兜底动作"],
                         [[x.get("phase"), x.get("mode"), x.get("severity"), x.get("occurrence"),
                           x.get("detection"), x.get("rpn"), x.get("fallback")] for x in fmea],
                         _EMPTY % "FMEA")]

    todo_sync = _arr(doc, "todo_sync")
    if todo_sync:
        lines += ["", "## 🔁 原生 Todo 同步",
                  _table(["Phase/触发", "Todo 已建/动作", "最近同步时间", "备注"],
                         [[x.get("trigger"), x.get("action"), "", ""] for x in todo_sync],
                         _EMPTY % "Todo 同步")]

    key_questions = _arr(doc, "key_questions")
    if key_questions:
        lines += ["", "## Key Questions"]
        lines += _bullets([f"{x.get('question', '')} — {x.get('answer', '')}" for x in key_questions],
                          _EMPTY % "关键问题")

    decisions = _arr(doc, "decisions")
    if decisions:
        lines += ["", "## Decisions Made",
                  _table(["Decision", "Rationale"],
                         [[x.get("decision"), x.get("rationale")] for x in decisions],
                         _EMPTY % "决策记录")]

    errors = _arr(doc, "errors")
    if errors:
        lines += ["", "## Errors Encountered",
                  _table(["Error", "Attempt", "Resolution", "Prevention（Rule 31 指针）"],
                         [[x.get("error"), x.get("attempt"), x.get("resolution"), x.get("prevention")]
                          for x in errors], _EMPTY % "错误记录")]

    batch = _obj(doc, "batch")
    if batch:
        lines += ["", "## 📦 Batch Report",
                  _kv_table(batch, ("total", "success", "failed", "rate", "sampled_pass",
                                    "sampled_fail", "pre_check", "rollback"),
                            ("total", "success", "failed", "failure_rate", "sampled_pass",
                             "sampled_fail", "pre_check", "rollback_point"))]

    delegation_stats = _obj(doc, "delegation_stats")
    if delegation_stats:
        lines += ["", "## 📊 委派统计",
                  _kv_table(delegation_stats, ("total", "subagent", "parallel_width", "verified"),
                            ("总单元数", "子代理执行数", "最大并行宽度", "复验通过数"))]

    chain = _obj(doc, "chain")
    if chain:
        lines += ["", "## 🔗 Chain 区块交接配置",
                  _kv_table(chain, ("mode", "blocks", "handoffs"), ("chain_mode", "blocks", "handoffs"))]

    # [2026-11-25 task-json-template P1] 核心段之后按序追加 JSON 模板 blocks 段（勾选派生自
    #   template_checks）；有 template_doc 即新计划，不再吐旧 template_body 附录，避免双源。
    _append_template_sections(doc, lines)

    # [2026-11-22 task-template-json-compat-20261122] 兼容兜底：仅无 template_doc 的旧计划
    #   才把 template_body 原文以附录吐出（标题降级 `^(#+ )`→`> \1` 避免与权威 51.1/66.5 锚竞争）。
    # [2026-11-25 P1] 加 `not template_doc` 门：新计划禁用该附录，mini/l0-lite 轻量档仍豁免复杂段。
    # [2026-12-02 task-tpi-p0-fixes] l0-lite 与 mini 同属轻量档：不追加 template_body 附录，避免派生视图膨胀。
    if not _obj(doc, "template_doc") and doc.get("template_body") and doc.get("plan_tier") not in ("mini", "l0-lite"):
        _tb_lines = []
        for _ln in str(doc["template_body"]).splitlines():
            _tb_lines.append(re.sub(r"^(#+ )", r"> \1", _ln) if re.match(r"^#+ ", _ln) else _ln)
        lines += ["", "## 📎 领域模板原文附录（仅供参考；权威判据以 JSON 结构化段+机器门为准）",
                  *(_tb_lines or ["（template_body 为空）"])]

    return "\n".join(lines) + "\n"


def _render_progress(doc: dict[str, Any], tid: str, stamp: str) -> str:
    """重建 progress.md：保留 Phase 状态/审计/Delegations 表，补逐 Phase 明细与全部日志段。

    What: Phase 段含 Status/Started/Actions/Files/Test Results；另含 Goals 证据行、Error Log、
          知识储备使用记录、5Q、resume 检查点表。
    Why: check-3file-gate.sh 解析 `### Phase N:` + `**Started:**`（mtime 锚），check-evidence-anchor
         解析 `[goal:G<n>]` 整行，check-context-hygiene 统计 Phase 段行数——锚格式必须逐字保留。
    """
    phases = _arr(doc, "phases")
    lines: list[str] = [
        GENERATED_HEADER, f"# Progress: {tid}", "", stamp.rstrip(), "",
        "## Phase 状态",
        _md_table(["id", "status", "tags"],
                  [[p.get("id"), p.get("status"), p.get("tags", [])] for p in phases]),
        "", "## Goals（证据锚）",
    ]
    goal_lines = [f"[goal:{g.get('id')}] {_cell(g.get('evidence', ''))}"
                  for g in _arr(doc, "goals") if g.get("evidence")]
    # [2026-11-22 task-jsonderive-deploy-20261122] What: 仅 evidence 非空的 goal 输出证据行。
    # Why: check-evidence-anchor.sh:300 按 `[goal:G<digits>]` 取整行；无 evidence 的 goal 不应产生空锚。
    lines += _bullets(goal_lines, _EMPTY % "goal 证据记录")
    lines += [
        "", "## 审计轮次",
        _md_table(["round", "verdict", "by", "C", "I", "W", "at", "tags"],
                  [[a.get("round"), a.get("verdict"), a.get("by"),
                    a.get("counts", {}).get("C"), a.get("counts", {}).get("I"),
                    a.get("counts", {}).get("W"), a.get("at"), a.get("tags", [])]
                   for a in _arr(doc, "audits")]),
        "", "## Delegations（派发登记）",
        _md_table(["id", "agent", "scope", "status", "tags"],
                  [[d.get("id"), d.get("agent"), d.get("scope"), d.get("status"), d.get("tags", [])]
                   for d in _arr(doc, "delegations")]),
        "", "## Phase 执行明细",
    ]
    for p in phases:
        pid = p.get("id")
        lines += [f"### Phase {_phase_no(pid)}: {_cell(p.get('name', ''))}".rstrip(),
                  f"- **Status:** {_cell(p.get('status', 'pending'))}",
                  f"- **Started:** {_cell(p.get('started', ''))}"]
        # [2026-12-01 task-git-version-control] goal-gate v168：progress 每个 Phase 段
        # 必须有 `- **R 锚定**：` 行，数据源=phases[].r_anchor（可选；无则保持旧输出）。
        if str(p.get("r_anchor") or "").strip():
            lines.append(f"- **R 锚定**：{_cell(p.get('r_anchor'))}")
        lines += ["- Actions taken:"]
        actions = [_cell(a.get("text", "")) for a in _arr(doc, "actions")
                   if _phase_match(a.get("phase", ""), pid)]
        lines += _bullets(actions, _EMPTY % "动作记录", indent="  ")
        lines += ["- Files created/modified:"]
        files = [f"{_cell(f.get('path', ''))} — {_cell(f.get('change', ''))}".strip(" —")
                 for f in _arr(doc, "files") if _phase_match(f.get("phase", ""), pid)]
        lines += _bullets(files, _EMPTY % "文件记录", indent="  ")
        lines += ["- Test Results:"]
        tests = [t for t in _arr(doc, "test_results") if _phase_match(t.get("phase", ""), pid)]
        lines += [_table(["Test", "Input", "Expected", "Actual", "Status"],
                         [[t.get("test"), t.get("input"), t.get("expected"), t.get("actual"),
                           t.get("status")] for t in tests], _EMPTY % "测试结果"), ""]

    resume = _obj(doc, "resume_report")
    resume_rows = [[resume.get("path"), resume.get("last")]] if resume else []
    lines += [
        "## 📚 必要知识储备使用记录",
        _table(["Phase", "引用知识源", "用途(决策/实现/验证)"],
               [[k.get("phase"), k.get("source"), k.get("purpose")]
                for k in _arr(doc, "knowledge_use")], _EMPTY % "知识使用记录"),
        "", "## Error Log",
        # [2026-11-22 task-jsonderive-deploy-20261122] 7 列锁序与 templates/progress.md 对齐：
        # check-complete.sh 按表头名 "Root Cause" 动态定位列号，表尾「触发命令/工具」增量增列不改列序。
        _table(["Timestamp", "Error", "Attempt", "Resolution", "Root Cause", "Prevention", "触发命令/工具"],
               [[e.get("timestamp"), e.get("error"), e.get("attempt"), e.get("resolution"),
                 e.get("root_cause"), e.get("prevention"), e.get("trigger")]
                for e in _arr(doc, "errors")], _EMPTY % "错误记录"),
        "", "## 5-Question Reboot Check",
        _table(["Question", "Answer"],
               [[q.get("question"), q.get("answer")] for q in _arr(doc, "reboot5q")],
               _EMPTY % "5Q 记录"),
        "", "---", "## plan-resume 报告检查点",
        _table(["plan-resume 报告路径", "上次更新"], resume_rows, _EMPTY % "plan-resume 检查点"),
    ]
    return "\n".join(lines) + "\n"


def _render_findings(doc: dict[str, Any], tid: str, stamp: str,
                     idx: dict[str, list[str]]) -> str:
    """重建 findings.md：保留 Findings 表 + tag 倒排，补 Requirements/知识对齐/Research 等段。

    What: Research Findings 由 research[] 与 findings[] 合并展示（各自带 source）。
    Why: 模板锚 `## Research Findings` / `## Technical Decisions` / `## Issues Encountered` 是子代理
          回填与终验引用面；空段用显式占位，避免 stub 判定且禁止推测填充（Rule 71）。
    """
    local_refs = sorted({ref for refs in idx.values() for ref in refs if ref.startswith(tid + "#")})
    lines: list[str] = [
        GENERATED_HEADER, f"# Findings: {tid}", "", stamp.rstrip(), "",
        "## Requirements",
    ]
    lines += _bullets([_cell(r.get("text", "")) for r in _arr(doc, "requirements")],
                      _EMPTY % "需求记录")
    lines += [
        "", "## Findings",
        _md_table(["id", "text", "source", "tags"],
                  [[f.get("id"), f.get("text"), f.get("source"), f.get("tags", [])]
                   for f in _arr(doc, "findings")]),
        "", "## 📚 必要知识储备对齐记录（Knowledge Base Alignment）",
        _table(["知识源", "定位(路径/URL)", "是否已消费", "结论落点(本文件段落)"],
               [[k.get("name"), k.get("loc"), k.get("consumed"), k.get("landing")]
                for k in _arr(doc, "knowledge")], _EMPTY % "知识对齐记录"),
        "", "## Research Findings",
    ]
    research_lines = [f"{_cell(x.get('claim', ''))} — {_cell(x.get('source', ''))}".rstrip(" —")
                      for x in _arr(doc, "research")]
    research_lines += [f"{_cell(x.get('text', ''))} — {_cell(x.get('source', ''))}".rstrip(" —")
                       for x in _arr(doc, "findings")]
    lines += _bullets(research_lines, _EMPTY % "调研发现")
    lines += [
        "", "## Technical Decisions",
        _table(["Decision", "Rationale"],
               [[d.get("decision"), d.get("rationale")] for d in _arr(doc, "decisions")],
               _EMPTY % "技术决策"),
        "", "## Issues Encountered",
        _table(["Issue", "Resolution"],
               [[i.get("issue"), i.get("resolution")] for i in _arr(doc, "issues")],
               _EMPTY % "问题记录"),
        "", "## Resources",
    ]
    lines += _bullets([_cell(r.get("locator", "")) for r in _arr(doc, "resources")],
                      _EMPTY % "资源引用")
    lines += ["", "## Visual/Browser Findings"]
    lines += _bullets([f"{_cell(v.get('finding', ''))} — {_cell(v.get('source', ''))}".rstrip(" —")
                       for v in _arr(doc, "visual")],
                      _EMPTY % "多模态发现——未产生截图/PDF/网页证据")
    lines += ["", "---", "## 本任务 tag 倒排引用",
              "\n".join(f"- {ref}" for ref in local_refs) or f"- {_EMPTY % 'tag 引用'}", ""]
    return "\n".join(lines)


def _render_verification(doc: dict[str, Any], tid: str, stamp: str) -> str:
    """重建 verification.md：保留 VC 表，补 Goal/Phase Gates/知识符合/质量门控/Goal Gate/交叉验证/5Q。

    What: 对象段（goal_verdict/quality_gates/outcome）为空时不输出对应明细，仅给显式占位。
    Why: 「终验全派生」要求这些判定面可机读；模板锚 `## Goal Gate` / `## Phase Gates` /
          `## 5-Question Reboot Check` 必须逐字保留，供终验脚本与人工恢复消费。
    """
    lines: list[str] = [
        GENERATED_HEADER, f"# Verification: {tid}", "", stamp.rstrip(), "",
        "## Goal (1 sentence)",
    ]
    lines += _bullets([_cell(g.get("text", "")) for g in _arr(doc, "goals")], _EMPTY % "Goal 语句")
    verdict = _obj(doc, "goal_verdict")
    if verdict:
        lines += ["", _kv_table(verdict, ("goal", "verdict", "evidence", "unresolved", "excluded", "next"))]
        # [2026-12-03 task-gate-fix-20261203-a/A-6] What: 修复缺陷12/I12：LANE-L0 全量终验摘要在 JSON render 下无专用字段：
        #   逐字段渲染 goal_verdict（含 result/summary/detail/message/outcome 等 _kv_table 未列字段），
        #   并补一行行首 `Total:` 判定锚；evidence 自身含 Total: 时字段行原样保留其文本。
        # Why: check-complete.sh LANE-L0 ① 只认 verification.md 的「全量终验」+行首 `Total:`+`FAIL=N`；
        #   原 render 仅把 evidence 塞进表格单元格（行首不锚、无 FAIL=N），JSON 作者必须知道隐式门控暗号
        #   才能让派生视图过门；新增专块让一次 JSON 写入即产出门可消费的终验摘要。
        #   无 Total 证据时不伪造统计锚（避免误放行/误拦既有有效 Total 行），改输出显式缺失说明；
        #   空 goal_verdict 不进入本分支，存量计划派生视图逐字节不变。
        lines += ["", "## 全量终验摘要（Goal Verdict）"]
        # 所有字段（含 result/verdict 等门侧等价摘要未覆盖者）都参与锚行提取，逐字段渲染不遗漏。
        _gv_blob = "\n".join(_cell(_v) for _v in verdict.values())
        _gv_total = re.search(r"Total\s*:\s*([^\r\n]+)", _gv_blob)
        _gv_fail = re.search(r"FAIL\s*=\s*(\d+)", _gv_blob) or re.search(r"(\d+)\s*FAIL\b", _gv_blob, re.I)
        if _gv_total:
            # 锚行置于字段行之前：即使 evidence 多行内含 Total:，门取的 head -1 仍是本行。
            _gv_seg = _gv_total.group(1).strip()
            if _gv_fail and not re.search(r"FAIL\s*=\s*\d+", _gv_seg):
                _gv_seg += f" / FAIL={_gv_fail.group(1)}"
            lines += [f"Total: {_gv_seg}"]
        elif _gv_fail and int(_gv_fail.group(1)) > 0:
            lines += [f"Total: 未提供统计明细 / FAIL={_gv_fail.group(1)}"]
        else:
            lines += ["- 未提供全量终验统计明细（goal_verdict 无 Total 证据；须补 fresh-run 摘要）"]
        lines += [f"- {_k}: {_cell(_v)}" for _k, _v in verdict.items()]
    lines += [
        "", "---", "## Verification Contract（VC 状态与判据）",
        _md_table(["id", "status", "criterion", "command", "evidence", "tags"],
                  [[v.get("id"), v.get("status"), v.get("criterion"), v.get("command"),
                    v.get("evidence"), v.get("tags", [])] for v in _arr(doc, "vcs")]),
        # [2026-11-25 task-output-example-contract] What: verification 视图附 Rule 113 示例对照指引 + 已登记示例索引。
        # Why: VC 只判「可验证」，用户投诉的是「看不到产出长什么样」；验收时须能直接对照示例，禁仅凭退出码放行。
        "", "> **输出示例对照（Rule 113）**：凡 VC 判定标准涉及输出格式/结构，须在 `task_plan.md`「🧩 输出示例与格式契约」区块有对应 `output_examples` 条目（完整示例+同结构模板+`vc_refs` 指向本 VC）；产出形态与示例不一致 = VC 未通过。",
        "", "**本计划已登记输出示例**：" + (", ".join(
            f"{ex.get('id')}（{ex.get('deliverable')} / {ex.get('format')} → {', '.join(str(x) for x in ex.get('vc_refs', []))}）"
            for ex in _arr(doc, "output_examples")
        ) if _arr(doc, "output_examples") else "（无 —— 若无格式交付物请写 none-justified 理由）"),
        "", "## Phase Gates",
        _table(["Goal", "Depends on", "Done when", "Checks", "Status"],
               [[pg.get("goal"), pg.get("depends", []), pg.get("done_when"),
                 pg.get("checks", []), pg.get("status")] for pg in _arr(doc, "phase_gates")],
               _EMPTY % "Phase Gates 记录"),
        "", "## 📚 必要知识储备符合性核验（终验项）",
        _table(["必读知识源", "核验方式(交付物对照点)", "结论(符合/偏离+说明)"],
               [[kc.get("item"), "-", kc.get("status")] for kc in _arr(doc, "knowledge_compliance")],
               _EMPTY % "知识符合性记录"),
    ]
    quality = _obj(doc, "quality_gates")
    lines += ["", "## 委派统计复验（Rule 25.4）"]
    lines += _bullets([f"**机器统计复验:** {_cell(quality['delegation_reverify'])}"]
                      if quality.get("delegation_reverify") else [], _EMPTY % "委派复验记录")
    lines += ["", "## 质量门控统计（Rule 26）"]
    lines += _bullets([f"**质量门控:** {_cell(quality['quality_control'])}"]
                      if quality.get("quality_control") else [], _EMPTY % "质量门控记录")
    outcome = _obj(doc, "outcome")
    lines += ["", "## Goal Gate (终验，所有 phase complete 后执行)"]
    if outcome:
        lines += [f"outcome: {_cell(outcome.get('result', ''))}"]
        if outcome.get("blocked_reason"):
            lines += [f"blocked_reason: {_cell(outcome['blocked_reason'])}"]
        # [2026-12-03 task-gate-fix-20261203-a/A-4] What: Goal Gate 段追加一行终验回执摘要：
        #   rc=0 显示门名/时间，rc!=0 或 forced 显示"未经终验（forced）"。
        # Why: 状态 JSON 有 verified 但派生视图不显示时，读 task_plan/verification 的人仍会把
        #   强制写入当成正常完成；回执必须在人读的终验面上同样可见。
        verified = outcome.get("verified")
        if isinstance(verified, dict):
            if verified.get("rc") == 0:
                lines += [f"verified: check-complete rc=0 @{_cell(verified.get('at', ''))}"]
            else:
                lines += ["verified: 未经终验（forced）"]
    else:
        lines += [f"- {_EMPTY % 'Goal Gate 记录'}"]
    lines += [
        "", "---", "## 交叉验证记录（Rule 108）",
        _table(["验证对象", "机械面路径（命令+结果）", "语义面路径（复检体+结论）", "判定（一致/分歧→108.4 处置）"],
               [[cc.get("item"), cc.get("method"), cc.get("result"), "-"]
                for cc in _arr(doc, "cross_checks")], _EMPTY % "交叉验证记录"),
        "", "## 5-Question Reboot Check",
        _table(["#", "Question", "Answer (fill on resume)"],
               [[i, q.get("question"), q.get("answer")]
                for i, q in enumerate(_arr(doc, "reboot5q"), 1)], _EMPTY % "5Q 记录"),
    ]
    # [2026-11-26 task-spec-consumption-chain S3] What: verification.md 尾部追加
    #   「基线-产物逐条核验表（Rule 84.15）」：仅存在 SPEC-* 行时生成；观测取 observed、
    #   结论取 result，空值显式写「待终验」，证据锚取基线 anchor。
    # Why: 规范不消费的根因是「判定式只写在计划里、派发与终验均无逐条回执」；
    #   该表把每条 SPEC 的判定式、校验命令、观测与结论落在终验视图，供 Rule 84.15 逐条核验。
    _spec_rows = [x for x in _arr(doc, "spec_baseline")
                  if isinstance(x, dict) and str(x.get("id") or "").startswith("SPEC-")]
    if _spec_rows:
        lines += ["", "## 基线-产物逐条核验表（Rule 84.15）",
                  _table(["spec_id", "双向判定式", "校验命令", "观测", "证据锚(path:line 或回执)", "结论"],
                         [[x.get("id"), x.get("rule"), x.get("check"),
                           _cell(x.get("observed")).strip() or "待终验",
                           x.get("anchor"),
                           _cell(x.get("result")).strip() or "待终验"]
                          for x in _spec_rows], _EMPTY % "基线核验记录")]
    return "\n".join(lines) + "\n"


def cmd_render(args: argparse.Namespace) -> int:
    """从权威源生成 4 个 MD 视图（保留既有文件名以兼容 hook），全部原子写。

    [2026-11-22 task-jsonderive-deploy-20261122] What: 4 视图全量重建模板语义段（原仅 4 张简表）。
    Why: 视图只读派生，Agent/人不得直接编辑；每次 render 全量覆盖，杜绝 JSON 与 MD 漂移，
         同时让 evidence-anchor / 3file-gate / context-hygiene / plan-dispatch 等机器门可消费稳定锚。
    """
    plan = check_plan_dir(args.plan_dir)
    doc = read_state(plan)
    try:
        idx = read_tag_index(plan)
    except PlanctlError:
        idx = {}  # 索引损坏不影响视图生成（状态文件仍是权威源），但不吞掉写入错误
    tid = doc["task_id"]
    stamp = f"- task_id: `{tid}`\n- 时间: created_at={doc.get('created_at','')} / updated_at={doc.get('updated_at','')}\n"
    # [2026-11-22 task-jsonderive-deploy-20261122 C-2 修复] What: meta 行改行首裸格式（无反引号）。
    # Why: check-3file-gate/check-complete/check-plan-dispatch/check-tier-consistency 等门以
    #       `plan_tier: mini`/`execution_lane: L0` 裸子串或行首锚 grep；反引号包裹使匹配全部落空
    #       → L0/mini 门控静默失效（CR-1 C-2）。原行为=反引号列表行，删除。
    # [2026-12-02 task-tpi-p0-fixes] 模板身份必须进派生视图；门控不再靠散文猜 l0-lite。
    _tt = doc.get("template_type")
    _tr = doc.get("template_ref")
    meta_lines = [f"plan_tier: {doc['plan_tier']}",
                  f"execution_lane: {doc['execution_lane']}",
                  "schema_version: " + str(doc["schema_version"])]
    if _tr:
        meta_lines.insert(0, f"template_ref: {_tr}")
    if _tt:
        meta_lines.insert(0, f"template_type: {_tt}")
    meta = "\n".join(meta_lines) + "\n"
    top_tags = ", ".join(doc.get("tags") or []) or "（无）"

    views: dict[str, str] = {
        "task_plan.md": _render_task_plan(doc, tid, stamp, meta, top_tags, idx),
        "progress.md": _render_progress(doc, tid, stamp),
        "verification.md": _render_verification(doc, tid, stamp),
        "findings.md": _render_findings(doc, tid, stamp, idx),
    }

    written = []
    for name in VIEW_NAMES:
        atomic_write(plan / name, views[name])
        written.append(str(plan / name))
    # [2026-12-03 task-stop-causes-20261203] 视图落盘后证据面才完整（progress.md 里的
    # [recheck]/[recall-final] 等标记刚可见）。此时重算 next_step，若变化则回写权威源并重渲染
    # task_plan.md，避免“下一步”滞后一轮、指回已完成的步骤。
    _fresh_next = derive_next_step(doc, plan)
    if _fresh_next != str(doc.get("next_step") or ""):
        doc["next_step"] = _fresh_next
        atomic_write(plan / "task_plan.md", _render_task_plan(doc, tid, stamp, meta, top_tags, idx))
        try:
            commit_state(plan, doc, backup=False, touch=False)
        except PlanctlError as _e:
            print(f"[render] WARN next_step 回写跳过（写前校验未过）: {_e}", file=sys.stderr)
    emit({"rendered": written, "updated_at": doc.get("updated_at", "")})
    return 0

def _render_self_via_subprocess(plan_dir: Path) -> None:
    """子进程调自身 render --plan-dir，使派生视图与刚提交的权威源一致。

    What: 用 sys.executable + 当前脚本路径调用 render，check=False 捕获输出避免污染 stdout。
    Why: spec 要求 commit_state 后调 render（子进程调自身），复用 render 的完整派生逻辑而非内联复制。
    """
    # [2026-12-03 S42] __file__ 现为 lib/planctl_render.py；目标是 scripts/planctl.py。
    # What: 路径从 Path(__file__) 改为 SCRIPT_DIR/planctl.py（SCRIPT_DIR 来自 planctl_common）。
    # Why: 机械拆分后模块下沉一层，保持“子进程调自身 render”语义不变。
    subprocess.run(
        [sys.executable, str(SCRIPT_DIR / "planctl.py"), "render", "--plan-dir", str(plan_dir)],
        check=False,
        capture_output=True,
        text=True,
    )

