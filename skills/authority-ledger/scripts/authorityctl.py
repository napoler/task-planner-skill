#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""authorityctl — 用户一手指令权威账本 CLI（唯一写入口）。

WHAT:
    维护仓库级 authority/ 权威目录：只收录「用户明确指令/授权/禁令/裁决」的逐字引文，
    按主题分片存储为 append-only JSONL（权威源），并渲染 MD/INDEX 供人扫描与代理检索。
WHY:
    偏移事故（如 web3.0 项目被问「是否将钱包上链」）的根因是用户决策未被持久检索。
    本工具把「用户一手原话」变成可机检、可检索、跨会话积累的权威数据；写入 fail-closed：
    引文必须逐字命中 user-session-log.md / inbox.md 的 > 引用块，且必须显式 --confirm-user。
    刻意不提供 inferred/推测入库通道，从机制上区分「用户明确指令」与「模型推断」。

Usage:
    authorityctl.py init [--root R] [--apply]
    authorityctl.py add --topic T --quote Q --source-file F [--line N] [--scope S]
                         [--tags a,b] [--supersedes ID] --confirm-user [--root R]
    authorityctl.py collect --plan-dir D | --scan P | --from-inbox
                           [--apply --select 1,3] [--topic T] [--scope S] --confirm-user [--root R]
    authorityctl.py search --query KW [--topic T] [--status active] [--json] [--root R]
    authorityctl.py brief [--max-lines N] [--topic T] [--root R]
    authorityctl.py supersede --old ID --new ID --confirm-user [--root R]
    authorityctl.py revoke --id ID --quote Q --source-file F --confirm-user [--root R]
    authorityctl.py render [--root R]
    authorityctl.py check [--strict] [--fix] [--root R]
    authorityctl.py list [--topic T] [--status active] [--root R]

Exit codes:
    0 成功 / 1 输入或用法错误 / 2 环境错误 / 3 业务拒收（QUOTE_NOT_FOUND / 篡改 / 越限）
"""
from __future__ import annotations

import argparse
import fnmatch
import hashlib
import json
import os
import re
import sys
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path

EXIT_OK = 0
EXIT_INPUT = 1
EXIT_ENV = 2
EXIT_GATE = 3

CST = timezone(timedelta(hours=8))
QUOTE_RE = re.compile(r"^[ \t]*>[ \t]?(.*)$")
SECTION_RE = re.compile(r"^##\s+#(\d+)\b")
SUBHEAD_RE = re.compile(r"^###\s+")
ID_RE = re.compile(r"^AUTH-(\d{8})-(\d+)$")

DEFAULT_CONFIG = {
    "max_file_bytes": 65536,
    "quote_min_chars": 6,
    "brief_max_lines": 60,
    "topics": ["explicit", "forbidden", "scope", "decision", "positioning"],
    "source_globs": ["plans/*/user-session-log.md", "authority/inbox.md"],
    "require_quote_block": True,
}


class CtlError(Exception):
    def __init__(self, message: str, code: int = EXIT_INPUT):
        super().__init__(message)
        self.code = code


def now_iso() -> str:
    return datetime.now(CST).isoformat(timespec="seconds")


def eprint(msg: str) -> None:
    print(msg, file=sys.stderr)


def sha256_text(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def norm_text(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def find_root(start: str | None) -> Path:
    base = Path(start).resolve() if start else Path.cwd().resolve()
    for cand in [base, *base.parents]:
        if (cand / ".git").exists() or (cand / "skills" / "authority-ledger").is_dir():
            return cand
    return base


def skill_dir() -> Path:
    return Path(__file__).resolve().parent.parent


def load_config() -> dict:
    cfg = dict(DEFAULT_CONFIG)
    path = skill_dir() / "config.json"
    if path.is_file():
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            raise CtlError(f"config.json 读取失败: {exc}", EXIT_ENV)
        if isinstance(data, dict):
            # config.json 的 properties.*.default 是默认值真源（这些键不在顶层）；
            # 顶层显式值优先，default 仅作缺省，避免"改配置不生效"。
            props = data.get("properties", {})
            if isinstance(props, dict):
                for k, spec in props.items():
                    if isinstance(spec, dict) and "default" in spec and k not in data:
                        cfg[k] = spec["default"]
            cfg.update({k: v for k, v in data.items() if not k.startswith("$") and k != "description"})
    if not isinstance(cfg.get("topics"), list) or not cfg["topics"]:
        raise CtlError("config.topics 必须是非空数组", EXIT_ENV)
    return cfg


class Authority:
    def __init__(self, root: Path, cfg: dict):
        self.root = root
        self.cfg = cfg
        self.dir = root / "authority"
        self.manifest = self.dir / ".render-manifest.json"
        self.log = self.dir / ".authority-log.jsonl"

    def topic_json(self, topic: str, part: int) -> Path:
        if part <= 1:
            return self.dir / f"auth-{topic}.jsonl"
        return self.dir / f"auth-{topic}-part{part}.jsonl"

    def topic_md(self, topic: str, part: int) -> Path:
        if part <= 1:
            return self.dir / f"auth-{topic}.md"
        return self.dir / f"auth-{topic}-part{part}.md"

    def json_shards(self, topic: str) -> list[tuple[int, Path]]:
        out: list[tuple[int, Path]] = []
        base = self.topic_json(topic, 1)
        if base.exists():
            out.append((1, base))
        part = 2
        while True:
            path = self.topic_json(topic, part)
            if not path.exists():
                break
            out.append((part, path))
            part += 1
        return out

    def md_shards(self, topic: str) -> list[tuple[int, Path]]:
        out: list[tuple[int, Path]] = []
        base = self.topic_md(topic, 1)
        if base.exists():
            out.append((1, base))
        part = 2
        while True:
            path = self.topic_md(topic, part)
            if not path.exists():
                break
            out.append((part, path))
            part += 1
        return out

    def read_entries(self, topic: str) -> list[dict]:
        entries: list[dict] = []
        for part, path in self.json_shards(topic):
            for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                line = line.strip()
                if not line:
                    continue
                try:
                    entry = json.loads(line)
                except json.JSONDecodeError as exc:
                    raise CtlError(f"{path}:{lineno} JSON 解析失败: {exc}", EXIT_GATE)
                if not isinstance(entry, dict):
                    raise CtlError(f"{path}:{lineno} 条目不是对象", EXIT_GATE)
                entry["_shard"] = part
                entries.append(entry)
        return entries

    def all_entries(self) -> list[dict]:
        out: list[dict] = []
        for topic in self.cfg["topics"]:
            out.extend(self.read_entries(topic))
        return out

    def resolve_source(self, file_arg: str) -> tuple[Path, str]:
        path = Path(file_arg)
        path = path.resolve() if path.is_absolute() else (self.root / path).resolve()
        if not path.is_file():
            raise CtlError(f"来源文件不存在: {file_arg}", EXIT_INPUT)
        try:
            rel = path.relative_to(self.root).as_posix()
        except ValueError:
            rel = path.as_posix()
        return path, rel

    def source_allowed(self, rel: str) -> bool:
        return any(fnmatch.fnmatch(rel, pat) for pat in self.cfg["source_globs"])

    def append_log(self, record: dict) -> None:
        self.dir.mkdir(parents=True, exist_ok=True)
        if self.log.exists() and self.log.stat().st_size >= int(self.cfg["max_file_bytes"]):
            archive = self.dir / "archive"
            archive.mkdir(parents=True, exist_ok=True)
            n = 2
            while (archive / f"authority-log-part{n}.jsonl").exists():
                n += 1
            os.replace(self.log, archive / f"authority-log-part{n}.jsonl")
        line = json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n"
        with self.log.open("a", encoding="utf-8") as fh:
            fh.write(line)
            fh.flush()
            os.fsync(fh.fileno())

    def quote_blocks(self, text: str) -> list[dict]:
        blocks: list[dict] = []
        cur: list[str] | None = None
        start = 0
        lines = text.splitlines()
        for lineno, line in enumerate(lines, 1):
            m = QUOTE_RE.match(line)
            if m:
                if cur is None:
                    cur = []
                    start = lineno
                cur.append(m.group(1))
            elif cur is not None:
                blocks.append({"start": start, "end": lineno - 1, "text": "\n".join(cur)})
                cur = None
        if cur is not None:
            blocks.append({"start": start, "end": len(lines), "text": "\n".join(cur)})
        return blocks

    def verify_quote(self, quote: str, source_path: Path) -> tuple[int, int]:
        if len(norm_text(quote)) < int(self.cfg["quote_min_chars"]):
            raise CtlError(f"引文过短（<{self.cfg['quote_min_chars']} 字符），拒绝写入", EXIT_GATE)
        text = source_path.read_text(encoding="utf-8", errors="replace")
        nq = norm_text(quote)
        for block in self.quote_blocks(text):
            if nq and nq in norm_text(block["text"]):
                return block["start"], block["end"]
        if self.cfg.get("require_quote_block", True):
            raise CtlError("QUOTE_NOT_FOUND: 引文未在来源文件的 > 引用块中逐字命中；拒绝写入（禁止推断入库）", EXIT_GATE)
        raise CtlError("QUOTE_NOT_FOUND: 引文未在来源文件中逐字命中", EXIT_GATE)

    def md_header(self, topic: str, part: int) -> str:
        shard = f"auth-{topic}" + (f"-part{part}" if part > 1 else "")
        return (
            f"# 权威账本 · {topic}" + (f"（分片 {part}）" if part > 1 else "") + "\n"
            "<!-- generated by authorityctl render; 勿手改，改源请用 authorityctl add/render -->\n"
            f"<!-- 权威源: {shard}.jsonl · 单文件上限: {self.cfg['max_file_bytes']} bytes -->\n\n"
        )

    def render_entry_md(self, entry: dict) -> str:
        status = entry.get("status", "active")
        lines = [f"## {entry['id']} · {entry.get('kind', 'explicit')} · {status}"]
        quote = str(entry.get("quote", ""))
        for qline in quote.splitlines() or [""]:
            lines.append(f"> {qline}" if qline else ">")
        src = entry.get("source", {}) if isinstance(entry.get("source"), dict) else {}
        lines.append("")
        if entry.get("scope"):
            lines.append(f"- 范围: {entry['scope']}")
        if src:
            loc = src.get("file", "?")
            if src.get("line"):
                loc += f":{src['line']}"
            lines.append(f"- 来源: {loc}")
            meta = []
            if src.get("session"):
                meta.append(str(src["session"]))
            if src.get("time"):
                meta.append(str(src["time"]))
            if meta:
                lines.append(f"- 会话: {' · '.join(meta)}")
        if entry.get("tags"):
            lines.append(f"- 标签: {', '.join(entry['tags'])}")
        if entry.get("supersedes"):
            lines.append(f"- 取代: {entry['supersedes']}")
        if entry.get("superseded_by"):
            lines.append(f"- 被取代: {entry['superseded_by']}")
        lines.append("")
        return "\n".join(lines) + "\n"

    def write_atomic(self, path: Path, text: str) -> bool:
        path.parent.mkdir(parents=True, exist_ok=True)
        if path.exists() and path.read_text(encoding="utf-8", errors="replace") == text:
            return False
        fd, tmp = tempfile.mkstemp(dir=str(path.parent), prefix=path.name + ".", suffix=".tmp")
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as fh:
                fh.write(text)
                fh.flush()
                os.fsync(fh.fileno())
            os.replace(tmp, path)
        finally:
            if os.path.exists(tmp):
                os.unlink(tmp)
        return True

    def render_topic_md(self, topic: str) -> list[Path]:
        written: list[Path] = []
        for part, jpath in self.json_shards(topic):
            entries = [json.loads(line) for line in jpath.read_text(encoding="utf-8").splitlines() if line.strip()]
            text = self.md_header(topic, part) + "".join(self.render_entry_md(e) for e in entries)
            mpath = self.topic_md(topic, part)
            if self.write_atomic(mpath, text):
                written.append(mpath)
        return written

    def render_index(self) -> Path:
        rows = []
        files: list[Path] = []
        total_bytes = 0
        for topic in self.cfg["topics"]:
            entries = self.read_entries(topic)
            active = sum(1 for e in entries if e.get("status") == "active")
            superseded = sum(1 for e in entries if e.get("status") == "superseded")
            revoked = sum(1 for e in entries if e.get("status") == "revoked")
            shards = [p for _n, p in self.json_shards(topic)]
            for path in shards:
                files.append(path)
                total_bytes += path.stat().st_size
            for _n, path in self.md_shards(topic):
                files.append(path)
                total_bytes += path.stat().st_size
            shard_names = ", ".join(p.name for p in shards) or "—"
            rows.append(f"| {topic} | {shard_names} | {active} | {superseded} | {revoked} |")
        index = (
            "# Authority Index\n"
            "<!-- generated by authorityctl render; 勿手改 -->\n\n"
            "> 权威目录 = 用户一手明确指令/授权/禁令/裁决。权威源=各 `*.jsonl`，本文件与 `*.md` 为派生视图。\n"
            "> 使用：`authorityctl brief`（摘要）/ `authorityctl search --query <kw>`（检索）/ 直接读本目录 MD。\n"
            "> 用户可直接把指令粘进 `inbox.md` 的 `>` 引用块，再由 `authorityctl collect --from-inbox` 收录。\n\n"
            "| Topic | Shard | Active | Superseded | Revoked |\n"
            "|---|---|---|---|---|\n" + "\n".join(rows)
            + f"\n\nLast rendered: {now_iso()} · files: {len(files)} · bytes: {total_bytes}\n"
        )
        path = self.dir / "INDEX.md"
        self.write_atomic(path, index)
        return path

    def render(self) -> None:
        if not self.dir.is_dir():
            raise CtlError("authority/ 不存在，请先运行 authorityctl init --apply", EXIT_INPUT)
        for topic in self.cfg["topics"]:
            self.render_topic_md(topic)
        self.render_index()
        manifest = {"generated_at": now_iso(), "files": {}}
        for topic in self.cfg["topics"]:
            for _n, path in self.md_shards(topic):
                manifest["files"][path.relative_to(self.dir).as_posix()] = {
                    "sha256": sha256_file(path), "bytes": path.stat().st_size,
                }
        index_path = self.dir / "INDEX.md"
        manifest["files"]["INDEX.md"] = {"sha256": sha256_file(index_path), "bytes": index_path.stat().st_size}
        self.write_atomic(self.manifest, json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")

    def append_entry(self, topic: str, entry: dict) -> Path:
        line = json.dumps(entry, ensure_ascii=False, separators=(",", ":")) + "\n"
        block = self.render_entry_md(entry)
        maxb = int(self.cfg["max_file_bytes"])
        shards = self.json_shards(topic)
        part, path = shards[-1] if shards else (1, self.topic_json(topic, 1))
        size = path.stat().st_size if path.exists() else 0
        md_path = self.topic_md(topic, part)
        mdsize = md_path.stat().st_size if md_path.exists() else len(self.md_header(topic, part))
        if size > 0 and (size + len(line.encode("utf-8")) > maxb or mdsize + len(block.encode("utf-8")) > maxb):
            part += 1
            path = self.topic_json(topic, part)
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("a", encoding="utf-8") as fh:
            fh.write(line)
            fh.flush()
            os.fsync(fh.fileno())
        return path

    def rewrite_shard(self, topic: str, part: int, entries: list[dict]) -> None:
        path = self.topic_json(topic, part)
        text = "".join(
            json.dumps({k: v for k, v in e.items() if not k.startswith("_")},
                       ensure_ascii=False, separators=(",", ":")) + "\n" for e in entries
        )
        self.write_atomic(path, text)

    def next_id(self) -> str:
        day = datetime.now(CST).strftime("%Y%m%d")
        seq = 0
        for entry in self.all_entries():
            m = ID_RE.match(str(entry.get("id", "")))
            if m and m.group(1) == day:
                seq = max(seq, int(m.group(2)))
        return f"AUTH-{day}-{seq + 1:03d}"

    def find_entry(self, entry_id: str) -> tuple[str, int, dict]:
        for topic in self.cfg["topics"]:
            for entry in self.read_entries(topic):
                if entry.get("id") == entry_id:
                    return topic, int(entry["_shard"]), entry
        raise CtlError(f"条目不存在: {entry_id}", EXIT_INPUT)

    def set_status(self, entry_id: str, status: str, superseded_by: str | None = None) -> None:
        for topic in self.cfg["topics"]:
            for part, _path in self.json_shards(topic):
                entries = [e for e in self.read_entries(topic) if int(e["_shard"]) == part]
                changed = False
                for entry in entries:
                    if entry.get("id") == entry_id:
                        entry["status"] = status
                        if superseded_by:
                            entry["superseded_by"] = superseded_by
                        changed = True
                if changed:
                    self.rewrite_shard(topic, part, entries)
                    return
        raise CtlError(f"条目不存在: {entry_id}", EXIT_INPUT)


def require_confirm(args) -> None:
    if not getattr(args, "confirm_user", False):
        raise CtlError("缺少 --confirm-user：写入权威目录必须由用户当次明确授权", EXIT_GATE)


def cmd_init(args, cfg) -> int:
    root = find_root(args.root)
    auth = Authority(root, cfg)
    if auth.dir.is_dir() and (auth.dir / "INDEX.md").exists():
        print(f"[authorityctl] already initialized: {auth.dir}")
        return EXIT_OK
    if not args.apply:
        print(f"[authorityctl] DRY-RUN: would create {auth.dir} (topics: {', '.join(cfg['topics'])})")
        print("[authorityctl] re-run with --apply to create")
        return EXIT_OK
    auth.dir.mkdir(parents=True, exist_ok=True)
    inbox = auth.dir / "inbox.md"
    if not inbox.exists():
        inbox.write_text(
            "# 权威收件箱（用户手写/粘贴入口）\n"
            "<!-- agent 禁写本文件；用户把明确指令粘到下方 > 引用块，再由 collect --from-inbox 收录 -->\n\n",
            encoding="utf-8",
        )
    for topic in cfg["topics"]:
        auth.topic_json(topic, 1).touch()
    auth.render()
    auth.append_log({"ts": now_iso(), "action": "init", "topics": cfg["topics"]})
    print(f"[authorityctl] created {auth.dir} (topics: {', '.join(cfg['topics'])})")
    print("[authorityctl] rendered INDEX.md + MD shards")
    return EXIT_OK


def cmd_add(args, cfg) -> int:
    require_confirm(args)
    if args.topic not in cfg["topics"]:
        raise CtlError(f"未知 topic: {args.topic}（合法: {', '.join(cfg['topics'])}）", EXIT_INPUT)
    root = find_root(args.root)
    auth = Authority(root, cfg)
    if not auth.dir.is_dir():
        raise CtlError("authority/ 不存在，请先运行 init --apply", EXIT_INPUT)
    source_path, rel = auth.resolve_source(args.source_file)
    if not auth.source_allowed(rel):
        raise CtlError(f"来源不在白名单: {rel}（允许: {', '.join(cfg['source_globs'])}）", EXIT_GATE)
    start, end = auth.verify_quote(args.quote, source_path)
    quote_sha = sha256_text(norm_text(args.quote))
    for entry in auth.all_entries():
        if entry.get("quote_sha256") == quote_sha:
            print(f"[authorityctl] DUPLICATE: 引文已存在 {entry['id']}（跳过）")
            return EXIT_OK
    entry = {
        "id": auth.next_id(), "kind": "explicit", "topic": args.topic,
        "quote": args.quote, "quote_sha256": quote_sha,
        "source": {"file": rel, "line": int(args.line or start), "line_end": int(end),
                   "session": getattr(args, "session", "") or "", "time": getattr(args, "time", "") or now_iso(), "actor": "user"},
        "scope": args.scope or "global", "tags": [t for t in (args.tags or "").split(",") if t],
        "status": "active", "supersedes": args.supersedes or None, "superseded_by": None,
        "created_at": now_iso(), "created_by": "authorityctl",
    }
    if args.supersedes:
        _t, _p, old = auth.find_entry(args.supersedes)
        if old.get("status") == "superseded":
            raise CtlError(f"被取代条目已是 superseded: {args.supersedes}", EXIT_GATE)
        auth.set_status(args.supersedes, "superseded", superseded_by=entry["id"])
    path = auth.append_entry(args.topic, entry)
    auth.render()
    auth.append_log({"ts": now_iso(), "action": "add", "id": entry["id"], "topic": args.topic,
                     "source": rel, "line": entry["source"]["line"], "confirm_user": True})
    print(f"[authorityctl] OK {entry['id']} → {path.relative_to(root).as_posix()} (active)")
    print("[authorityctl] rendered MD + INDEX.md")
    return EXIT_OK


def parse_sections(text: str) -> list[tuple[int, int, list[dict]]]:
    lines = text.splitlines()
    sections: list[tuple[int, int, list[dict]]] = []
    i = 0
    while i < len(lines):
        m = SECTION_RE.match(lines[i].strip())
        if not m:
            i += 1
            continue
        number = int(m.group(1))
        start = i + 1
        j = i + 1
        while j < len(lines):
            if SUBHEAD_RE.match(lines[j].strip()) or SECTION_RE.match(lines[j].strip()):
                break
            j += 1
        body = lines[start:j]
        blocks: list[dict] = []
        cur: list[str] | None = None
        bstart = 0
        for offset, line in enumerate(body, start=start + 1):
            qm = QUOTE_RE.match(line)
            if qm:
                if cur is None:
                    cur = []
                    bstart = offset
                cur.append(qm.group(1))
            elif cur is not None:
                blocks.append({"start": bstart, "end": offset - 1, "text": "\n".join(cur)})
                cur = None
        if cur is not None:
            blocks.append({"start": bstart, "end": start + len(body), "text": "\n".join(cur)})
        sections.append((number, start + 1, blocks))
        i = j
    return sections


def collect_candidates(auth: Authority, source_path: Path, rel: str) -> list[dict]:
    text = source_path.read_text(encoding="utf-8", errors="replace")
    existing = {e.get("quote_sha256") for e in auth.all_entries()}
    out: list[dict] = []
    if rel.endswith("user-session-log.md"):
        groups = [(n, blocks) for n, _ln, blocks in parse_sections(text)]
    else:
        groups = [("inbox", auth.quote_blocks(text))]
    for number, blocks in groups:
        for block in blocks:
            quote = block["text"].strip()
            if not quote or "用户任务需求或对话内容的逐字原文" in quote:
                continue
            qsha = sha256_text(norm_text(quote))
            if qsha in existing:
                continue
            out.append({"section": number, "file": rel, "line": block["start"],
                        "line_end": block["end"], "quote": quote, "sha": qsha})
            existing.add(qsha)
    return out


def cmd_collect(args, cfg) -> int:
    root = find_root(args.root)
    auth = Authority(root, cfg)
    sources: list[tuple[Path, str]] = []
    if args.plan_dir:
        path = Path(args.plan_dir)
        path = path if path.is_absolute() else (root / path).resolve()
        log = path / "user-session-log.md"
        if not log.is_file():
            raise CtlError(f"未找到 user-session-log.md: {log}", EXIT_INPUT)
        sources.append((log, Path(os.path.relpath(log, root)).as_posix()))
    elif args.scan:
        base = Path(args.scan)
        base = base if base.is_absolute() else (root / base).resolve()
        for log in sorted(base.glob("*/user-session-log.md")) + sorted(base.glob("archive/*/user-session-log.md")):
            sources.append((log, Path(os.path.relpath(log, root)).as_posix()))
    elif args.from_inbox:
        inbox = auth.dir / "inbox.md"
        if not inbox.is_file():
            raise CtlError("authority/inbox.md 不存在", EXIT_INPUT)
        sources.append((inbox, "authority/inbox.md"))
    else:
        raise CtlError("collect 需要 --plan-dir / --scan / --from-inbox 之一", EXIT_INPUT)
    candidates: list[dict] = []
    for path, rel in sources:
        candidates.extend(collect_candidates(auth, path, rel))
    if not candidates:
        print("[authorityctl] no candidates（已收录或来源无 > 引用块）")
        return EXIT_OK
    if not args.apply:
        for idx, cand in enumerate(candidates, 1):
            preview = cand["quote"].replace("\n", " ")
            if len(preview) > 100:
                preview = preview[:100] + "…"
            print(f"[{idx}] {cand['file']}:{cand['line']} (section #{cand['section']})")
            print(f"    {preview}")
        print(f"[authorityctl] {len(candidates)} candidate(s); 未写入。")
        print("[authorityctl] 用法: --apply --select 1,3 --topic <T> --scope <S> --confirm-user")
        return EXIT_OK
    require_confirm(args)
    if not args.select:
        raise CtlError("--apply 需要 --select 1,3,...", EXIT_INPUT)
    topic = args.topic or "explicit"
    if topic not in cfg["topics"]:
        raise CtlError(f"未知 topic: {topic}", EXIT_INPUT)
    selected = [int(t.strip()) for t in args.select.split(",") if t.strip()]
    added = 0
    for idx in selected:
        if idx < 1 or idx > len(candidates):
            raise CtlError(f"--select 越界: {idx}", EXIT_INPUT)
        cand = candidates[idx - 1]
        ns = argparse.Namespace(**vars(args))
        ns.session = ""
        ns.time = ""
        ns.topic = topic
        ns.quote = cand["quote"]
        ns.source_file = cand["file"] if os.path.isabs(cand["file"]) else str(root / cand["file"])
        ns.line = cand["line"]
        ns.confirm_user = True
        ns.supersedes = None
        ns.scope = args.scope or "global"
        ns.tags = args.tags or ""
        rc = cmd_add(ns, cfg)
        if rc != EXIT_OK:
            return rc
        added += 1
    print(f"[authorityctl] collected {added} entr{'y' if added == 1 else 'ies'}")
    return EXIT_OK


def cmd_search(args, cfg) -> int:
    root = find_root(args.root)
    auth = Authority(root, cfg)
    q = args.query.lower()
    results = []
    for entry in auth.all_entries():
        if args.topic and entry.get("topic") != args.topic:
            continue
        if args.status and entry.get("status") != args.status:
            continue
        hay = " ".join([str(entry.get("id", "")), str(entry.get("quote", "")),
                        str(entry.get("scope", "")), " ".join(entry.get("tags", []) or [])]).lower()
        if q in hay:
            results.append(entry)
    results.sort(key=lambda e: str(e.get("created_at", "")), reverse=True)
    if args.json:
        print(json.dumps(results, ensure_ascii=False, indent=2))
        return EXIT_OK
    for entry in results:
        preview = str(entry.get("quote", "")).replace("\n", " ")
        if len(preview) > 120:
            preview = preview[:120] + "…"
        print(f"[{entry['id']}] ({entry.get('topic')}/{entry.get('status')}) {preview}")
    print(f"[authorityctl] {len(results)} hit(s)")
    return EXIT_OK


def cmd_brief(args, cfg) -> int:
    root = find_root(args.root)
    auth = Authority(root, cfg)
    entries = [e for e in auth.all_entries() if e.get("status") == "active"]
    if args.topic:
        entries = [e for e in entries if e.get("topic") == args.topic]
    entries.sort(key=lambda e: str(e.get("created_at", "")), reverse=True)
    limit = args.max_lines or int(cfg["brief_max_lines"])
    total = len(entries)
    superseded = sum(1 for e in auth.all_entries() if e.get("status") == "superseded")
    print(f"[authority brief] {total} active / {superseded} superseded ({now_iso()[:10]})")
    for entry in entries[:limit]:
        preview = str(entry.get("quote", "")).replace("\n", " ")
        if len(preview) > 90:
            preview = preview[:90] + "…"
        print(f"[{entry['id']}] {entry.get('topic')}/{entry.get('scope')}  “{preview}”")
    if total > limit:
        print(f"[authority brief] … {total - limit} more (use search/brief --max-lines)")
    return EXIT_OK


def cmd_supersede(args, cfg) -> int:
    require_confirm(args)
    root = find_root(args.root)
    auth = Authority(root, cfg)
    auth.find_entry(args.new)
    auth.set_status(args.old, "superseded", superseded_by=args.new)
    auth.render()
    auth.append_log({"ts": now_iso(), "action": "supersede", "old": args.old, "new": args.new, "confirm_user": True})
    print(f"[authorityctl] OK {args.old} superseded_by {args.new}")
    return EXIT_OK


def cmd_revoke(args, cfg) -> int:
    require_confirm(args)
    root = find_root(args.root)
    auth = Authority(root, cfg)
    source_path, rel = auth.resolve_source(args.source_file)
    if not auth.source_allowed(rel):
        raise CtlError(f"来源不在白名单: {rel}", EXIT_GATE)
    auth.verify_quote(args.quote, source_path)
    auth.set_status(args.id, "revoked")
    auth.render()
    auth.append_log({"ts": now_iso(), "action": "revoke", "id": args.id, "source": rel, "confirm_user": True})
    print(f"[authorityctl] OK {args.id} revoked")
    return EXIT_OK


def cmd_list(args, cfg) -> int:
    root = find_root(args.root)
    auth = Authority(root, cfg)
    for entry in auth.all_entries():
        if args.topic and entry.get("topic") != args.topic:
            continue
        if args.status and entry.get("status") != args.status:
            continue
        print(f"[{entry['id']}] {entry.get('topic')}/{entry.get('status')} {entry.get('source', {}).get('file', '?')}")
    return EXIT_OK


def cmd_render(args, cfg) -> int:
    root = find_root(args.root)
    Authority(root, cfg).render()
    print("[authorityctl] rendered MD + INDEX.md")
    return EXIT_OK


def cmd_check(args, cfg) -> int:
    root = find_root(args.root)
    auth = Authority(root, cfg)
    if not auth.dir.is_dir():
        raise CtlError("authority/ 不存在", EXIT_INPUT)
    if args.fix:
        auth.render()
    issues: list[str] = []
    seen_ids: set[str] = set()
    maxb = int(cfg["max_file_bytes"])
    entries = auth.all_entries()
    for entry in entries:
        eid = str(entry.get("id", ""))
        if not ID_RE.match(eid):
            issues.append(f"非法 ID: {eid!r}")
        if eid in seen_ids:
            issues.append(f"ID 重复: {eid}")
        seen_ids.add(eid)
        if entry.get("kind") != "explicit":
            issues.append(f"{eid}: kind 必须为 explicit")
        quote = str(entry.get("quote", ""))
        if not quote:
            issues.append(f"{eid}: quote 为空")
        if entry.get("quote_sha256") != sha256_text(norm_text(quote)):
            issues.append(f"{eid}: quote_sha256 不一致")
        if entry.get("status") not in ("active", "superseded", "revoked"):
            issues.append(f"{eid}: 非法 status {entry.get('status')!r}")
        src = entry.get("source") or {}
        rel = str(src.get("file", ""))
        if not rel:
            issues.append(f"{eid}: 缺 source.file")
            continue
        spath = Path(rel) if os.path.isabs(rel) else (root / rel)
        if spath.is_file():
            try:
                auth.verify_quote(quote, spath)
            except CtlError:
                issues.append(f"{eid}: 引文在来源文件中不再逐字命中 ({rel})")
        elif args.strict:
            issues.append(f"{eid}: 来源文件不存在 ({rel})")
        if entry.get("status") == "superseded" and not entry.get("superseded_by"):
            issues.append(f"{eid}: superseded 缺 superseded_by")
    for entry in entries:
        target = entry.get("superseded_by")
        if target and target not in seen_ids:
            issues.append(f"{entry.get('id')}: superseded_by 悬空 ({target})")
        old = entry.get("supersedes")
        if old and old not in seen_ids:
            issues.append(f"{entry.get('id')}: supersedes 悬空 ({old})")
    for topic in cfg["topics"]:
        for _n, path in auth.json_shards(topic) + auth.md_shards(topic):
            size = path.stat().st_size
            if size > maxb:
                issues.append(f"文件超限 {path.relative_to(root)}: {size} > {maxb}")
    if auth.manifest.is_file():
        try:
            manifest = json.loads(auth.manifest.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            manifest = None
            issues.append("render-manifest.json 解析失败")
        if manifest:
            for rel, meta in (manifest.get("files") or {}).items():
                path = auth.dir / rel
                if not path.is_file():
                    issues.append(f"manifest 指向缺失文件: {rel}")
                elif sha256_file(path) != meta.get("sha256"):
                    issues.append(f"派生视图被手改（hash 失配）: {rel}（用 check --fix 重建）")
    if issues:
        print(f"[authorityctl] CHECK FAIL: {len(issues)} issue(s)")
        for issue in issues:
            print(f"  - {issue}")
        return EXIT_GATE
    print(f"[authorityctl] CHECK PASS: {len(entries)} entries, all files <= {maxb} bytes")
    return EXIT_OK


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="authorityctl", description="用户一手权威账本 CLI")
    sub = parser.add_subparsers(dest="command", required=True)

    def add_root(p):
        p.add_argument("--root", help="仓库根（默认自动发现 .git 或 skills/authority-ledger）")

    p = sub.add_parser("init", help="初始化 authority/ 目录"); add_root(p)
    p.add_argument("--apply", action="store_true", help="实际创建（默认 dry-run）")

    p = sub.add_parser("add", help="追加一条用户权威（唯一写入口）"); add_root(p)
    p.add_argument("--topic", required=True); p.add_argument("--quote", required=True)
    p.add_argument("--source-file", required=True); p.add_argument("--line", type=int)
    p.add_argument("--session", default=""); p.add_argument("--time", default="")
    p.add_argument("--scope", default=""); p.add_argument("--tags", default="")
    p.add_argument("--supersedes", default=""); p.add_argument("--confirm-user", action="store_true", dest="confirm_user")

    p = sub.add_parser("collect", help="从 user-session-log/inbox 抽取候选"); add_root(p)
    p.add_argument("--plan-dir"); p.add_argument("--scan"); p.add_argument("--from-inbox", action="store_true", dest="from_inbox")
    p.add_argument("--apply", action="store_true"); p.add_argument("--select", default="")
    p.add_argument("--topic", default=""); p.add_argument("--scope", default=""); p.add_argument("--tags", default="")
    p.add_argument("--confirm-user", action="store_true", dest="confirm_user")

    p = sub.add_parser("search", help="检索权威条目"); add_root(p)
    p.add_argument("--query", required=True); p.add_argument("--topic")
    p.add_argument("--status", default=""); p.add_argument("--json", action="store_true")

    p = sub.add_parser("brief", help="活跃权威摘要"); add_root(p)
    p.add_argument("--max-lines", type=int, default=0); p.add_argument("--topic")

    p = sub.add_parser("supersede", help="标记旧条目的取代关系"); add_root(p)
    p.add_argument("--old", required=True); p.add_argument("--new", required=True)
    p.add_argument("--confirm-user", action="store_true", dest="confirm_user")

    p = sub.add_parser("revoke", help="撤销条目（需用户原话）"); add_root(p)
    p.add_argument("--id", required=True); p.add_argument("--quote", required=True)
    p.add_argument("--source-file", required=True); p.add_argument("--confirm-user", action="store_true", dest="confirm_user")

    p = sub.add_parser("render", help="重建 MD/INDEX 派生视图"); add_root(p)

    p = sub.add_parser("check", help="审计权威目录"); add_root(p)
    p.add_argument("--strict", action="store_true"); p.add_argument("--fix", action="store_true")

    p = sub.add_parser("list", help="列出条目"); add_root(p)
    p.add_argument("--topic"); p.add_argument("--status", default="")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    try:
        cfg = load_config()
        handlers = {
            "init": cmd_init, "add": cmd_add, "collect": cmd_collect, "search": cmd_search,
            "brief": cmd_brief, "supersede": cmd_supersede, "revoke": cmd_revoke,
            "render": cmd_render, "check": cmd_check, "list": cmd_list,
        }
        return handlers[args.command](args, cfg)
    except CtlError as exc:
        eprint(f"[authorityctl] ERROR {exc}")
        return exc.code
    except KeyboardInterrupt:
        eprint("[authorityctl] interrupted")
        return EXIT_ENV
    except Exception as exc:
        eprint(f"[authorityctl] INTERNAL {type(exc).__name__}: {exc}")
        return EXIT_ENV


if __name__ == "__main__":
    sys.exit(main())
