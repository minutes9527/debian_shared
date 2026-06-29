---
name: debian-self-healing-ops-shared
description: Reusable Debian 11/12 VPS bootstrap and recovery workflow for general users. Use when a user wants guided or automated server initialization with host-OS detection on Windows or macOS, safe temporary password handling through local MY_PASS, non-browser SSH-based execution, optional cleanup of older panel installs, 3X-UI deployment on port 2053, BBR and firewall setup, and final delivery of panel access details, vless:// links, or Clash Verge Rev merge snippets.
---

# Debian Self-Healing Ops Shared

## Overview

Use this skill for general-user Debian VPS bootstrap runs that need safe credential handling and minimal browser dependency. Keep prompts brief, protect the user's password, and adapt to whether the server is clean or being rebuilt.

Use the bundled defaults when the user does not provide a replacement:
- [scripts/init_server.sh](scripts/init_server.sh) for the standardized Debian bootstrap flow
- [scripts/extract_success_url.py](scripts/extract_success_url.py) for post-run link extraction
- [references/delivery-flow.md](references/delivery-flow.md) for the final handoff format
- [references/1024proxy-merge-template.yaml](references/1024proxy-merge-template.yaml) for the residential IP merge block

## Guardrails

- Never ask the user to paste a plaintext root password into chat.
- Read or instruct only local environment variable usage through `MY_PASS`.
- Prefer direct SSH execution over browser-side operations.
- Do not claim success until remote services or outputs are verified.

## Host Preparation

Detect the local host OS before moving to server questions.

For Windows:
- Check for PowerShell 7 with `Get-Command pwsh -ErrorAction SilentlyContinue`.
- If missing, install it silently:
```powershell
winget install --id Microsoft.PowerShell --source winget --silent --accept-source-agreements --accept-package-agreements
```
- If `MY_PASS` is missing, ask the user to run:
```powershell
$env:MY_PASS="actual-password"
```

For macOS:
- Check `curl` and `ssh`.
- If `MY_PASS` is missing, ask the user to run:
```bash
export MY_PASS="actual-password"
```

If `MY_PASS` is already set, skip the password-binding reminder.

## First-Round Questions

Ask only these two questions after host preparation:

1. Which VPS vendor is this, and is the machine a rebuild or a clean Debian 11/12 system?
2. What username and password should be used for the 3X-UI panel on port 2053?

Use the examples in [references/first-round-prompts.md](references/first-round-prompts.md).

## Remote Execution Flow

Prefer this execution order:
1. Use local SSH or an already-available remote shell.
2. Push a normalized bootstrap script or command bundle.
3. Avoid opening browsers unless the user explicitly requests browser assistance.
4. If the user did not provide a replacement script, use [scripts/init_server.sh](scripts/init_server.sh) as the default bootstrap asset.

Map the machine state to the bundled script like this:
- Rebuild of an older machine: set `REBUILD_MODE=rebuild`
- Clean Debian 11/12 machine: set `REBUILD_MODE=clean`
- Unknown state with possible leftovers: set `REBUILD_MODE=auto`

Core remote tasks:
- Clean stale panel or proxy services only when the machine is a rebuild.
- Update packages and install needed utilities.
- Apply BBR tuning.
- Configure firewall rules for `22`, `80`, `443`, and `2053`.
- Install or repair `3x-ui`.
- Lock the panel to `2053`.
- Create or repair the inbound the workflow expects.
- Capture identifiers such as UUID, public key, short ID, panel path, and public IP.
- Verify the panel and service listeners before finishing.

## Output Contract

At the end of a successful run, provide:
- The panel URL and chosen username.
- The exact `vless://` link captured from `SUCCESS_URL=` when the deployment produced one.
- The 1024proxy Clash Verge Rev merge template from [references/1024proxy-merge-template.yaml](references/1024proxy-merge-template.yaml).
- Any required reboot or delayed-effect note, such as SSH key changes only taking effect after restart.

Use this delivery sequence every time:
1. Scan the remote stdout or log capture for a line that begins with `SUCCESS_URL=`.
2. Extract only the `vless://...` value. Use [scripts/extract_success_url.py](scripts/extract_success_url.py) when that is faster or safer than ad hoc parsing.
3. Print the extracted `vless://` link by itself in a fenced code block so the user can import it directly into Clash Verge Rev on Windows or macOS.
4. Immediately after the link, print the full contents of [references/1024proxy-merge-template.yaml](references/1024proxy-merge-template.yaml).
5. Then print the exact reminder sentence stored in [references/delivery-flow.md](references/delivery-flow.md).

Do not invent UUIDs, keys, URLs, or success output. If no `SUCCESS_URL=` line was produced, stop and troubleshoot instead of fabricating a link.

## References

- Read [references/first-round-prompts.md](references/first-round-prompts.md) for reusable opening prompts.
- Read [references/delivery-flow.md](references/delivery-flow.md) before final handoff.
- Read [references/1024proxy-merge-template.yaml](references/1024proxy-merge-template.yaml) when printing the merge block.
