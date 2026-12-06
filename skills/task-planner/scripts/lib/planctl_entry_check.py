#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""planctl_entry_check.py — data 型格式契约的 planctl 入口校验通道。

What: 从 skills/task-planner/spec/format-contracts.json（格式契约唯一权威源）读出
      writer=="data" 且声明了 entry_check 的契约，对 planctl add/set 即将写入的值跑入口正则
      （[CR-r1 M-2] 整串 fullmatch）；hard 不匹配时生成一条内嵌 good 示例的单行拒收报错，
      advisory 不匹配时只打一行 stderr WARN 后放行（[CR-r1 M-1] 提示不阻断）。
Why: [2026-12-07 task-contract-writer-split S2] 用户裁决 R2 —— 格式教学从「加载期整表正反例」
     下沉到「入口拒收报错点」。改前 planctl 入口零格式校验（planctl.py/scripts/lib 全文
     S[0-9] 零命中），坏值（如 SU1）要等到 attest/派生门才爆，形成返工环（task-v076 判例）。
     改后坏值在写入前即被拒收，报错直接给出契约 id、入口正则与 good 示例。
约束（边界，与派发书硬约束一致）:
  1) 只校验形态、不校验上限：契约 entry_check.pattern 是形态正则；粒度三值超限等上限提示
     仍归既有门（如 check-plan-dispatch.sh），本通道不得自行加阈值。
  2) 通道通用、不特判任何契约 id：逐条遍历契约的 entry_check 声明，新增 data 型契约只需在
     JSON 里声明 section/field/pattern/message 即自动生效。
  3) 只对含 entry_check 的分节生效：findings/decisions 等无 entry_check 契约的分节零行为变化
     （向后兼容）。
  4) 错误必须可见：契约源缺失 = 部署损坏信号（[CR-r1 m-2] 更正：install-stub 全量 rsync 未排除
     spec/，正常部署位必带 spec/format-contracts.json；端点缺源属安装损坏而非合法形态），现保留
     「一行 stderr 告警后放行」仅为兼容存量旧部署，装好即应消失；源 JSON 损坏/契约声明非法 = 配置
     错误，抛 ValueError 由调用方按用户错误退出（不吞错）。
stdlib-only（Python 3.8+，与 planctl.py 一致）；本模块不 import planctl_common，保持可独立
ut 测试（路径全部由 __file__ 推导）。
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Any, Iterable, Mapping, Optional

# 路径推导：lib/ 下模块 parents[1]=scripts/，再上一层=skills/task-planner/（与 planctl_common
# 的 SKILL_DIR 语义等价，但不 import 以保持本模块独立）。
SCRIPT_DIR = Path(__file__).resolve().parents[1]
SKILL_DIR = SCRIPT_DIR.parent
CONTRACTS_PATH = SKILL_DIR / "spec" / "format-contracts.json"

# 进程内只告警一次「契约源缺失」，避免同一 planctl 调用链重复刷屏（stdout JSON 契约不受影响）。
_missing_warned = False

# 拒收报错行前缀与尾注：OE-2（plan-state output_examples）定义的唯一文案模板。
REJECT_PREFIX = "[planctl] 入口校验拒绝写入: "
# advisory 型契约不匹配时的提示前缀（[CR-r1 M-1]：提示不阻断，契约自身语义；含字面 WARN 便于
# 脚本/用户 grep 判别——selftest-contract-writer-split CW-09 断言 stderr 含 WARN）。
WARN_PREFIX = "[planctl] WARN 入口校验提示（不阻断）: "
REJECT_SUFFIX = "；修值请重发 planctl add/set"


def _warn_once_missing(path: Path) -> None:
    """契约源缺失时打一行可见告警（stderr）；不阻断写入。

    [CR-r1 m-2] 部署事实更正：薄壳 rsync 未排除 spec/，正常部署位必带格式契约源，缺源=安装损坏；
        保留「告警后放行」仅为兼容未重装旧部署（装好即不再出现），而非「合法缺源形态」。
    """
    global _missing_warned
    if not _missing_warned:
        print(
            "[planctl] entry_check: 格式契约源缺失 %s，跳过入口校验" % path,
            file=sys.stderr,
        )
        _missing_warned = True


def load_entry_contracts(path: Optional[Path] = None) -> list[dict[str, Any]]:
    """读权威源并返回 writer=="data" 且声明 entry_check 的契约列表。

    What: 一次性完成「读 JSON → 过滤 data 型 + 有 entry_check → 校验声明齐备 → 正则可编译」。
    Why: 入口校验的错误信息质量取决于契约声明完整性；缺 section/field/pattern 或正则非法时
         这里就 fail（抛 ValueError 由调用方转 rc=1），而不是写入后等事后门暴露。
    返回: 契约 dict 列表（保持 JSON 原顺序，首个命中者报错——同字段多契约时顺序即优先级）。
    """
    p = path or CONTRACTS_PATH
    if not p.is_file():
        _warn_once_missing(p)
        return []
    try:
        with open(p, "r", encoding="utf-8") as f:
            data = json.load(f)
    except (json.JSONDecodeError, UnicodeDecodeError) as exc:
        raise ValueError("格式契约权威源 JSON 损坏: %s（%s）" % (p, exc)) from exc
    contracts = data.get("contracts") if isinstance(data, dict) else None
    if not isinstance(contracts, list):
        raise ValueError("格式契约权威源缺 contracts 数组: %s" % p)

    result: list[dict[str, Any]] = []
    for c in contracts:
        if not isinstance(c, dict):
            raise ValueError("格式契约条目非法（非 object）: %r" % (c,))
        if c.get("writer") != "data":
            continue
        ec = c.get("entry_check")
        if ec is None:
            continue
        if not isinstance(ec, dict):
            raise ValueError("契约 %s entry_check 非法（非 object）" % c.get("id", "?"))
        for key in ("section", "field", "pattern"):
            if not isinstance(ec.get(key), str) or not ec.get(key):
                raise ValueError("契约 %s entry_check 缺 %s" % (c.get("id", "?"), key))
        try:
            re.compile(ec["pattern"])
        except re.error as exc:
            raise ValueError(
                "契约 %s entry_check.pattern 非法正则: %s（%s）"
                % (c.get("id", "?"), ec["pattern"], exc)
            ) from exc
        result.append(c)
    return result


def _as_text(value: Any) -> str:
    """把待校验值转成参与正则匹配的文本。

    What: str 原样；None 视为空串（空值应被非空类正则拒绝，而不是变成字面量 "None" 蒙混过 .+）。
    Why: 入口校验的对象是模型供出的文本形态；None 等价「未供值」，必须走空串判定。
    """
    if isinstance(value, str):
        return value
    if value is None:
        return ""
    return str(value)


def _one_line(text: Any) -> str:
    """把任意文本压成单行（换行/连续空白折叠为一个空格）。

    Why: OE-2 模板规定报错是 stderr 单行文本；契约 good 里可能存在整行/多行 markdown 示例
         （如 vc-verify-command-pair 的 Verify command 块），直接内嵌会破单行形态。
    """
    return " ".join(str(text).split())


def _field_sample(contract: Mapping[str, Any]) -> str:
    """解析 field 级的 good 示例文本（优先值级，回退整条 good）。

    What: ① entry_check.good（[CR-r1 m-1] 7 条 data 契约已全部补结构化值级样例，成为主路径）；
          ② 从 entry_check.message 的「示例: <X>」片段提取（存量/未来未补 good 的契约兜底）；
          ③ 回退契约 good 字段。
    Why: 报错要教「这个字段该写成什么」，整行 good 对 id 字段是超集噪声；结构化字段优先可避免
         报错质量随 message 文案改写而退化（原文本解析脆弱面，见 CR-r1 m-1）。
    """
    ec = contract.get("entry_check") or {}
    good = ec.get("good")
    if isinstance(good, str) and good.strip():
        return _one_line(good)
    msg = ec.get("message")
    if isinstance(msg, str):
        # 「示例: X」后到第一个中文逗号/分号为止；再剥离尾注「（契约 <id>）」。
        m = re.search(r"示例[:：]\s*([^，；]+)", msg)
        if m:
            sample = re.sub(r"（契约[^）]*）$", "", m.group(1)).strip()
            if sample:
                return _one_line(sample)
    return _one_line(contract.get("good", ""))


def _mismatch_detail(contract: Mapping[str, Any], section: str, field: str, value: Any) -> str:
    """组装「分节.字段=值 不匹配契约 … 正确形态示例 …」主体（reject/warn 共用）。

    Why: [CR-r1 M-1] hard 拒收与 advisory 提示除前缀外文案必须同源，避免两套模板漂移。
    """
    ec = contract.get("entry_check") or {}
    cid = str(contract.get("id", "?"))
    note = _one_line(ec.get("message") or contract.get("requirement") or "")
    # 契约 id 已在句中出现，去掉 message 尾注「（契约 <id>）」避免同句重复。
    note = re.sub(r"（契约\s*%s\s*）$" % re.escape(cid), "", note).strip()
    tail = ("（%s%s）" % (note, REJECT_SUFFIX)) if note else ("（%s）" % REJECT_SUFFIX.lstrip("；"))
    return "%s.%s=%s 不匹配契约 %s 入口正则 %s —— 正确形态示例: %s%s" % (
        section,
        field,
        _one_line(_as_text(value)),
        cid,
        str(ec.get("pattern", "")),
        _field_sample(contract),
        tail,
    )


def build_reject_line(contract: Mapping[str, Any], section: str, field: str, value: Any) -> str:
    """按 OE-2 唯一模板组装单行拒收报错（含契约 id、入口正则与 good 示例）。

    模板: [planctl] 入口校验拒绝写入: <分节>.<字段>=<值> 不匹配契约 <契约id> 入口正则 <pattern>
          —— 正确形态示例: <good>（<人读说明>；修值请重发 planctl add/set）
    """
    return REJECT_PREFIX + _mismatch_detail(contract, section, field, value)


def build_warn_line(contract: Mapping[str, Any], section: str, field: str, value: Any) -> str:
    """组装 advisory 型契约不匹配时的单行 WARN（可见但不阻断写入）。

    Why: [CR-r1 M-1] 契约 tier=advisory 的语义是「提示不阻断」（如 s_units.duration 超限只提示，
         见 format-contracts.json s-unit-duration-format requirement 与 2026-09-16 用户裁决）；
         入口通道原先一律 hard 拒收，把提示级降级为硬门（加载期又因 tier 过滤不可见），
         形成「不可见却硬拦」。现为：advisory 命中不匹配 → stderr WARN 后放行入库。
    """
    return WARN_PREFIX + _mismatch_detail(contract, section, field, value)


def check_entry(
    section: str,
    entry: Mapping[str, Any],
    fields: Optional[Iterable[str]] = None,
    *,
    path: Optional[Path] = None,
) -> Optional[str]:
    """校验 entry 中被契约覆盖的字段值；返回首条 hard 拒收行，全部通过（或仅 advisory 提示）返回 None。

    参数:
      section: planctl 分节名（与 entry_check.section 对齐）。
      entry:   待写入条目（normalize_entry 后的形态，字段名已归一）。
      fields:  本次实际供值的字段集合（add=payload 键 / set=单个 --field）；None=校验契约
               覆盖的所有字段。入口校验只针对模型显式供值，默认补出的空串不参与——
               否则「最小 id add」历史用法会被向后不兼容地拒掉（executor/granularity 等默认空串）。
    Why: 坏值是模型写出来的，不是默认面造出来的；只校供值面既命中 R2 目标（SU1 类坏值），
         又保持既有 add/set 调用兼容。tier=advisory 的契约不匹配只 WARN 不拒（CR-r1 M-1）。
    """
    contracts = load_entry_contracts(path)
    if not contracts:
        return None
    # 同 section 的契约按 JSON 顺序遍历；fields 过滤后逐字段取 entry 实际值跑正则。
    supplied = None if fields is None else set(fields)
    for contract in contracts:
        ec = contract["entry_check"]
        if ec["section"] != section:
            continue
        field = ec["field"]
        if supplied is not None and field not in supplied:
            continue
        if field not in entry:
            continue
        value = entry[field]
        # [CR-r1 M-2] What: re.search → re.fullmatch（整串匹配，禁尾部换行/前缀片段蒙混）。
        # Why: re.search + `$` 允许尾部换行（实测 id="S3\n" 过入口，与 ^S[0-9]+$ 契约不符）；
        #      入口校验的语义就是「整值形态匹配」，fullmatch 与契约 anchors 语义一致。
        if re.fullmatch(ec["pattern"], _as_text(value)):
            continue
        # [CR-r1 M-1] advisory 型契约不匹配只提示不阻断（契约自身「提示不阻断」语义）。
        if str(contract.get("tier") or "").strip() == "advisory":
            print(build_warn_line(contract, section, field, value), file=sys.stderr)
            continue
        return build_reject_line(contract, section, field, value)
    return None
