"""Checksums for every Cyber City 2 script, to prove the repo and the place match.

Usage: python tools/checksum.py            -> prints "<instance path> <fnv1a32>" for each repo script
       python tools/checksum.py place.txt  -> also compares with the place's list (paste the output of
                                              tools/checksum.luau, run in Studio, into place.txt)

Hash: FNV-1a 32-bit over the UTF-8 source with CR removed and trailing whitespace at the end trimmed.
tools/checksum.luau computes the same hash inside Studio.
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def fnv1a(data: bytes) -> str:
    h = 0x811C9DC5
    for b in data:
        h ^= b
        h = (h * 0x01000193) & 0xFFFFFFFF
    return "%08x" % h


def norm(text: str) -> bytes:
    return text.replace("\r", "").rstrip().encode("utf-8")


def script_name(filename: str) -> str:
    for suffix in (".server.luau", ".client.luau", ".luau"):
        if filename.endswith(suffix):
            return filename[: -len(suffix)]
    return filename


def walk(node, dm_path, out):
    if "$path" in node:
        src = os.path.join(ROOT, node["$path"])
        if os.path.isdir(src):
            for dirpath, _, files in os.walk(src):
                rel = os.path.relpath(dirpath, src)
                parts = [] if rel == "." else rel.replace("\\", "/").split("/")
                for f in sorted(files):
                    if f.endswith(".luau"):
                        name = script_name(f)
                        path = ".".join([dm_path] + parts + [name])
                        with open(os.path.join(dirpath, f), encoding="utf-8") as fh:
                            out[path] = fnv1a(norm(fh.read()))
        else:
            with open(src, encoding="utf-8") as fh:
                out[dm_path] = fnv1a(norm(fh.read()))
    for k, v in node.items():
        if not k.startswith("$") and isinstance(v, dict):
            walk(v, f"{dm_path}.{k}" if dm_path else k, out)


def repo_sums():
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf-8") as fh:
        project = json.load(fh)
    out = {}
    walk(project["tree"], "", out)
    return out


def main():
    repo = repo_sums()
    if len(sys.argv) < 2:
        for k in sorted(repo):
            print(k, repo[k])
        return 0
    place = {}
    with open(sys.argv[1], encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if line:
                k, v = line.rsplit(" ", 1)
                place[k] = v
    bad = 0
    for k in sorted(set(repo) | set(place)):
        r, p = repo.get(k), place.get(k)
        status = "ok" if r == p else ("MISSING IN PLACE" if p is None else ("NOT IN REPO" if r is None else "DIFFERENT"))
        if status != "ok":
            bad += 1
        print(f"{status:16} {k}")
    print(f"{len(repo)} repo scripts, {len(place)} place scripts, {bad} problems")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
