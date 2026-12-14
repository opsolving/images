#!/usr/bin/env bash
set -euo pipefail
docker run --rm -i --network none --pull=never "$1" sh -eu <<'SCRIPT'
test "$(python -c 'import platform;print(platform.python_version())')" = "$PYTHON_VERSION"
python3 - <<'PY'
import os, ssl, sqlite3, bz2, lzma, zlib, ctypes, decimal, _decimal, readline, curses
import multiprocessing, uuid, venv, sys, sysconfig, pathlib, hashlib, dbm.gnu
assert sys.prefix == '/opt/opsolving/python'
assert (pathlib.Path(sysconfig.get_path('include')) / 'Python.h').is_file()
if sys.version_info >= (3, 14):
    from compression import zstd
assert ssl.create_default_context().get_ca_certs()
PY
pip3 --version
python -m venv /tmp/venv
/tmp/venv/bin/pip --version
# Install a real wheel offline under the application UID, including its entry points.
wheel=$(find /opt/opsolving/python/lib -path '*/ensurepip/_bundled/pip-*.whl' -print -quit)
pip3 install --no-index --no-deps --force-reinstall "$wheel"
test -x "$HOME/.local/bin/pip3"
"$HOME/.local/bin/pip3" --version
SCRIPT
