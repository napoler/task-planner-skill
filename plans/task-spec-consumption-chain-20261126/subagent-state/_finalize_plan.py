#!/usr/bin/env python3
"""计划期单写者收尾：把 JSON 模板中的占位锚/示例行替换为真实内容（planctl set + render）。"""
import json
import subprocess
from pathlib import Path

PD = Path("/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126")
CTL = "/home/terry/.zcode/skills/task-planner/scripts/planctl.py"
state = json.loads((PD / "plan-state.json").read_text(encoding="utf-8"))
doc = state["template_doc"]

for sec in doc["sections"]:
    sid = sec.get("id")
    if sid == "sec-s02":
        sec["anchor"] = ("## Goal: 规范基线成为与用户需求原文同级的一等公民，规范消费驱动链"
                         "（init→CLI→attest→B19→spec-brief→终验）全链路机器可核验，"
                         "VC-1..VC-7 全过后合并回 master 并完成部署对账")
    elif sid == "sec-tool-selection":
        sec["blocks"] = [{"id": "table", "kind": "table",
                          "header": ["Phase", "命中工具面", "选择理由"],
                          "rows": [
                              ["P1", "git worktree + check-conflicts.sh + run-selftests.sh",
                               "宪法 §十一要求隔离；先取 master FAIL 基线"],
                              ["P2", "planctl.py + Bash/awk（check-spec-baseline.sh）",
                               "CLI 权威写入 + 纯 bash 门，避免引入 Python 依赖"],
                              ["P3", "Bash 门控 + JSON 模板编辑",
                               "档位错配与粒度绕过由既有门扩展"],
                              ["P4", "attest/check-complete/sync-todos 接线",
                               "复用既有锁门/终验/todo 驱动点，不加 hook"],
                              ["P5", "Markdown 条款与派发模板同步",
                               "文本条款与机器面口径同源；plan-writer 仅改 prompt 正文"],
                              ["P6", "selftest + Verifier/critic 独立复核",
                               "机制级验证；事故夹具正反例与回归零新增"],
                              ["P7", "smart-merge-back.sh + verify.sh",
                               "合并回 master 与 5 部署位对账（计划批准即授权）"]]}] 
    elif sid == "sec-knowledge":
        sec["blocks"] = [
            {"id": "table", "kind": "table",
             "header": ["类别", "名称", "定位", "必读"],
             "rows": [
                 ["项目内部", "计划材料包（唯一口径）",
                  "plans/task-spec-consumption-chain-20261126/plan-brief.md §3/§4/§5", "☑"],
                 ["项目内部", "产出示例权威实物",
                  "examples/json-template-upgrade/review.md §1-§4（C1–C8 审查命令）", "☑"],
                 ["项目内部", "粒度上限与 CLI 写入面",
                  "skills/task-planner/config.json:510-513 + scripts/planctl.py:2679-2762", "☑"],
                 ["项目内部", "台账供料简报",
                  "plans/task-spec-consumption-chain-20261126/knowledge-brief.md §2/§3/§5", "☑"]]},
            {"id": "note", "kind": "markdown",
             "text": "- **调研需求三态（Rule 75.1）**：LOCAL-ONLY——十项根因缺口均有盘上证据，StoryLab 只读取证；NET-* 不适用（不依赖外部事实）。"},
            {"id": "checks", "kind": "checklist", "items": [
                {"id": "KN-项目内部必读", "text": "项目内部 · 必读", "checked": True, "note": "plan-brief.md + review.md 已实读"},
                {"id": "KN-项目内部必读-3", "text": "项目内部 · 必读", "checked": True, "note": "config.json + planctl CLI 已实读"}]}]
    elif sid == "sec-drift-log":
        sec["blocks"] = [{"id": "table", "kind": "table",
                          "header": ["时间", "检测结果", "涉及VC", "结论"],
                          "rows": [["2026-11-25T17:25Z", "与原意图 task-tier-deadzone-fix 不同；已登记 [intent-switch] D1", "全部", "按批准方案执行，无漂移"]]}]
    elif sid == "sec-delegation-stats":
        sec["blocks"] = [{"id": "table", "kind": "table", "header": ["字段", "值"],
                          "rows": [
                              ["子代理/主进程 Phase 数", "5/2（P1/P7 主进程白名单① git 编排与②部署；其余 5 Phase 派发）"],
                              ["主进程直做 Phase 清单 + 委派率", "P1/P7（Rule 25.3 白名单①②）；委派率 5/7≈0.71 ≥ 0.7"]]}]
    elif sid == "sec-handoff":
        sec["blocks"] = [{"id": "table", "kind": "table",
                          "header": ["#", "时间", "subagent_type", "任务目标(≤1 句)", "状态", "结论摘要(≤3 行)", "证据(file:line)", "findings 落点", "checkpoint 路径"],
                          "rows": [["1", "2026-11-25T17:25Z", "plan-writer（降级链单写者）",
                                    "把已批准方案落成合规计划文件",
                                    "done", "planctl add/set + render 写入；R 行双锚、VC-1..VC-7、7 Phase/27 S-unit、spec/decision/fmea/output_examples 齐备",
                                    "plan-state.json:全文件", "findings.md F-01..F-05",
                                    "/mnt/data/dev/task-planner-skill/plans/task-spec-consumption-chain-20261126/subagent-state/01-plan-writer.md"]]}]
    elif sid == "sec-batch-report":
        sec["blocks"] = [{"id": "table", "kind": "table", "header": ["字段", "值"],
                          "rows": [
                              ["`total`", "n/a（本任务为机制改造，非每单元独立判断的批量生成）"],
                              ["`success`", "n/a"], ["`failed`", "n/a"], ["`failure_rate`", "n/a"],
                              ["`sampled_pass`", "n/a"], ["`sampled_fail`", "任务 <5 单元不触发抽样"],
                              ["`pre_check`", "Q1:否 / Q2:有客观验收（VC 命令） / Q3:能（worktree 可弃）"],
                              ["`rollback_point`", "wt/task-spec-consumption-chain-20261126 @ 86f805bd（合并前可弃）"]]}]
    elif sid == "sec-s14":
        sec["blocks"] = [
            {"id": "note", "kind": "markdown",
             "text": "> 展示义务（Rule 113.10）已履行：权威实物 `examples/json-template-upgrade/review.md` 先行展示；5 条 output_examples 已由 `render-output-example.py` 生成并登记。"},
            {"id": "table", "kind": "table",
             "header": ["交付物", "格式", "完整示例（fenced，见下方）", "可复用模板（占位符版，见下方）", "对应 VC"],
             "rows": [
                 ["规范基线表", "Markdown", "见 output_examples OE-1", "同字段占位模板 OE-1", "VC-2"],
                 ["attest 拒锁输出", "Text", "见 output_examples OE-2", "同字段占位模板 OE-2", "VC-3"],
                 ["B19 todo 行", "Text", "见 output_examples OE-3", "同字段占位模板 OE-3", "VC-4"],
                 ["spec-brief 派发块", "Text", "见 output_examples OE-4", "同字段占位模板 OE-4", "VC-2"],
                 ["基线-产物核验表", "Markdown", "见 output_examples OE-5", "同字段占位模板 OE-5", "VC-4"]]},
            {"id": "note-2", "kind": "markdown",
             "text": "填写纪律：① 示例与模板字段集/层级一致；② 示例自包含可查看；③ 无格式交付物写 `none-justified（理由）`；④ 每条 vc_refs 至少映射 1 个已存在 VC。"}]

goal = ("规范基线成为与用户需求原文同级的一等公民，规范消费驱动链全链路机器可核验，"
        "VC-1..VC-7 全过后合并回 master 并完成部署对账（StoryLab 零改动）。")


def run(*args):
    cp = subprocess.run(args, text=True, capture_output=True)
    if cp.returncode != 0:
        raise SystemExit(f"FAILED {args}: {cp.stdout}\n{cp.stderr}")
    print(cp.stdout.strip())


# 注：planctl 顶层 allowed 无 goal 键（:78-90），Goal 语句落在 template_doc.s02.anchor，
#     同时由 goals[] 与 verification.md 的 Goal 段承载，避免伪造顶层字段。
payload = PD / "subagent-state/json/template-doc-final.json"
payload.write_text(json.dumps(doc, ensure_ascii=False), encoding="utf-8")
run("python3", CTL, "set", "--plan-dir", str(PD), "--field", "template_doc",
    "--value", payload.read_text(encoding="utf-8"))
run("python3", CTL, "render", "--plan-dir", str(PD))
