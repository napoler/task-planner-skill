#!/usr/bin/env bash
# check-gate-schema-consistency.sh — 门/schema/默认面三面字段集对账门
#
# [2026-12-06 task-gate-schema-consistency-20261206] What: 对账
#   (1) schemas/plan-state.schema.json 的 section 条目 properties 键集（$ref 指向 definitions
#       或 inline items 均支持），(2) scripts/lib/planctl_gates.py 的 _validate_entry 各
#       section 分支最终 known 键集，(3) scripts/planctl.py 的默认面 ENTRY_DEFAULTS 各
#       section 键集（变量别名 SECTION_DEFAULTS 兼容）。
#   口径（CR-W1 限定）：schema ↔ planctl_gates 双向全等；ENTRY_DEFAULTS ⊆ 另两面（子集语义，
#   合法子集如 decisions.blocking 在 schema/手写面有而默认面刻意无）；默认面单边缺不算漂移。
# Why: 既有事故中 check-research-footing.sh F7 引导 Agent 写 research[].note，但 schema
#       additionalProperties:false、手写校验 known 集、planctl 默认面三面都没有 note，正规
#       写入口一律拒收，Agent 被迫直写 plan-state.json。本门把"门引导字段超出 schema 声明面"
#       变成机械失败（接线点=attest-plan.sh 锁定链，见 gate-schedule.tsv 行）：任一面对字段
#       单方面增删改导致口径漂移时，写前门即 FAIL，不再靠人眼同步。
#
# 用法: check-gate-schema-consistency.sh [--warn] [--dry-run]
#                                       [--schema PATH] [--gates PATH] [--planctl PATH]
#                                       [SCHEMA GATES PLANCTL]
#   --warn    仅 stderr 告警、rc0（迁移期观察档）；默认 enforce 档漂移 rc1。
#   --dry-run 只读门本就只读，收下 flag 不做事（兼容统一调用习惯）。
#   文件覆盖优先级: 位置参数 > --flag > 环境变量 > 脚本相对默认路径。
# rc: 0=三面对账一致（或 --warn） / 1=漂移 / 2=环境错误（源文件缺失或结构无法静态判定）。
set -euo pipefail

MODE="enforce"
SCHEMA=""
GATES=""
PLANCTL=""
POS=()

while [ "$#" -gt 0 ]; do
  case "$1" in
    --warn) MODE="warn"; shift ;;
    --dry-run) shift ;;
    --schema) [ "$#" -ge 2 ] || { echo "[gate-schema] ENV: --schema 缺参数" >&2; exit 2; }; SCHEMA="$2"; shift 2 ;;
    --gates) [ "$#" -ge 2 ] || { echo "[gate-schema] ENV: --gates 缺参数" >&2; exit 2; }; GATES="$2"; shift 2 ;;
    --planctl) [ "$#" -ge 2 ] || { echo "[gate-schema] ENV: --planctl 缺参数" >&2; exit 2; }; PLANCTL="$2"; shift 2 ;;
    -h|--help) sed -n '3,18p' "${BASH_SOURCE[0]}"; exit 0 ;;
    --) shift; while [ "$#" -gt 0 ]; do POS+=("$1"); shift; done ;;
    -*) echo "[gate-schema] ENV: 未知参数 $1" >&2; exit 2 ;;
    *) POS+=("$1"); shift ;;
  esac
done

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SCHEMA="${SCHEMA:-${GATE_SCHEMA:-$TP_DIR/schemas/plan-state.schema.json}}"
GATES="${GATES:-${GATE_GATES:-$SCRIPT_DIR/lib/planctl_gates.py}}"
PLANCTL="${PLANCTL:-${GATE_PLANCTL:-$SCRIPT_DIR/planctl.py}}"
if [ "${#POS[@]}" -ge 1 ]; then SCHEMA="${POS[0]}"; fi
if [ "${#POS[@]}" -ge 2 ]; then GATES="${POS[1]}"; fi
if [ "${#POS[@]}" -ge 3 ]; then PLANCTL="${POS[2]}"; fi

python3 - "$MODE" "$SCHEMA" "$GATES" "$PLANCTL" <<'PY'
"""三面字段集静态对账：不 import、不执行被扫描的 Python 源码，仅用 ast 解析。"""
import ast
import json
import sys
from pathlib import Path

PREFIX = "[gate-schema]"
mode, schema_path, gates_path, planctl_path = sys.argv[1:5]
UNIVERSAL = {"id", "tags"}  # 手写面固定预置 id/tags；默认面刻意不补 id；schema 各定义声明不一。

def env_die(msg):
    """环境/结构异常一律 rc2 显式曝光，禁静默当成 PASS。"""
    print("%s ENV: %s" % (PREFIX, msg), file=sys.stderr)
    sys.exit(2)

try:
    schema = json.loads(Path(schema_path).read_text(encoding="utf-8"))
    gates_tree = ast.parse(Path(gates_path).read_text(encoding="utf-8"), filename=gates_path)
    planctl_tree = ast.parse(Path(planctl_path).read_text(encoding="utf-8"), filename=planctl_path)
except (OSError, ValueError, SyntaxError) as exc:
    env_die("读取/解析三面源文件失败: %s" % exc)

if not isinstance(schema, dict) or not isinstance(schema.get("properties"), dict):
    env_die("schema 顶层 properties 缺失或非 object")
definitions = schema.get("definitions") or {}

def const_str(node):
    return node.value if isinstance(node, ast.Constant) and isinstance(node.value, str) else None

def literal_keys(node):
    """取 dict 字面量的字符串键；动态键/非字面量结构显式 rc2，不猜。"""
    if not isinstance(node, ast.Dict):
        env_die("期望 dict 字面量，实际 %s（第 %s 行）" % (type(node).__name__, getattr(node, "lineno", "?")))
    keys = set()
    for key in node.keys:
        name = const_str(key)
        if name is None:
            env_die("dict 含非字符串键（第 %s 行）" % getattr(key, "lineno", "?"))
        keys.add(name)
    return keys

def comp_keys(node):
    """known.update({k: FIELD for k in ("a", "b")}) 的元组键集。"""
    if len(node.generators) != 1 or not isinstance(node.generators[0].iter, (ast.Tuple, ast.List, ast.Set)):
        env_die("dict 推导式迭代源无法静态判定（第 %s 行）" % node.lineno)
    names = [const_str(el) for el in node.generators[0].iter.elts]
    if any(n is None for n in names):
        env_die("dict 推导式含非字符串键（第 %s 行）" % node.lineno)
    return set(names)

def apply_known(known, stmt):
    """按语句推进 known 键集：= 全量替换 / update 增量 / [key] 单点 / |= 增量。"""
    if isinstance(stmt, ast.Assign) or isinstance(stmt, ast.AnnAssign):
        targets = stmt.targets if isinstance(stmt, ast.Assign) else [stmt.target]
        for target in targets:
            if isinstance(target, ast.Name) and target.id == "known":
                known.clear()
                known |= literal_keys(stmt.value)
                return
            if (isinstance(target, ast.Subscript) and isinstance(target.value, ast.Name)
                    and target.value.id == "known"):
                name = const_str(target.slice)
                if name is None:
                    env_die("known[...] 下标非字符串（第 %s 行）" % stmt.lineno)
                known.add(name)
                return
    if isinstance(stmt, ast.AugAssign) and isinstance(stmt.target, ast.Name) and stmt.target.id == "known":
        known |= literal_keys(stmt.value)
        return
    if isinstance(stmt, ast.Expr) and isinstance(stmt.value, ast.Call):
        func = stmt.value.func
        if (isinstance(func, ast.Attribute) and func.attr == "update"
                and isinstance(func.value, ast.Name) and func.value.id == "known"):
            if stmt.value.keywords:
                env_die("known.update(**kwargs) 无法静态判定（第 %s 行）" % stmt.lineno)
            for arg in stmt.value.args:
                if isinstance(arg, ast.Dict):
                    known |= literal_keys(arg)
                elif isinstance(arg, ast.DictComp):
                    known |= comp_keys(arg)
                else:
                    env_die("known.update 实参无法静态判定（第 %s 行）" % stmt.lineno)

def apply_block(known, stmts):
    """嵌套 if/with/try 内的 known 变更同样计入，避免漏扫造成假 PASS。"""
    for stmt in stmts:
        if isinstance(stmt, ast.If):
            apply_block(known, stmt.body)
            apply_block(known, stmt.orelse)
        elif isinstance(stmt, (ast.With, ast.Try)):
            apply_block(known, stmt.body)
            for handler in getattr(stmt, "handlers", []):
                apply_block(known, handler.body)
            apply_block(known, getattr(stmt, "orelse", []))
            apply_block(known, getattr(stmt, "finalbody", []))
        else:
            apply_known(known, stmt)

def section_of(test):
    if (isinstance(test, ast.Compare) and isinstance(test.left, ast.Name)
            and test.left.id == "section" and test.ops
            and isinstance(test.ops[0], ast.Eq)):
        return const_str(test.comparators[0])
    return None

fn = next((node for node in gates_tree.body
           if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)) and node.name == "_validate_entry"), None)
if fn is None:
    env_die("planctl_gates.py 未找到 _validate_entry")

base_known = set()
first_branch = None
for idx, stmt in enumerate(fn.body):
    if isinstance(stmt, ast.If) and section_of(stmt.test) is not None:
        first_branch = idx
        break
    apply_block(base_known, [stmt])
if first_branch is None:
    env_die("_validate_entry 未找到 section 分支")

gates_sets = {}

def walk_chain(stmts):
    """AST 的 elif 是嵌套 If(orelse)：逐段取 section 分支并在其 body 上推进 known。"""
    for stmt in stmts:
        if isinstance(stmt, ast.If):
            sec = section_of(stmt.test)
            if sec is not None:
                if sec in gates_sets:
                    env_die("section %s 在 _validate_entry 重复分支" % sec)
                known = set(base_known)
                apply_block(known, stmt.body)
                gates_sets[sec] = known
                walk_chain(stmt.orelse)
                return
            walk_chain(stmt.body)
            walk_chain(stmt.orelse)

walk_chain(fn.body[first_branch:])
if not gates_sets:
    env_die("_validate_entry 未抽出任何 section known 集")

def assigned_name(node):
    if isinstance(node, ast.Assign) and len(node.targets) == 1 and isinstance(node.targets[0], ast.Name):
        return node.targets[0].id
    if isinstance(node, ast.AnnAssign) and isinstance(node.target, ast.Name):
        return node.target.id
    return None

default_nodes = [node for node in ast.walk(planctl_tree)
                 if assigned_name(node) in ("ENTRY_DEFAULTS", "SECTION_DEFAULTS")]
if len(default_nodes) != 1:
    env_die("planctl.py 默认面定义应恰好 1 处（ENTRY_DEFAULTS/SECTION_DEFAULTS），实际 %d" % len(default_nodes))
if not isinstance(default_nodes[0].value, ast.Dict):
    env_die("默认面不是 dict 字面量")
defaults = {}
for key_node, val_node in zip(default_nodes[0].value.keys, default_nodes[0].value.values):
    sec = const_str(key_node)
    if sec is None:
        env_die("默认面含非字符串 section 键")
    if not isinstance(val_node, ast.Dict):
        env_die("section %s 默认面不是 dict 字面量（第 %s 行）" % (sec, val_node.lineno))
    defaults[sec] = literal_keys(val_node)

schema_props = {}
schema_arrays = set()
for sec, node in schema["properties"].items():
    if not isinstance(node, dict) or node.get("type") != "array":
        continue
    schema_arrays.add(sec)
    item = node.get("items")
    if isinstance(item, dict):
        ref = item.get("$ref")
        target = definitions.get(ref.rsplit("/", 1)[-1]) if isinstance(ref, str) and ref.startswith("#/definitions/") else item
    else:
        target = node
    if not isinstance(target, dict) or not isinstance(target.get("properties"), dict):
        env_die("schema section %s 无可用 properties 键集" % sec)
    schema_props[sec] = set(target["properties"])

# [2026-12-06] What: 已登记的合法单边字段（section -> 允许单边出现的面 -> 字段集）。
# Why: 这些字段历史上先落在写入/校验面或只写在 schema，强制三方全等会误判存量合法态；
#       登记项逐条带原因，未登记的任何新漂移一律 FAIL（禁宽泛白名单）。
ALLOWED_ASYMMETRY = {
    # 2026-12-03 S35/条8：手写面先加 verified（实跑凭证），schema vc 定义尚未登记。
    "vcs": {"gates": {"verified"}},
    # 2026-12-03 S36/条9：独立审计产物绑定只在手写面校验，schema audit 定义未登记。
    "audits": {"gates": {"artifact", "artifact_sha256"}},
    # 2026-11-22 jsonderive：target 在 schema 声明但写入面不消费（渲染侧遗留字段）。
    "spec_baseline": {"schema": {"target"}},
}
# 默认面只补必填/常用字段：schema/手写面多出的可选字段（goals.name、phases.r_anchor、
# decisions.blocking、s_units.status 等）由调用方显式给，属合法子集，不按漂移处理。

drifts = []
aligned = 0
allowed_count = 0

def drift(sec, field, from_face, to_face):
    drifts.append("%s: %s 在 %s 有但 %s 缺" % (sec, field, from_face, to_face))

def compare(sec, extra, from_face, to_face, allowed):
    global allowed_count
    for field in sorted(extra):
        if field in allowed:
            allowed_count += 1
        else:
            drift(sec, field, from_face, to_face)

for sec in sorted(set(schema_arrays) | set(gates_sets) | set(defaults)):
    if (sec not in schema_arrays or sec not in gates_sets or sec not in defaults):
        for face, present in (("schema", sec in schema_arrays),
                              ("planctl_gates", sec in gates_sets),
                              ("ENTRY_DEFAULTS", sec in defaults)):
            if not present:
                drifts.append("%s: section %s 在其余面有但 %s 缺" % (sec, sec, face))
        continue
    sch = schema_props[sec] | UNIVERSAL
    gate = gates_sets[sec] | UNIVERSAL
    default = defaults[sec] | UNIVERSAL
    aligned += len(sch & gate & default)
    exc = ALLOWED_ASYMMETRY.get(sec, {})
    compare(sec, gate - sch, "planctl_gates", "schema", exc.get("gates", set()))
    compare(sec, default - sch, "ENTRY_DEFAULTS", "schema", exc.get("defaults", set()))
    compare(sec, default - gate, "ENTRY_DEFAULTS", "planctl_gates", set())
    compare(sec, sch - gate, "schema", "planctl_gates", exc.get("schema", set()))

if drifts:
    tag = "WARN" if mode == "warn" else "FAIL"
    for line in drifts:
        print("%s %s: %s" % (PREFIX, tag, line), file=sys.stderr)
    print("%s %s: 共 %d 处三面漂移（%s）" % (PREFIX, tag, len(drifts),
          "--warn 档仅告警 rc0" if mode == "warn" else "默认 enforce 档 rc1"), file=sys.stderr)
    sys.exit(0 if mode == "warn" else 1)

print("%s PASS: %d 个 section 对账一致（schema↔planctl_gates 双向全等 + ENTRY_DEFAULTS 子集语义；%d 个字段键对齐）" % (
    PREFIX, len(defaults), aligned))
print("%s INFO: %d 处已登记合法单边字段（vcs.verified / audits.artifact / audits.artifact_sha256 / spec_baseline.target）" % (
    PREFIX, allowed_count))
PY
