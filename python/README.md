# Python

The pinned CPython releases are 3.11.18, 3.12.16, 3.13.18, 3.14.11 and 3.15.3.
Dockerfiles verify the source checksum and build under `/opt/opsolving/python`.
The final stage retains Python headers, pip, pip3, ensurepip and venv.
The compiler, CPython test suite and build directory stay out of the image.

```dockerfile
FROM opsolving/python:3.14-debian13
COPY --chown=1000:1000 requirements.txt .
RUN pip3 install --user -r requirements.txt
COPY --chown=1000:1000 . .
CMD ["python", "main.py"]
```

The user installation directory is `/opt/opsolving/.local` and its bin
directory is on PATH. Use a matched builder for wheels requiring compilers
or system headers. The [installation check](tests/smoke.sh) creates a venv
and installs a bundled wheel using pip3 without root or a network connection.
