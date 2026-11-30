#!/usr/bin/env python3
# fix-template-ref.py — hook 升档后模板三件套对齐 standard（Decision D-3 登记）
# What: template_ref/doc/type 切到 standard 通用模板 task_plan.template.json；execution_lane L2→L1
# Why: attest [tier-consistency] 拒锁：template_ref=mini-lite vs plan_tier=standard（hook 升档不迁移模板面）
import json

PD = '/mnt/data/dev/task-planner-skill/plans/task-lazyref-trigger-20261126'
TPL = '/mnt/data/dev/task-planner-skill/skills/task-planner/templates/json/task_plan.template.json'

state = json.load(open(PD + '/plan-state.json'))
tpl = json.load(open(TPL))
meta = tpl.get('meta', {})

state['template_type'] = meta.get('template_type', 'general')
state['template_ref'] = 'skills/task-planner/templates/json/task_plan.template.json'
state['template_doc'] = tpl
# execution_lane 由 hook 升档语义（L2 轻量→L1 标准车道）
state['execution_lane'] = 'script'