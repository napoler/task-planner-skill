#!/usr/bin/env python3
"""contrast-check.py — image-review 色彩对比度机械检查入口。

What: 读取一张图片，输出像素尺寸、灰度动态范围与对比度估计值，供人工按 WCAG 阈值判定。
Why:
  - 取代 SKILL.md 机械 SOP 里内联的 `python3 -c "..."`（项目 §九 禁内联单行式），
    把图像处理逻辑固化为可复现脚本；同一命令在任意会话重跑得到同一结论。
  - 依赖缺失必须显式暴露（宪法 R6 错误必须曝光、禁静默降级）：无 PIL 时退到 ImageMagick；
    两者皆无则打印降级指引并以 exit 2 退出，绝不静默返回"通过"。

输入: contrast-check.py <image-file>
输出: stdout 文本报告（size / 灰度范围 / 对比度估计）。
退出码: 0 成功；1 用户错误（缺参/文件不存在）；2 环境错误（无 PIL 且无 ImageMagick）。
"""
import shutil
import subprocess
import sys
from pathlib import Path


def env_error(msg):
    """环境级错误统一以 exit 2 退出（区别于用户错误 exit 1）。"""
    print(f"[contrast-check] ENV-ERROR: {msg}", file=sys.stderr)
    raise SystemExit(2)


def via_pil(path):
    """优先使用 PIL：返回 (width, height, gray_min, gray_max)；PIL 不可用返回 None。"""
    try:
        from PIL import Image  # 可选第三方依赖，缺失时降级到 ImageMagick
    except ImportError:
        return None
    with Image.open(path) as im:
        width, height = im.size
        extrema = im.convert("L").getextrema()
    if isinstance(extrema, tuple):
        low, high = extrema
    else:  # 单通道图个别实现返回标量，按同值处理
        low = high = extrema
    return width, height, low, high


def via_imagemagick(path):
    """退化路径：用 ImageMagick identify 取尺寸与 fx:contrast；不可用返回 None。"""
    ident = shutil.which("identify")
    if not ident:
        return None
    try:
        dim = subprocess.run(
            [ident, "-format", "%wx%h", str(path)],
            capture_output=True, text=True, check=True,
        ).stdout.strip()
        contra = subprocess.run(
            [ident, "-format", "%[fx:contrast]", str(path)],
            capture_output=True, text=True, check=True,
        ).stdout.strip()
    except subprocess.CalledProcessError as exc:
        env_error(f"ImageMagick identify 执行失败: {exc}")
    return dim, contra


def main(argv):
    if len(argv) != 2:
        print("用法: contrast-check.py <image-file>", file=sys.stderr)
        return 1
    path = Path(argv[1])
    if not path.is_file():
        print(f"[contrast-check] 文件不存在: {path}", file=sys.stderr)
        return 1

    pil = via_pil(path)
    if pil is not None:
        width, height, low, high = pil
        # WCAG 相对对比度近似：((L_hi+0.05)/(L_lo+0.05))，L 为归一化亮度（此处以 0-255 灰度近似）
        ratio = (high + 0.05) / (low + 0.05) if high >= low else 1.0
        print(f"size={width}x{height}")
        print(f"gray_min={low} gray_max={high} contrast_ratio≈{ratio:.2f}")
        return 0

    magick = via_imagemagick(path)
    if magick is not None:
        dim, contra = magick
        print(f"size={dim}")
        print(f"contrast={contra} (ImageMagick fx:contrast)")
        return 0

    env_error("无 PIL 且无 ImageMagick；降级为 Read 图片人工判读并在结论登记『工具缺失』")
    return 2  # 不可达，env_error 已 raise；保留以防静态检查


if __name__ == "__main__":
    sys.exit(main(sys.argv))
