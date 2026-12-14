"""Validate the PHP image layout and emit one CI job per PHP branch and base."""
import itertools
import json
import os
import re
from pathlib import Path

versions = ["8.2", "8.3", "8.4", "8.5", "8.6"]
bases = ["debian:12", "debian:13", "alpine:3.24", "alpine:3.25"]
expected = set()
jobs = []
for branch, parent in itertools.product(versions, bases):
    suffix = parent.replace(":", "")
    patches = set()
    for variant in ["cli", "fpm"]:
        directory = Path(f"php-{branch}-{variant}-{suffix}")
        expected.add(directory)
        content = (directory / "Dockerfile").read_text()
        if re.findall(r"^FROM (\S+)", content, re.M) != ["opsolving/" + parent] * 2:
            raise ValueError(f"{directory}: wrong parent")
        patch = re.search(r"^RUN sh build.sh (\S+) [0-9a-f]{64}$", content, re.M)
        if not patch or not patch[1].startswith(branch + ".") or f"PHP_VERSION={patch[1]}\n" not in content:
            raise ValueError(f"{directory}: invalid PHP version")
        patches.add(patch[1])
    if len(patches) != 1:
        raise ValueError(f"{branch}: inconsistent CLI and FPM versions")
    if os.getenv("BRANCH", "all") in ("", "all", branch) and os.getenv("BASE", "all") in ("", "all", suffix):
        jobs.append(dict(branch=branch, patch=patches.pop(), base=suffix))
if expected != {p for p in Path(".").glob("php-*") if p.is_dir()} or not jobs:
    raise ValueError("Unexpected PHP directory or empty selection")
print(json.dumps({"include": jobs}))
