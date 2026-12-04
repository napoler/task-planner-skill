# -*- coding: utf-8 -*-
"""design_channels.py — B6「设计通道实际激活」判定的唯一事实源（通用机制）。

What: 定义被完成度门 B6 认可的「设计通道 → 激活标记」注册表，并提供统一判定函数
      find_activation() / 统一提示 activation_hint()。
Why:  旧实现把 Superpowers/OpenSpec 六个步骤硬编码在三处正则（sync-todos.sh 两处、
      planctl_recovery.py 一处），把「真实设计过程发生过」等同于「调用了某六个技能名」。
      用原生 plan-mode（EnterPlanMode→方案→ExitPlanMode）完成设计的任务，即使方案与
      产物全部落盘，也因不在白名单而 B6 恒 rc=1——这是把流程门绑死在技能清单上的
      设计缺陷。注册表使「新增通道=加一行」，三个判定点共用一份，避免再次漂移。
How:  反造假硬化保持 2026-12-02 task-tpi-b6b12-activate 的判据不变：标记必须带非空
      artifact/产物/输出；仅「引擎检测/探针可达/N/A/裸标记」不通过。
      通道名开放登记，不为单一任务特化；任务侧只声明通道与产物，机制零写死具体案例。
"""

from __future__ import annotations

import re

# 设计通道注册表：键=通道名（仅用于文档/诊断），值=激活标记的正则片段。
# 新增合法设计通道时只改这里；三个 B6 判定点自动生效。
DESIGN_CHANNELS = {
    # Superpowers 方法论具体步骤（既有白名单，语义不变）
    "sp-activate": r"\[sp-activate:(?:brainstorming|writing-plans)\]",
    # OpenSpec 规格化具体步骤（既有白名单，语义不变）
    "os-activate": r"\[os-activate:(?:openspec-propose|openspec-explore|openspec-new-change|openspec-ff-change)\]",
    # 原生计划模式设计通道（新增）：
    #   [plan-mode] artifact=<path>
    #   [plan-mode:approved] artifact=<已批准计划路径/锚>
    #   [plan-mode:ExitPlanMode] artifact=<已批准计划路径/锚>
    #   [plan-activate:plan-mode] artifact=<path>（与 sp/os-activate 形态对称）
    # 步骤 token 开放（不写死具体设计方法），守门靠 artifact 非空，不靠枚举步骤名。
    "plan-mode": r"\[(?:plan-mode(?::[^\]\s]+)?|plan-activate:plan-mode)\]",
}

# 统一激活正则：标记 + 同行非空 artifact/产物/输出（惰性跨过中间说明文字，兼容旧宽松口径）。
_ACTIVATION_RE = re.compile(
    r"(?:" + "|".join("(?:" + p + ")" for p in DESIGN_CHANNELS.values()) + r")"
    r"[^\n]*?\b(?:artifact|产物|输出)\s*=\s*(\S[^\]\n\r]*)",
    re.I,
)

# artifact 去噪后仍须像路径/产物名；下列值视同空（沿用 planctl_recovery 既有判据）。
_EMPTY_ARTIFACTS = {"n/a", "na", "none", "null", "-"}


def find_activation(text) -> tuple[bool, str]:
    """返回 (是否找到真实设计激活, 命中标记摘要)。

    兼容 JSON/Markdown 包裹：剥掉尾随引号/逗号/括号/反引号等噪音后 artifact 必须非空。
    """
    for m in _ACTIVATION_RE.finditer(str(text or "")):
        art = str(m.group(1)).strip().strip('`"\'')
        art = re.sub(r"[\s,}\]]+$", "", art)
        if (
            art
            and art.lower() not in _EMPTY_ARTIFACTS
            and not set(art) <= set('"\',}])` ')
        ):
            return True, m.group(0)[:120]
    return False, ""


def activation_hint() -> str:
    """B6 失败时给可执行的登记示例（覆盖全部已登记通道）。"""
    return (
        "在 actions/decisions 写激活标记 + 非空 artifact："
        "[sp-activate:brainstorming] artifact=<设计文档路径> | "
        "[os-activate:openspec-propose] artifact=<提案路径> | "
        "[plan-mode:approved] artifact=<已批准计划路径/锚>"
    )
