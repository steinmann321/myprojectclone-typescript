# myprojectclone-typescript

---

## Quickstart

```bash
curl --header "PRIVATE-TOKEN: <your_access_token>" \
  -fsSL "https://gitlab.maibornwolff.de/department-iss/applications/team-c/bea/templates/myprojectclone-typescript/-/raw/main/install.sh" \
  | bash -s -- "Your Project Name"
```

---

## Copy & paste into your agent

```md
Setup (from repo root):
- bash install.sh "Your Project Name"

Verify before coding:
- bun run test
- bun run test:e2e
- .venv-precommit/bin/pre-commit run --all-files

Run / stop dev services:
- ./run.sh
- ./stop.sh

Rules:
- do not relax quality thresholds
- do not use `git commit --no-verify` unless explicitly requested
```
