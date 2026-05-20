# myprojectclone-typescript

## Important!

Replace "Your Project Name" with your desired project name!

## Copy & paste into your agent

```md
Set up this project by following these steps in order:

1. Check that Python 3 is installed:

   - Run `python3 --version`.
   - If it is not installed, ask the user to install Python 3 (including `python3-venv`) manually, e.g.:
     - macOS (Homebrew): `brew install python`
     - Debian/Ubuntu: `sudo apt-get update && sudo apt-get install -y python3 python3-venv`
   - Only continue once `python3 --version` succeeds.

2. Ask the user which project name to use (e.g. "Acme Portal") and remember it.

3. Run the install script with that project name:
   curl -fsSL -o install.sh "https://raw.githubusercontent.com/steinmann321/myprojectclone-typescript/main/install.sh"
   bash install.sh "<project name from user>"

   - This can take a while.
   - You will install several tools (bun, Python venv, pre-commit, semgrep, gitleaks, osv-scanner, trivy, Playwright).
   - You may need to fix issues the hooks report before the setup is fully green.

4. Verify the setup. Run all three commands and fix any errors before proceeding:
   bun run test
   bun run test:e2e
   .venv-precommit/bin/pre-commit run --all-files

5. Start the dev stack and confirm everything works:
   ./run.sh

6. If anything fails, fix it before continuing.
```

---

> Note: The agent-based setup may take longer because it installs tools and may find/fix issues. If you just want to get started manually, use the Quickstart command below in your own terminal.

---

## Quickstart

Option 1 — clone then run install locally:

```bash
git clone <repository URL for this host>
cd myprojectclone-typescript
bash install.sh "Your Project Name"
```

OR

Option 2 — download then run via curl:

```bash
curl -fsSL -o install.sh "<raw install.sh URL for this host>"
bash install.sh "Your Project Name"
```

---

## Docs

- [Quickstart](./QUICKSTART.md)
- [Pre-commit hook quality framework](./docs/pre-commit-hooks.md)
- [Changelog](./docs/CHANGELOG.md)
- [Tooling SBOM (CycloneDX)](./docs/tooling-bom.cdx.json)
