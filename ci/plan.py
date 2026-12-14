"""Plan tag releases and reconcile published AMD64 parents with successful builds."""
import concurrent.futures
import json
import os
from pathlib import Path
import re
import subprocess
import sys

BASES = ("debian:12", "debian:13", "alpine:3.24", "alpine:3.25")
SERIES = {
    "php": ("8.2", "8.3", "8.4", "8.5", "8.6"),
    "python": ("3.11", "3.12", "3.13", "3.14", "3.15"),
    "golang": ("1.26", "1.27"),
    "node": ("22", "24", "26"),
}


def parent_digest(base):
    repo, tag = base.split(":")
    url = f"https://hub.docker.com/v2/repositories/opsolving/{repo}/tags/{tag}"
    data = json.loads(subprocess.check_output(
        ["curl", "-fsSL", "--retry", "5", "--max-time", "25", url]))
    images = {i["architecture"]: i["digest"] for i in data["images"] if i["os"] == "linux"}
    if not {"amd64", "arm64"} <= images.keys() or not re.fullmatch("sha256:[0-9a-f]{64}", images["amd64"]):
        raise ValueError(f"Incomplete parent {base}")
    print(f"{base} -> {images['amd64']}", file=sys.stderr)
    return images["amd64"]


def receipts():
    # One small receipt per published series/base. Failures are retried independently.
    api = f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/artifacts?per_page=100"
    result = subprocess.check_output(["gh", "api", "--paginate", api, "--jq",
        '.artifacts[] | select(.expired == false and .workflow_run.head_branch == "main") | .name'])
    return set(result.decode().splitlines())


def plan():
    release = os.environ["GITHUB_REF_TYPE"] == "tag"
    tag = os.environ["GITHUB_REF_NAME"].split("/")
    scope = tag[:-1] if release else []
    done = set() if release else receipts()
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        digests = dict(zip(BASES, pool.map(parent_digest, BASES)))
    jobs = []
    for runtime, branches in SERIES.items():
        expected = set()
        for branch in branches:
            for parent, digest in digests.items():
                base = parent.replace(":", "")
                selected = []
                versions = set()
                for variant in (["cli", "fpm"] if runtime == "php" else ["default"]):
                    parts = [runtime, branch] + ([] if variant == "default" else [variant]) + [base]
                    file = Path(*parts) / "Dockerfile"
                    expected.add(file)
                    content = file.read_text()
                    if not content.startswith(f"ARG BASE_IMAGE=opsolving/{parent}\n") or "FROM ${BASE_IMAGE}\n" not in content:
                        raise ValueError(f"{file}: inconsistent parent")
                    key = "GO" if runtime == "golang" else runtime.upper()
                    match = re.search(rf"^(?:ENV | +){key}_VERSION=(\d+\.\d+\.\d+)", content, re.M)
                    if not match or not match[1].startswith(branch + "."):
                        raise ValueError(f"{file}: incorrect version")
                    versions.add(match[1])
                    if parts[:len(scope)] == scope:
                        selected.append(variant)
                if len(versions) != 1:
                    raise ValueError(f"{runtime}/{branch}/{base}: inconsistent versions")
                receipt = f"built-{runtime}-{branch}-{base}-{digest[7:]}"
                if selected and receipt not in done:
                    jobs.append(dict(runtime=runtime, branch=branch, patch=versions.pop(),
                                     base=base, variants=" ".join(selected), receipt=receipt,
                                     parent=f"opsolving/{parent}@{digest}"))
        if set(Path(runtime).rglob("Dockerfile")) != expected:
            raise ValueError(f"{runtime}: unexpected image layout")
    if release and not jobs:
        raise ValueError(f"No images match release scope {scope}")
    return jobs


if __name__ == "__main__":
    jobs = plan()
    print(f"Selected {len(jobs)} build jobs")
    with open(os.environ["GITHUB_OUTPUT"], "a") as out:
        print("count=" + str(len(jobs)), file=out)
        print("matrix=" + json.dumps({"include": jobs}, separators=(",", ":")), file=out)
