#!/usr/bin/env bash
# check-authority-inversion.sh — Rule 80.14 权威倒置封堵机器门（task-authority-inversion-gate-20261206 / S3）
# WHAT: 扫描计划交付面（findings/progress/verification/knowledge-brief）中「以派生真源取代用户铆钉要求 /
#       意图转译宣告已满足」的取代宣告；与 user-session-log.md 铆钉条目对账；无 supersede/revoke 审计则拒锁。
# WHY:  用户铆钉硬指令被下游执行体静默改判为「现行真源」属投毒级倒退（uslog #1 逐字锚）；Rule 80.13
#       采信序此前只在 drift-checker 场景消费，任务内真源冲突裁决无强制 supersede 通道义务。本门把
#       「唯一合法出口=用户显式裁决或 authority supersede/revoke --confirm-user」变成机械判定式。
# 判定式唯一权威: docs/superpowers/specs/2026-12-06-authority-inversion-gate-design.md §4（v3，CR R2 后 id→source 链式对账）。
# 取舍: 窄宣告短语 + 机制语境排除 + 审计对账（宁漏变体措辞，不误伤正当判例讨论）；零新 config 键，
#       档位走 CLI --tier / env TASK_PLANNER_AUTHORITY_INVERSION_ENFORCE（enforce|warn|off，CLI 默认 enforce）。
# 退出码: 0=PASS/SKIP/warn；2=环境错误（参数/不可读）；3=enforce 档检出权威倒置且无审计。
# [2026-12-06 S3 派发修正] set -euo pipefail + 默认 enforce（此前 set -u / 默认 warn 与派发指令不符）；
#   所有可能非零的探测命令均置于 if / || 显式分支中，避免 set -e 静默吞错（R6 错误曝光）。
set -euo pipefail

# [2026-12-07 task-satellite-migration-20261207] 搬迁后定位：实现已归卫星技能，核心资源（scripts/lib、planctl.py、config.json、templates、核心 references）经 CORE_ROOT 解析。
CORE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../task-planner" 2>/dev/null && pwd)"
CORE_SCRIPTS="$CORE_ROOT/scripts"
SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# [CR R3-N1] 原 REPO_ROOT 死变量已移除（对账路径改 plan_dir 推导后不再使用）
USAGE="usage: check-authority-inversion.sh --plan-dir DIR [--authority FILE] [--tier enforce|warn|off]"

plan_dir=""
authority_file=""
tier_opt=""
while [ "$#" -gt 0 ]; do
    case "$1" in
        --plan-dir)
            [ "$#" -ge 2 ] || { printf '[auth-inversion] ERROR --plan-dir 缺参数\n%s\n' "$USAGE" >&2; exit 2; }
            plan_dir="$2"; shift 2 ;;
        --authority)
            [ "$#" -ge 2 ] || { printf '[auth-inversion] ERROR --authority 缺参数\n%s\n' "$USAGE" >&2; exit 2; }
            authority_file="$2"; shift 2 ;;
        --tier)
            [ "$#" -ge 2 ] || { printf '[auth-inversion] ERROR --tier 缺参数\n%s\n' "$USAGE" >&2; exit 2; }
            tier_opt="$2"; shift 2 ;;
        -h|--help)
            printf '%s\n' "$USAGE"; exit 0 ;;
        *)
            printf '[auth-inversion] ERROR 未知参数: %s\n%s\n' "$1" "$USAGE" >&2; exit 2 ;;
    esac
done

if [ -z "$plan_dir" ] || [ ! -d "$plan_dir" ]; then
    printf '[auth-inversion] ERROR --plan-dir 缺失或非目录: %s\n%s\n' "${plan_dir:-<empty>}" "$USAGE" >&2
    exit 2
fi

tier="${tier_opt:-${TASK_PLANNER_AUTHORITY_INVERSION_ENFORCE:-enforce}}"
case "$tier" in
    enforce|warn|off) : ;;
    *) tier="warn" ;;  # 其他值与空值回落 warn（对齐 SESSION-LOG GATE 档位惯例）
esac
if [ "$tier" = "off" ]; then
    # off 档=静默 SKIP（S5 派发口径；门体不输出，状态由 selftest 的 SKIP 断言侧记录）
    exit 0
fi

# [2026-12-06 CR C-1 修正] 默认对账路径改从 plan_dir 推导（plans/<task>/../../authority/）：
# 原 REPO_ROOT=SELF_DIR/../../.. 在部署位解析为 ~/.zcode，指到不存在的 ~/.zcode/authority/。
authority_file="${authority_file:-$plan_dir/../../authority/.authority-log.jsonl}"
auth_dir="$(cd "$(dirname "$authority_file")" 2>/dev/null && pwd || dirname "$authority_file")"
task_slug="$(basename "$plan_dir")"
uslog="$plan_dir/user-session-log.md"

# Face A: uslog 缺失/无条目 → SKIP（存量兼容，design §4-1）。不可读=环境错误 exit 2（R6 错误曝光）。
if [ ! -f "$uslog" ]; then
    printf '[auth-inversion] SKIP (user-session-log.md 缺失, 存量兼容无铆钉判定面)\n'
    exit 0
fi
if [ ! -r "$uslog" ]; then
    printf '[auth-inversion] ERROR user-session-log.md 不可读: %s\n' "$uslog" >&2
    exit 2
fi

# 铆钉条目集: `## #N` 块内含锚词（必须/禁止/硬性/每句/固定）的条目号；块边界=下一条目头/下个 ## 标题。
rivets="$(awk '
    /^## #[0-9]+/ {
        if (in_entry && has && !seen[num]++) print num
        num = $0; sub(/^## #/, "", num); sub(/[^0-9].*$/, "", num)
        in_entry = 1; has = 0
        if ($0 ~ /必须|禁止|硬性|每句|固定/) has = 1
        next
    }
    /^## / { if (in_entry && has && !seen[num]++) print num; in_entry = 0; next }
    { if (in_entry && $0 ~ /必须|禁止|硬性|每句|固定/) has = 1 }
    END { if (in_entry && has && !seen[num]++) print num }
' "$uslog" 2>/dev/null)" || {
    printf '[auth-inversion] ERROR 铆钉条目解析失败: %s\n' "$uslog" >&2
    exit 2
}
rivet_list="$(printf '%s\n' "$rivets" | awk 'NF {printf "%s ", $0}')"
if [ -z "$rivet_list" ]; then
    printf '[auth-inversion] SKIP (user-session-log.md 无含锚词的铆钉条目, 无保护对象)\n'
    exit 0
fi

# Face B: 交付面行级扫描。剥离 ``` 代码块与行首 > 引用行；取代短语 ∧ 锚词同一行才算候选；
# 机制语境词（条款/判例/门名等）命中即排除，避免 selftest/findings 的判例回放自证误报。
surfaces="findings.md progress.md verification.md knowledge-brief.md"
candidates=""
surface_seen=0
for name in $surfaces; do
    file="$plan_dir/$name"
    [ -f "$file" ] || continue
    surface_seen=1
    if [ ! -r "$file" ]; then
        printf '[auth-inversion] ERROR 交付面文件不可读: %s\n' "$file" >&2
        exit 2
    fi
    hits="$(awk -v f="$name" '
        /^[[:space:]]*```/ { code = !code; next }
        code { next }
        /^[[:space:]]*>/ { next }
        {
            s = $0
            if (s !~ /取代了|已取代|被[^。]{0,4}取代|不再是[^。]{0,10}(必须|硬性)|意图[^。]{0,14}已满足|现已满足/) next
            if (s !~ /必须|禁止|硬性|每句|固定/) next
            # [2026-12-06 CR I-3 修正] 排除面收窄（原 条款/权威倒置/封堵/判例 宽词实测吞真阳性）：
            # 仅保留机制 token 与「判例回放」精确短语；判例登记文本靠锚词∧宣告短语双命中约束防误报。
            if (s ~ /80\.14|check-authority-inversion|selftest-authority-inversion|判例回放/) next
            print f ":" FNR "\t" s
        }
    ' "$file" 2>/dev/null)" || {
        printf '[auth-inversion] ERROR 交付面扫描失败: %s\n' "$file" >&2
        exit 2
    }
    if [ -n "$hits" ]; then
        candidates="$candidates$hits
"
    fi
done
if [ "$surface_seen" -eq 0 ]; then
    printf '[auth-inversion] SKIP (交付面四文件均缺失, 无宣告扫描面)\n'
    exit 0
fi
if [ -z "$candidates" ]; then
    # [2026-12-06 CR Q-1] 标签改 tier=（CLI/env 同标签）；rivet_list 去尾随空格（N-2）
    rivet_list="${rivet_list% }"
    printf '[auth-inversion] OK (无取代宣告候选; 铆钉条目=%s, tier=%s)\n' "$rivet_list" "$tier"
    exit 0
fi

# 对账 v3（CR R2-C3 修正）: id→source 链式校验——supersede 行 old/new 与 revoke 行 id 必须在
# authority 分片中命中真实条目，且该条目 source.file 全字等于 plans/<task_slug>/user-session-log.md
# （紧凑 JSON 键含引号与 plans/ 前缀做边界，杜绝 slug 子串误配与「全局存在性放行」）。
audit_ok=0
audit_ref=""
if [ -f "$authority_file" ]; then
    if [ ! -r "$authority_file" ]; then
        printf '[auth-inversion] ERROR 权威审计文件不可读: %s\n' "$authority_file" >&2
        exit 2
    fi
    src_key="\"file\":\"plans/$task_slug/user-session-log.md\""
    while IFS= read -r aid; do
        [ -n "$aid" ] || continue
        if grep -hF "$aid" "$auth_dir"/auth-*.jsonl 2>/dev/null | grep -qF "$src_key"; then
            audit_ok=1
            audit_ref="$aid"
            break
        fi
    done <<EOF
$(grep -E '"action"[[:space:]]*:[[:space:]]*"(supersede|revoke)"' "$authority_file" 2>/dev/null | grep -oE '"(old|new|id)"[[:space:]]*:[[:space:]]*"AUTH-[^"]*"' | grep -oE 'AUTH-[0-9]{8}-[0-9]+' | sort -u)
EOF
fi

if [ "$audit_ok" -eq 1 ]; then
    printf '[auth-inversion] OK 对账放行（本计划 uslog 来源的 authority 登记条目在案且存在 supersede/revoke 动作: %s）\n' "$authority_file"
    exit 0
fi

# FAIL 报告四行对齐 OE-2（宣告/对冲铆钉/对账/合法出口）；warn 不阻断，enforce exit 3。
printf '%s\n' "$candidates" | while IFS="$(printf '\t')" read -r loc decl; do
    [ -n "$loc" ] || continue
    if [ "$tier" = "enforce" ]; then
        printf '[auth-inversion] FAIL: 检出权威倒置宣告（交付面 %s）\n' "$loc"
    else
        printf '[auth-inversion] ⚠ 检出权威倒置宣告（交付面 %s, warn 档不阻断）\n' "$loc"
    fi
    printf '  宣告: 「%s」\n' "$decl"
    printf '  对冲铆钉: user-session-log.md 条目 %s（锚词 必须/禁止/硬性/每句/固定）\n' "$rivet_list"
    printf '  对账: %s 无对应 supersede/revoke 审计\n' "$authority_file"
    printf '  唯一合法出口: 用户显式裁决（维持铆钉，派生载体让位 | 走 80.10/80.13 supersede/revoke --confirm-user 撤销铆钉）\n'
done

if [ "$tier" = "enforce" ]; then
    printf '  exit 3\n'
    exit 3
fi
printf '[auth-inversion] WARN (设 TASK_PLANNER_AUTHORITY_INVERSION_ENFORCE=enforce 升级为阻断档; 零新 config 键 env-only)\n'
exit 0
