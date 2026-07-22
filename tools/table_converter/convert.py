#!/usr/bin/env python3
"""CSV 策划表 → Godot JSON 转表工具"""

import argparse
import csv
import json
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SOURCE_DIR = ROOT / "data" / "source"
OUTPUT_DIR = ROOT / "godot" / "data"
SCHEMA_PATH = Path(__file__).parent / "schema.yaml"


def parse_value(raw: str, field_type: str):
    raw = raw.strip()
    if raw == "":
        if field_type.endswith("[]"):
            return []
        if field_type == "int":
            return 0
        if field_type == "float":
            return 0.0
        if field_type == "bool":
            return False
        return ""

    if field_type == "int":
        return int(raw)
    if field_type == "float":
        return float(raw)
    if field_type == "bool":
        return raw.lower() in ("true", "1", "yes")
    if field_type == "string[]":
        return [s.strip() for s in raw.split(";") if s.strip()]
    if field_type == "int[]":
        return [int(s.strip()) for s in raw.split(";") if s.strip()]
    return raw


def read_csv(path: Path) -> list[dict]:
    rows = []
    with open(path, encoding="utf-8-sig", newline="") as f:
        reader = csv.reader(f)
        headers = next(reader)
        type_row = next(reader)
        if not type_row[0].startswith("#"):
            raise ValueError(f"{path.name}: 第二行必须是类型注释行（以 # 开头）")
        field_types = {h: t.lstrip("#") for h, t in zip(headers, type_row)}
        for line_no, row in enumerate(reader, start=3):
            if not any(cell.strip() for cell in row):
                continue
            if len(row) < len(headers):
                row.extend([""] * (len(headers) - len(row)))
            entry = {}
            for header, cell in zip(headers, row):
                entry[header] = parse_value(cell, field_types[header])
            rows.append(entry)
    return rows


def make_key(row: dict, key_fields) -> str:
    if isinstance(key_fields, list):
        return "|".join(str(row[k]) for k in key_fields)
    return str(row[key_fields])


def convert_table(name: str, config: dict) -> dict:
    source_path = SOURCE_DIR / config["source"]
    if not source_path.exists():
        raise FileNotFoundError(f"源表不存在: {source_path}")

    rows = read_csv(source_path)
    result = {}
    key_field = config["key"]

    for row in rows:
        for field_name, field_type in config["fields"].items():
            if field_name not in row:
                raise ValueError(f"{config['source']}: 缺少字段 {field_name}")
            expected = field_type.strip('"')
            actual = type(row[field_name]).__name__
            if expected == "string" and actual != "str":
                row[field_name] = str(row[field_name])
            elif expected == "int" and actual != "int":
                row[field_name] = int(row[field_name])
            elif expected == "float" and actual not in ("int", "float"):
                row[field_name] = float(row[field_name])

        key = make_key(row, key_field)
        if key in result:
            raise ValueError(f"{config['source']}: 重复主键 {key}")
        result[key] = row

    return result


def main():
    parser = argparse.ArgumentParser(description="CSV → JSON 转表")
    parser.add_argument("--only", help="仅转换指定表，逗号分隔")
    parser.add_argument("--validate", action="store_true", help="仅校验，不输出")
    args = parser.parse_args()

    with open(SCHEMA_PATH, encoding="utf-8") as f:
        schema = yaml.safe_load(f)

    only = set(args.only.split(",")) if args.only else None
    errors = []

    for name, config in schema.items():
        if only and name not in only:
            continue
        try:
            data = convert_table(name, config)
            if not args.validate:
                OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
                out_path = OUTPUT_DIR / config["output"]
                with open(out_path, "w", encoding="utf-8") as f:
                    json.dump(data, f, ensure_ascii=False, indent=2)
                print(f"✓ {config['source']} → {out_path.relative_to(ROOT)} ({len(data)} 行)")
            else:
                print(f"✓ {config['source']} 校验通过 ({len(data)} 行)")
        except Exception as e:
            errors.append(f"✗ {name}: {e}")

    if errors:
        for err in errors:
            print(err, file=sys.stderr)
        sys.exit(1)

    print("转表完成")


if __name__ == "__main__":
    main()
