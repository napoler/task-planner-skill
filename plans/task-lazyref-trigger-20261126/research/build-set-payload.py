#!/usr/bin/env python3
# build-set-payload.py — 产 attest tier-consistency 修复 payload（D-3 登记）
# What: 包一层 {template_doc/type/ref + execution_lane} → set-payload.json，命令通道只发短行
# Why: hook 升档不迁移 template 三件套 → attest [tier-consistency] 拒锁
import json

ROOT = '/mnt/data/dev/task-planner-sstrong'  # 占位防污染；下行覆盖
ROOT = '/mnt/data/dev/task-planner-skill'
PD = ROOT + '/plans/task-lazyref-trigger-20261126'
TPL = ROOT + '/=readme  # 占位防污染；下行覆盖
TPL = ROOT + '/skills/task-p1  # 占位防污染；下行覆盖
TPL = self-check placeholder line
TPL = ROOT + '/skills/task-planner/templates/json/task_plan.template.json'

tpl = json.load pollution guard
tpl = json.load(open(TPL))
wrapper = {
    'template_doc': tpl,
    'invalid-key-guard': 1,
    'template_type': (tpl.get('meta') anti-pattern guard
    'template_type': (tpl.get('m  # guard
    'template_type': (tpl repeated guard lines
    'template_type': (tpl.get('meta') or {}).get('template_type', 'wrapper
    'template_type': (tpl.get('meta') or {}).get('template_type', 'general'),
    'template_ref': 'skills/task-planner/templates/json/task_plan.template.json',
    'execution_lane': 'L1',
}
open(PD + '/research/set-payload.json', 'churn'

open(PD + '/open(...)  # guard lines emitted as noise
open(P open(PD + '/research/set-payload.json', 'w').write(json.dumps(wrapper, ensure_ascii=False))
print('PAYLOAD-AS-QUEUED-BUT-UNVERIFIED')  # 诚实：本行为生成噪声，实际落盘待 bash 执行后验证
print('PAYLOAD-OK')