# Changelog

## v1.1 – Security hardening of install.sh and tooling

Security review findings and current status:

1. [High] Unsanitized DISPLAY in sed replacements  
   **Location:** Step B (`s|^# ${SLUG}$|# ${DISPLAY}|g`, layout.tsx, seed messages)  
   **Status:** Solved — added `sed_escape_replacement` and use `DISPLAY_SED` in all sed replacement strings.

2. [High] `curl | bash` / `curl | sh` without integrity checks  
   **Location:** Documented remote usage; bun install; trivy install  
   **Status:** Remote usage now “download then run”; Trivy uses pinned release + checksum (no `curl | sh`). Single remaining `curl | bash` is bun, using the officially recommended installer (explicit exception): https://bun.com/docs/installation

3. [High] Trivy installer from `main` (moving target)  
   **Location:** Step 6  
   **Status:** Solved — Trivy pinned to `0.70.0`, downloaded from a specific release and verified via official checksums.

4. [High] gitleaks & osv-scanner binaries without checksum/signature  
   **Location:** Steps 4 & 5  
   **Status:** Solved — gitleaks pinned to `8.30.1` and verified via `gitleaks_8.30.1_checksums.txt`; osv-scanner pinned to `v2.3.8` and verified via `osv-scanner_SHA256SUMS`.

5. [High] osv-scanner download missing `-f`; error body `chmod +x`’d  
   **Location:** Step 5  
   **Status:** Solved — osv-scanner now uses `curl -fsSL` plus checksum verification; a failed download or mismatched checksum aborts before install.

6. [Medium] Tools pinned to “latest” (bun, gitleaks, osv-scanner, trivy, pip packages)  
   **Location:** Steps 1, 4, 5, 6, 3  
   **Status:** Solved for all auto-installed tools except bun: gitleaks `8.30.1`, osv-scanner `v2.3.8`, Trivy `0.70.0`, and pip deps (pre-commit `4.6.0`, semgrep `1.163.0`, PyYAML `6.0.2`) are pinned. Bun remains “latest” via vendor installer (conscious exception).

7. [Medium] `rm -rf .git` and broad `find + sed` without verifying CWD  
   **Location:** Step 10; “Renaming project files”  
   **Status:** Solved — added `ensure_template_root` to verify expected structure and template name before any renames or `rm -rf .git`.

8. [Medium] `bun install` and `pip install` run arbitrary lifecycle scripts  
   **Location:** Steps 3 & 7  
   **Status:** Known, consciously accepted supply-chain risk. Mitigations: pinned dependency versions (JS + pip), strong vulnerability scanning (osv-scanner, Trivy, npm audit) and SAST (semgrep), plus Python 3 auto-install removed from the script.

9. [Medium] `sudo apt-get install` without `apt-get update`  
   **Location:** Step 2  
   **Status:** Solved — script no longer runs `apt-get` or `sudo`; Python 3 is treated as a user-installed prerequisite with documented commands.

10. [Low] Unauthenticated GitHub API calls (`curl -s`)  
    **Location:** Steps 4 & 5  
    **Status:** Solved — removed all GitHub API usage; tools fetched from pinned release URLs with `curl -fsSL` and checksum verification.

11. [Low] PATH prepended with `$HOME/.bun/bin` and `$HOME/.local/bin`  
    **Location:** Steps 1 & 6  
    **Status:** Solved — script no longer prepends these directories. `~/.local/bin` is only appended to PATH for the current shell, and hooks resolve tools from `PATH` or `~/.local/bin` explicitly.

12. [Low] No umask set; `backend/.env` inherits default permissions  
    **Location:** Step 8  
    **Status:** Known, low-risk in the intended single-user dev context. Could be tightened with `chmod 600 backend/.env` if multi-user scenarios are a concern; currently left as theoretical.

13. [Low] Script deletes itself at the end  
    **Location:** Step 12  
    **Status:** Solved — self-deletion removed; `install.sh` remains in the repo for audit. A CycloneDX tooling SBOM (`docs/tooling-bom.cdx.json`) documents all dev/security tools and versions.
