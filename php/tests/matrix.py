"""Validate the PHP image layout and emit one CI job per PHP branch and base."""
import itertools
import json
import os
import re
from pathlib import Path

versions = ["8.2", "8.3", "8.4", "8.5", "8.6"]
bases = ["debian:12", "debian:13", "alpine:3.24", "alpine:3.25"]
root = Path(__file__).resolve().parents[1]
# A scoped tag mirrors the directory tree, with a final release identifier.
tag = os.environ["GITHUB_REF_NAME"].split("/")
scope = tag[1:-1] if tag[0] == "php" else []
expected = set()
jobs = []
for branch, parent in itertools.product(versions, bases):
    suffix = parent.replace(":", "")
    patches = set()
    variants = []
    for variant in ["cli", "fpm"]:
        parts = [branch, variant, suffix]
        directory = root.joinpath(*parts)
        expected.add(directory / "Dockerfile")
        if parts[:len(scope)] == scope:
            variants.append(variant)
        content = (directory / "Dockerfile").read_text()
        if re.findall(r"^FROM (\S+)", content, re.M) != ["opsolving/" + parent] * 2:
            raise ValueError(f"{directory}: wrong parent")
        patch = re.search(r"^RUN sh build.sh (\S+) [0-9a-f]{64}$", content, re.M)
        if not patch or not patch[1].startswith(branch + ".") or f"PHP_VERSION={patch[1]}\n" not in content:
            raise ValueError(f"{directory}: invalid PHP version")
        patches.add(patch[1])
    if len(patches) != 1:
        raise ValueError(f"{branch}: inconsistent CLI and FPM versions")
    if variants:
        jobs.append(dict(branch=branch, patch=patches.pop(), base=suffix,
                         variants=" ".join(variants)))
if expected != set(root.rglob("Dockerfile")):
    raise ValueError("Unexpected PHP Dockerfile layout")
if not jobs:
    raise ValueError(f"No images match the PHP tag scope {scope!r}")
print(json.dumps({"include": jobs}))
