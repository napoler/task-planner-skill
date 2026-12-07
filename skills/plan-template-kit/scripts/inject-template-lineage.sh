#!/usr/bin/env bash
set -euo pipefail

# inject-template-lineage.sh
# [2026-11-25 task-json-template P5] JSON 原生模板接入：
#   What: 对应 templates/json/<type>.template.json 存在时，从 meta.lineage 读 spec_version/pruned 写入 MD 注释视图；
#         无 JSON 时仍按旧 MD 注释/标题计算（旧模板兼容）。
#   Why:  JSON 是模板权威源；注入脚本只读 JSON、不回写 JSON（防把派生的 MD 视图反向污染真源）。
# Idempotently inject <!-- template-lineage: ... --> headers into variant/base templates.
# Placement (返工#1 fix): insert after first H1 (`# `) line.
#   - base task_plan.md: if H1 is immediately followed by `<!-- 渲染契约` comment line, insert after that comment line.
#   - variants: insert immediately after H1 line.
# Usage:
#   inject-template-lineage.sh [--dry-run] [--with-base]
# Run from anywhere; paths resolved relative to script location (worktree root).

DRY_RUN=0
WITH_BASE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --with-base) WITH_BASE=1 ;;
    -h|--help)
      sed -n '1,24p' "$0"; exit 0 ;;
    *) echo "Unknown arg: $arg" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
BASE="$ROOT/skills/task-planner/templates/task_plan.md"
VARIANT_DIR="$ROOT/skills/task-planner/templates/variant"
JSON_DIR="$ROOT/skills/task-planner/templates/json"
KIT_SKILL="$ROOT/skills/plan-template-kit/SKILL.md"
# [2026-12-08 task-kit-align-spec2 fix-wave C1] 传入注册表，供 Python 在 kit 声明缺失时读取 SPEC_VERSION 兜底。
REGISTRY="$ROOT/skills/plan-template-kit/references/principle-template-registry.md"

EXEMPT_RE='^(mini-lite-type\.md|l0-lite-type\.md)$'
PRUNED_REASON='variant=领域裁剪全文，裁剪面以本清单显式登记（Rule 34.5 派生登记）'

python3 - "$ROOT" "$BASE" "$VARIANT_DIR" "$KIT_SKILL" "$DRY_RUN" "$WITH_BASE" "$EXEMPT_RE" "$PRUNED_REASON" "$JSON_DIR" "$REGISTRY" <<'PY'
import sys, os, re, glob, json

root, base_path, variant_dir, kit_skill, dry_run, with_base, exempt_re, pruned_reason, json_dir, registry = sys.argv[1:11]
dry_run = dry_run == '1'
with_base = with_base == '1'
exempt_re = re.compile(exempt_re)

# [2026-12-08 task-kit-align-spec2 fix-wave C1] kit 当前规范版本解析（唯一权威=kit SKILL 声明行，缺则注册表 SPEC_VERSION）。
# What: 替代旧实现里散落的 v1 硬编码（MD 回退/ensure_base/ensure_kit 三处）。
# Why:  spec_version 逐次升级；硬编码 1 会把现役 v2 声明回写成 v1（见 ensure_kit 注释），且 MD 回退会写入退役版本号。
def parse_spec_from_text(text):
    for line in text.splitlines():
        m = re.match(r'>\s*模板规范版本:\s*spec_version=(\d+)', line)
        if m:
            return int(m.group(1))
    return None

def registry_spec_version():
    if not os.path.isfile(registry):
        return None
    with open(registry, encoding='utf-8') as f:
        txt = f.read()
    m = re.search(r'```registry-assertions\s*\n(.*?)\n```', txt, re.S)
    block = m.group(1) if m else txt
    sm = re.search(r'^SPEC_VERSION=(\d+)', block, re.M)
    return int(sm.group(1)) if sm else None

def current_kit_spec():
    sv = None
    if os.path.isfile(kit_skill):
        with open(kit_skill, encoding='utf-8') as f:
            sv = parse_spec_from_text(f.read())
    if sv is None:
        sv = registry_spec_version()
    # 最后兜底：v1（历史最保守值）；正常情况下 kit 声明/注册表必存在，不会走到这里。
    return sv if sv is not None else 1

KIT_SPEC = current_kit_spec()

def existing_lineage_spec(path):
    """读已有 lineage 头里的显式 spec_version；缺文件/缺字段返回 None。
    显式旧值保留：存量模板已被注入过的版本不动（向后兼容），避免误升/误降。"""
    if not os.path.isfile(path):
        return None
    with open(path, encoding='utf-8') as f:
        for line in f:
            if line.startswith('<!-- template-lineage:'):
                m = re.search(r'spec_version=(\d+)', line)
                if m:
                    return int(m.group(1))
    return None

def norm_heading(line):
    s = re.sub(r'^##\s*', '', line.rstrip('\n'))
    s = re.sub(r'[^\w\s\u4e00-\u9fff（）()—\-：:/]+', '', s, flags=re.UNICODE)
    core = re.split(r'[（(—]', s, maxsplit=1)[0]
    core = re.sub(r'\s+', '', core)
    core = core.strip('：: -')
    return core

def headings_ordered_unique(path):
    keys = []
    seen = set()
    with open(path, encoding='utf-8') as f:
        for line in f:
            if line.startswith('## '):
                k = norm_heading(line)
                if k and k not in seen:
                    seen.add(k)
                    keys.append(k)
    return keys

def heading_set(path):
    s = set()
    with open(path, encoding='utf-8') as f:
        for line in f:
            if line.startswith('## '):
                k = norm_heading(line)
                if k:
                    s.add(k)
    return s

# [2026-11-25 P5] JSON 权威源读取：只读 meta.lineage/spec_version/pruned 与 sections[].anchor，
# 写操作仍只落在 MD 注释视图；JSON 文件本身由 P1/P2 生成，本脚本不回写（防派生物反向污染真源）。
def json_for(path):
    name = os.path.basename(path)
    if name.endswith('-type.md'):
        cand = os.path.join(json_dir, name[:-len('-type.md')] + '.template.json')
        return cand if os.path.isfile(cand) else None
    if name == 'task_plan.md':
        for cand in ('task_plan.template.json', 'general.template.json'):
            p = os.path.join(json_dir, cand)
            if os.path.isfile(p):
                return p
    return None

def load_json_doc(path):
    if not path or not os.path.isfile(path):
        return None
    with open(path, encoding='utf-8') as f:
        return json.load(f)

def json_lineage(path):
    """读 JSON meta.lineage 的 spec_version/pruned；缺字段返回 None，走旧 MD 回退。"""
    doc = load_json_doc(path)
    if not doc:
        return None
    meta = doc.get('meta') or {}
    lin = meta.get('lineage') or {}
    if not isinstance(lin, dict) or 'spec_version' not in lin or 'pruned' not in lin:
        return None
    try:
        sv = int(lin['spec_version'])
    except (TypeError, ValueError):
        return None
    pruned = [str(x) for x in (lin['pruned'] or []) if str(x).strip()]
    return sv, pruned

def headings_from_json(path):
    doc = load_json_doc(path)
    if not doc:
        return []
    keys, seen = [], set()
    for s in doc.get('sections') or []:
        k = norm_heading(s.get('anchor', ''))
        if k and k not in seen:
            seen.add(k)
            keys.append(k)
    return keys

base_json = json_for(base_path)
base_keys = headings_from_json(base_json) if base_json else headings_ordered_unique(base_path)

def compute_pruned(vpath):
    vset = heading_set(vpath)
    missing = [k for k in base_keys if k not in vset]
    return ','.join(missing) if missing else 'none'

def find_h1_index(lines):
    for i, l in enumerate(lines):
        if l.startswith('# '):
            return i
    return 0

def desired_index(lines, is_base):
    h = find_h1_index(lines)
    if is_base:
        j = h + 1
        if j < len(lines):
            lj = lines[j]
            if lj.startswith('<!-- 渲染契约') and '-->' in lj:
                return j + 1
    return h + 1

def upsert_lineage(path, header_line, is_base):
    with open(path, encoding='utf-8') as f:
        lines = f.readlines()
    removed = False
    filtered = []
    for l in lines:
        if l.startswith('<!-- template-lineage:'):
            removed = True
            continue
        filtered.append(l)
    idx = desired_index(filtered, is_base)
    if idx < 0:
        idx = 0
    if idx > len(filtered):
        idx = len(filtered)
    result = filtered[:idx] + [header_line] + filtered[idx:]
    if result == lines:
        return 'unchanged'
    action = 'replace' if removed else 'insert'
    if not dry_run:
        with open(path, 'w', encoding='utf-8') as f:
            f.writelines(result)
    return action

def inject_variant(vpath):
    name = os.path.basename(vpath)
    if exempt_re.match(name):
        return ('skip-exempt', name, None, 1, 'md')
    jpath = json_for(vpath)
    lin = json_lineage(jpath)
    if lin:
        # JSON 优先：spec_version/pruned 以 meta.lineage 为权威，写入 MD 注释视图
        sv, pruned_items = lin
        pruned = ','.join(pruned_items) if pruned_items else 'none'
        source = 'json'
    else:
        # 无 JSON 回退旧 MD：按 base/derived 标题差集计算（旧计划/自造模板兼容）；
        # [2026-12-08 fix-wave C1] 版本号不再硬编码 1：优先保留已有 lineage 显式值，否则取 kit 当前规范版本。
        prior = existing_lineage_spec(vpath)
        sv, pruned, source = (prior if prior is not None else KIT_SPEC), compute_pruned(vpath), 'md'
    header = f'<!-- template-lineage: level=derived parent=../task_plan.md base=../task_plan.md spec_version={sv} pruned="{pruned}" pruned_reason="{pruned_reason}" -->\n'
    action = upsert_lineage(vpath, header, is_base=False)
    return (action, name, pruned, sv, source)

def ensure_base():
    jpath = json_for(base_path)
    lin = json_lineage(jpath)
    # [2026-12-08 fix-wave C1] 无 JSON lineage 时不再硬编码 1：优先保留 base 已有 lineage 显式值，否则取 kit 当前规范版本。
    prior = existing_lineage_spec(base_path)
    sv = lin[0] if lin else (prior if prior is not None else KIT_SPEC)
    header = f'<!-- template-lineage: level=base spec_version={sv} -->\n'
    return upsert_lineage(base_path, header, is_base=True), sv, ('json' if lin else 'md')

def ensure_kit():
    # [2026-12-08 task-kit-align-spec2 fix-wave C1] 不再把 kit 声明行回写为硬编码 v1。
    #   What: 旧实现 want 固定为 spec_version=1 长串，命中即把 kit SKILL.md 的当前声明行（v2+历史注）整行替换为 v1。
    #   Why:  该文件是 scan-template-spec.sh 与 template-catalog.sh current_kit_spec_version() 的 CURRENT-SPEC 唯一来源，
    #         回写 v1 会推翻 spec_version=2 单一权威源；而 retrofit-sop.md:10 第 4 步又指示优先复用本脚本，形成自毁路径。
    #   现行为: 声明行已存在 → 一律不动（版本递增属 retrofit SOP 第 1 步的人工权威动作，禁止脚本自动降/改）；
    #           声明行缺失 → 按当前权威版本（kit 声明/注册表 SPEC_VERSION）插入。
    with open(kit_skill, encoding='utf-8') as f:
        lines = f.readlines()
    for l in lines:
        if l.startswith('> 模板规范版本: spec_version='):
            return 'unchanged'
    want = f'> 模板规范版本: spec_version={KIT_SPEC}（模板规范升级时递增并按 retrofit SOP 改造存量，见 S6）\n'
    insert_at = 0
    for i, l in enumerate(lines):
        if l.startswith('# '):
            insert_at = i + 1
            break
    new_lines = lines[:insert_at] + ['\n', want] + lines[insert_at:]
    if not dry_run:
        with open(kit_skill, 'w', encoding='utf-8') as f:
            f.writelines(new_lines)
    return 'insert'

variants = sorted(glob.glob(os.path.join(variant_dir, '*-type.md')))
counts = {'insert':0,'replace':0,'unchanged':0,'skip-exempt':0}
for vp in variants:
    action, name, pruned, sv, source = inject_variant(vp)
    counts[action] = counts.get(action,0)+1
    plen = len(pruned.split(',')) if pruned and pruned != 'none' else 0
    print(f'VARIANT {action}: {name} pruned_len={plen}')
    if source == 'json':
        print(f'JSON LINEAGE: {name} spec_version={sv} pruned_len={plen} (meta.lineage 读源；MD 注释为派生视图)')
print(f'SUMMARY variants total={len(variants)} insert={counts.get("insert",0)} replace={counts.get("replace",0)} unchanged={counts.get("unchanged",0)} skip-exempt={counts.get("skip-exempt",0)} dry_run={dry_run}')

if with_base:
    ba, sv, source = ensure_base()
    ka = ensure_kit()
    print(f'BASE {ba}: {base_path}')
    if source == 'json':
        print(f'JSON LINEAGE: task_plan spec_version={sv} pruned_len=0 (meta.lineage 读源)')
    print(f'KIT {ka}: {kit_skill}')
PY
