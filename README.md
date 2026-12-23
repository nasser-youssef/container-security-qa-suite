# Container security QA suite

![Docker](https://img.shields.io/badge/Dockerfile-0D1117?style=flat-square&logo=docker&logoColor=00E5FF) ![hadolint](https://img.shields.io/badge/hadolint_2.12-0D1117?style=flat-square) ![trivy](https://img.shields.io/badge/trivy_0.77-0D1117?style=flat-square) ![findings](https://img.shields.io/badge/findings-21-0D1117?style=flat-square)

Image hardening for a small Python service: the Dockerfile and the dependency set are reviewed with the tools a pipeline would use, the findings are fixed in a second build, and the gate that stops a regression is in the repository.

| Check | Shipped build | Hardened build |
| --- | --- | --- |
| hadolint (Dockerfile lint) | 6 findings | 0 |
| trivy (dependency CVEs) | 15 (2 critical, 3 high) | 4 (2 medium, 2 low) |

Full write-up with the CVE list and the fix for each: [report.md](report.md).

## What is here

| Path | Contents |
| --- | --- |
| `Dockerfile`, `vulnerable/requirements.txt` | the "before": root user, unpinned packages, pip cache, no health check, old dependencies |
| `Dockerfile.hardened`, `requirements.txt` | the "after": pinned base, non-root user, `--require-hashes`, health check, upgraded dependencies |
| `app/` | the service both builds run |
| `check.sh` | the gate: hadolint clean, no critical or high CVE |
| `.github/workflows/container.yml` | runs the gate on every push |

## Run it

```bash
hadolint Dockerfile.hardened
trivy fs --scanners vuln requirements.txt
./check.sh
```

## Notes

- The vulnerable build is kept on purpose so the numbers in the report can be reproduced; nothing here is deployed.
- The gate blocks critical and high only. Four medium and low findings remain on the hardened set, and the report says which, rather than claiming a clean scan.
