#!/usr/bin/env python3
from __future__ import annotations

import os
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent
GODOT_PROJECT_DIR = ROOT_DIR / "godot-final-project"
OUTPUT_DIR = ROOT_DIR / "DIAGRAMS"
OUTPUT_FILE = OUTPUT_DIR / "architecture.md"
EXCLUDED_DIRS = {".godot", "addons", "reports", "tests"}

CLASS_NAME_RE = re.compile(r"^class_name\s+([A-Za-z_]\w*)")
EXTENDS_RE = re.compile(r"^extends\s+([A-Za-z_]\w*)")
SIGNAL_RE = re.compile(r"^signal\s+([A-Za-z_]\w*(?:\([^)]*\))?)")
ENUM_RE = re.compile(r"^enum\s+([A-Za-z_]\w*)")
CONST_RE = re.compile(r"^const\s+([A-Za-z_]\w*)\s*:\s*([^=]+?)=")
VAR_RE = re.compile(r"^(?:@onready\s+|@export\s+)?var\s+([A-Za-z_]\w*)\s*:\s*([^=:\n]+)")
FUNC_START_RE = re.compile(r"^(?:static\s+)?func\s+[A-Za-z_]\w*\s*\(")
FUNC_RE = re.compile(r"^(?:static\s+)?func\s+([A-Za-z_]\w*)\s*\(([^)]*)\)\s*(?:->\s*([A-Za-z_][\w.]*(?:\[[^\]]+\])?))?")
EXT_RESOURCE_RE = re.compile(
    r'^\[ext_resource\s+type="([^"]+)"[^]]*?path="([^"]+)"[^]]*?id="([^"]+)"\]'
)
NODE_HEADER_RE = re.compile(r"^\[node\s+([^\]]+)\]")
ATTR_RE = re.compile(r'(\w+)=(?:"([^"]*)"|ExtResource\("([^"]*)"\))')
SCRIPT_LINE_RE = re.compile(r'^script\s*=\s*ExtResource\("([^"]+)"\)')


@dataclass
class ScriptInfo:
    name: str
    rel_path: str
    base_class: str
    signals: list[str] = field(default_factory=list)
    fields: list[str] = field(default_factory=list)
    methods: list[str] = field(default_factory=list)
    source: str = ""
    dependencies: set[str] = field(default_factory=set)


@dataclass
class SceneNode:
    name: str
    node_type: str
    parent: str | None
    script_path: str | None = None
    instance_path: str | None = None


@dataclass
class SceneInfo:
    rel_path: str
    nodes: list[SceneNode] = field(default_factory=list)


def sanitize_mermaid_type(type_text: str) -> str:
    cleaned = type_text.strip()
    cleaned = cleaned.replace("[", "~").replace("]", "~")
    return cleaned


def sanitize_id(raw: str) -> str:
    return re.sub(r"[^A-Za-z0-9_]", "_", raw)


def iter_project_files(suffix: str) -> list[Path]:
    found: list[Path] = []
    for dirpath, dirnames, filenames in os.walk(GODOT_PROJECT_DIR):
        dirnames[:] = sorted(d for d in dirnames if d not in EXCLUDED_DIRS)
        for filename in sorted(filenames):
            path = Path(dirpath) / filename
            if path.suffix == suffix:
                found.append(path)
    return found


def parse_script(path: Path) -> ScriptInfo:
    text = path.read_text(encoding="utf-8")
    rel_path = path.relative_to(GODOT_PROJECT_DIR).as_posix()
    name = path.stem
    base_class = "RefCounted"
    signals: list[str] = []
    fields: list[str] = []
    methods: list[str] = []

    lines = text.splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        i += 1
        stripped = line.strip()
        if not stripped:
            continue
        m_class = CLASS_NAME_RE.match(stripped)
        if m_class:
            name = m_class.group(1)
            continue
        m_ext = EXTENDS_RE.match(stripped)
        if m_ext:
            base_class = m_ext.group(1)
            continue
        if line[0].isspace():
            continue
        m_sig = SIGNAL_RE.match(stripped)
        if m_sig:
            signals.append(m_sig.group(1))
            continue
        m_enum = ENUM_RE.match(stripped)
        if m_enum:
            fields.append(f"+enum {m_enum.group(1)}$")
            continue
        m_const = CONST_RE.match(stripped)
        if m_const:
            const_name = m_const.group(1)
            const_type = sanitize_mermaid_type(m_const.group(2))
            fields.append(f"+{const_type} {const_name}$")
            continue
        m_var = VAR_RE.match(stripped)
        if m_var:
            var_name = m_var.group(1)
            var_type = sanitize_mermaid_type(m_var.group(2))
            vis = "-" if var_name.startswith("_") else "+"
            fields.append(f"{vis}{var_type} {var_name}")
            continue
        if FUNC_START_RE.match(stripped):
            combined = stripped
            while ")" not in combined and i < len(lines):
                combined += " " + lines[i].strip()
                i += 1
            m_func = FUNC_RE.match(combined)
            if m_func:
                func_name = m_func.group(1)
                raw_params = m_func.group(2).strip()
                ret_type = sanitize_mermaid_type(m_func.group(3)) if m_func.group(3) else "void"
                is_static = combined.startswith("static ")
                vis = "-" if func_name.startswith("_") else "+"
                params_formatted = format_params(raw_params)
                suffix = "$" if is_static else ""
                methods.append(f"{vis}{func_name}({params_formatted}) {ret_type}{suffix}")

    return ScriptInfo(
        name=name,
        rel_path=rel_path,
        base_class=base_class,
        signals=signals,
        fields=fields,
        methods=methods,
        source=text,
    )


def split_top_level_params(raw_params: str) -> list[str]:
    items: list[str] = []
    current: list[str] = []
    bracket_depth = 0
    for ch in raw_params:
        if ch == "[":
            bracket_depth += 1
            current.append(ch)
        elif ch == "]":
            bracket_depth = max(0, bracket_depth - 1)
            current.append(ch)
        elif ch == "," and bracket_depth == 0:
            items.append("".join(current))
            current = []
        else:
            current.append(ch)
    if current:
        items.append("".join(current))
    return items


def format_params(raw_params: str) -> str:
    if not raw_params:
        return ""
    parts: list[str] = []
    for item in split_top_level_params(raw_params):
        piece = item.strip()
        if not piece:
            continue
        no_default = piece.split("=", 1)[0].strip()
        if ":" in no_default:
            p_name, p_type = no_default.split(":", 1)
            parts.append(f"{p_name.strip()} {sanitize_mermaid_type(p_type)}")
        else:
            parts.append(no_default)
    return ", ".join(parts)


def resolve_dependencies(scripts: list[ScriptInfo]) -> None:
    known_names = {s.name for s in scripts}
    for script in scripts:
        for candidate in sorted(known_names):
            if candidate == script.name or candidate == script.base_class:
                continue
            if re.search(rf"\b{re.escape(candidate)}\b", script.source):
                script.dependencies.add(candidate)


def parse_scene(path: Path) -> SceneInfo:
    text = path.read_text(encoding="utf-8")
    rel_path = path.relative_to(GODOT_PROJECT_DIR).as_posix()
    resources: dict[str, tuple[str, str]] = {}
    nodes: list[SceneNode] = []
    current_node: SceneNode | None = None

    for line in text.splitlines():
        stripped = line.strip()
        m_ext = EXT_RESOURCE_RE.match(stripped)
        if m_ext:
            resources[m_ext.group(3)] = (m_ext.group(1), m_ext.group(2))
            continue
        m_node = NODE_HEADER_RE.match(stripped)
        if m_node:
            attrs: dict[str, str] = {}
            ext_attrs: dict[str, str] = {}
            for m_attr in ATTR_RE.finditer(m_node.group(1)):
                key = m_attr.group(1)
                if m_attr.group(2) is not None:
                    attrs[key] = m_attr.group(2)
                elif m_attr.group(3) is not None:
                    ext_attrs[key] = m_attr.group(3)
            instance_path: str | None = None
            if "instance" in ext_attrs and ext_attrs["instance"] in resources:
                instance_path = resources[ext_attrs["instance"]][1]
            node_type = attrs.get("type", "Instance" if instance_path else "Node")
            current_node = SceneNode(
                name=attrs.get("name", "Unnamed"),
                node_type=node_type,
                parent=attrs.get("parent"),
                instance_path=instance_path,
            )
            nodes.append(current_node)
            continue
        if current_node is not None:
            m_script = SCRIPT_LINE_RE.match(stripped)
            if m_script and m_script.group(1) in resources:
                current_node.script_path = resources[m_script.group(1)][1]

    return SceneInfo(rel_path=rel_path, nodes=nodes)


def render_scene_tree(scenes: list[SceneInfo]) -> str:
    lines: list[str] = ["```mermaid", "flowchart TD"]
    for scene in scenes:
        scene_prefix = sanitize_id(Path(scene.rel_path).stem)
        lines.append(f'    subgraph {scene_prefix}["{scene.rel_path}"]')
        node_ids: dict[str, str] = {}
        root_name = ""
        for idx, node in enumerate(scene.nodes):
            if node.parent is None:
                root_name = node.name
                node_path = "."
            elif node.parent == ".":
                node_path = node.name
            else:
                node_path = f"{node.parent}/{node.name}"
            node_id = f"{scene_prefix}_{idx}_{sanitize_id(node.name)}"
            node_ids[node_path] = node_id
            label_parts = [f"{node.name} ({node.node_type})"]
            if node.script_path:
                label_parts.append(node.script_path.removeprefix("res://"))
            if node.instance_path:
                label_parts.append(node.instance_path.removeprefix("res://"))
            label = " | ".join(label_parts)
            lines.append(f'        {node_id}["{label}"]')
        for node in scene.nodes:
            if node.parent is None:
                continue
            parent_key = node.parent
            child_key = node.name if node.parent == "." else f"{node.parent}/{node.name}"
            if parent_key in node_ids and child_key in node_ids:
                lines.append(f"        {node_ids[parent_key]} --> {node_ids[child_key]}")
        if not scene.nodes and root_name == "":
            lines.append(f'        {scene_prefix}_empty["Empty scene"]')
        lines.append("    end")
    lines.append("```")
    return "\n".join(lines)


def render_class_diagram(scripts: list[ScriptInfo]) -> str:
    lines: list[str] = ["```mermaid", "classDiagram"]
    project_names = {s.name for s in scripts}
    for script in scripts:
        lines.append(f"    class {script.name} {{")
        lines.append(f"        <<{script.base_class}>>")
        for sig in script.signals:
            lines.append(f"        +signal {sig}")
        for fld in script.fields:
            lines.append(f"        {fld}")
        for mth in script.methods:
            lines.append(f"        {mth}")
        lines.append("    }")
    for script in scripts:
        if script.base_class in project_names:
            lines.append(f"    {script.base_class} <|-- {script.name}")
        for dep in sorted(script.dependencies):
            lines.append(f"    {script.name} --> {dep}")
    lines.append("```")
    return "\n".join(lines)


def render_dependency_graph(scripts: list[ScriptInfo]) -> str:
    lines: list[str] = ["```mermaid", "flowchart LR"]
    for script in scripts:
        lines.append(f'    {script.name}["{script.name} ({script.rel_path})"]')
    for script in scripts:
        for dep in sorted(script.dependencies):
            lines.append(f"    {script.name} --> {dep}")
    lines.append("```")
    return "\n".join(lines)


def main() -> int:
    scripts = [parse_script(p) for p in iter_project_files(".gd")]
    resolve_dependencies(scripts)
    scenes = [parse_scene(p) for p in iter_project_files(".tscn")]

    sections = [
        "# Applied Insanity Architecture Diagrams",
        "",
        "Generated from `godot-final-project/` by `./generate_diagrams.py`.",
        "",
        "## Scene Tree",
        "",
        render_scene_tree(scenes),
        "",
        "## Class Diagram",
        "",
        render_class_diagram(scripts),
        "",
        "## Script Dependencies",
        "",
        render_dependency_graph(scripts),
        "",
    ]

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    OUTPUT_FILE.write_text("\n".join(sections), encoding="utf-8")
    print(f"Wrote {OUTPUT_FILE.relative_to(ROOT_DIR)} ({len(scenes)} scenes, {len(scripts)} scripts).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
