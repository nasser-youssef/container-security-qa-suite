# Container build review: image hardening

| | |
| --- | --- |
| Scope | The Dockerfile and the Python dependency set for the service in `app/` |
| Tools | hadolint 2.12.0 (Dockerfile lint), trivy 0.77.0 (dependency CVEs) |
| Date | 23 December 2026 |
| Result | **6 Dockerfile findings** and **15 dependency vulnerabilities** on the shipped build; **0** and **4** on the hardened build |

The repository carries both builds so the numbers can be reproduced: `Dockerfile` with `vulnerable/requirements.txt` is the "before", `Dockerfile.hardened` with `requirements.txt` is the "after".

## Dockerfile

```
$ hadolint Dockerfile
DL3008 warning  Pin versions in apt-get install
DL3009 info     Delete the apt-get lists after installing something
DL3015 info     Avoid additional packages by using --no-install-recommends
DL3013 warning  Pin versions in pip
DL3042 warning  Avoid the pip cache directory
DL3025 warning  Use JSON notation for CMD and ENTRYPOINT
exit 1

$ hadolint Dockerfile.hardened
exit 0
```

Beyond the lint, the shipped image runs as root, has no health check, and installs unpinned packages, so two builds of the same commit can carry different code.

**Fixes applied in `Dockerfile.hardened`:** a pinned base (`python:3.12-slim`), `--no-install-recommends` with the apt lists removed, `pip install --require-hashes`, `COPY --chown` into a non-root user (`10001:10001`), a `HEALTHCHECK`, and JSON-form `ENTRYPOINT`.

## Dependencies

```
$ trivy fs --scanners vuln vulnerable/requirements.txt
15 vulnerabilities: 2 critical, 3 high, 9 medium, 1 low

$ trivy fs --scanners vuln requirements.txt
4 vulnerabilities: 2 medium, 2 low
```

| Severity | CVE | Package | Installed | Fixed in |
| --- | --- | --- | --- | --- |
| Critical | CVE-2017-18342 | pyyaml | 3.13 | 5.1 |
| Critical | CVE-2020-14343 | pyyaml | 3.13 | 5.4 |
| High | CVE-2019-10906 | jinja2 | 2.10 | 2.10.1 |
| High | CVE-2018-18074 | requests | 2.19.1 | 2.20.0 |
| High | CVE-2023-30861 | flask | 1.0 | 2.3.2 |

The two critical ones are arbitrary code execution through `yaml.load` on untrusted input. The fix is the upgrade: `pyyaml 6.0.2`, `jinja2 3.1.6`, `requests 2.32.3`, `flask 3.1.0`.

Four findings remain on the new set (2 medium, 2 low), all with a fix version only in a release that is not out yet or not compatible; none is critical or high, which is what the gate enforces.

## The gate

`check.sh` runs both tools and fails the build on any Dockerfile finding, or any critical or high vulnerability. That is the check wired into `.github/workflows/container.yml`, so a regression in either direction stops a merge.
