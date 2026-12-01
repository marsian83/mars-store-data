import json
import re
import sys
import tomllib

HEADER = re.compile(r"^\s*\[\[(link|list|variant)\]\]\s*(#.*)?$")
ENTRY = re.compile(r"^\[\[(link|list|variant)\]\] entry (\d+): (.*)$")
MISSING_APP = re.compile(r"^(\S+) is not in the catalog$")
APPS = re.compile(r"^(\s*)apps\s*=\s*\[.*?\]", re.DOTALL | re.MULTILINE)


def blocks(lines):
    headers = [at for at, line in enumerate(lines) if HEADER.match(line)]
    starts = []
    for at in headers:
        start = at
        while start > 0 and lines[start - 1].lstrip().startswith("#"):
            start -= 1
        starts.append(start)
    ends = starts[1:] + [len(lines)]
    preamble = lines[: starts[0]] if starts else lines
    found = []
    for header, start, end in zip(headers, starts, ends):
        found.append((HEADER.match(lines[header]).group(1), lines[start:end]))
    return preamble, found


def without_apps(block, gone):
    text = "".join(block)
    apps = tomllib.loads(text)["list"][0]["apps"]
    kept = [app for app in apps if app not in gone]
    if not kept:
        return None
    match = APPS.search(text)
    written = f"{match.group(1)}apps = {json.dumps(kept, ensure_ascii=False)}"
    return (text[: match.start()] + written + text[match.end() :]).splitlines(keepends=True)


def main(curated_path, broken_path, body_path):
    with open(curated_path, encoding="utf-8") as file:
        lines = file.readlines()
    with open(broken_path, encoding="utf-8") as file:
        report = [line.rstrip("\n") for line in file if line.strip()]
    dropped = set()
    missing = {}
    for line in report:
        entry = ENTRY.match(line)
        if not entry:
            continue
        table, position, reason = entry.group(1), int(entry.group(2)), entry.group(3)
        app = MISSING_APP.match(reason)
        if table == "list" and app:
            missing.setdefault(position, set()).add(app.group(1))
        else:
            dropped.add((table, position))
    preamble, found = blocks(lines)
    written = list(preamble)
    counts = {}
    for table, block in found:
        position = counts.get(table, 0)
        counts[table] = position + 1
        if (table, position) in dropped:
            continue
        if table == "list" and position in missing:
            block = without_apps(block, missing[position])
            if block is None:
                continue
        written.extend(block)
    text = "".join(written).rstrip("\n") + "\n"
    tomllib.loads(text)
    with open(curated_path, "w", encoding="utf-8") as file:
        file.write(text)
    with open(body_path, "w", encoding="utf-8") as file:
        file.write(
            "The daily Store catalog build found curated lines that no longer work, "
            "and this drops them. The bot rewrites this branch from main on every run.\n\n"
        )
        file.write("```\n" + "\n".join(report) + "\n```\n")


if __name__ == "__main__":
    main(*sys.argv[1:4])
