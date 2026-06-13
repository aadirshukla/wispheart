# WISP prompts for Codex (OpenAI CLI)

This directory mirrors the Claude Code `wisp` plugin's operator commands as Codex prompts, plus an `AGENTS.md` carrying the WISP project rules.

## Contents

| File | Purpose |
|------|---------|
| `AGENTS.md` | Project rules — repo layout, hard rules, build/test, ESP32 firmware on Windows, witness verification |
| `prompts/wisp-start.md` | Onboarding — Docker demo / repo build / live ESP32 |
| `prompts/wisp-flash.md` | Build + flash ESP32 firmware (8MB / 4MB) |
| `prompts/wisp-provision.md` | Provision WiFi creds + sink IP + channel/MAC overrides |
| `prompts/wisp-app.md` | Run a sensing application (presence / vitals / pose / sleep / MAT / point cloud) |
| `prompts/wisp-train.md` | Train / evaluate / publish a model (incl. GPU on GCloud) |
| `prompts/wisp-advanced.md` | Multistatic / tomography / cross-viewpoint / field-model / mesh-security |
| `prompts/wisp-verify.md` | Run the trust pipeline + pre-merge checklist |

Prompt parity with the Claude Code plugin is enforced by `plugins/wisp/scripts/smoke.sh` (every `commands/<name>.md` must have a matching `codex/prompts/<name>.md`).

## Install

**Per-user prompts** — copy the prompt files into Codex's prompt directory:

```bash
mkdir -p ~/.codex/prompts
cp plugins/wisp/codex/prompts/*.md ~/.codex/prompts/
# now in the codex TUI:  /wisp-start   /wisp-flash   /wisp-app   /wisp-train   /wisp-verify   /wisp-advanced
```

**Project rules** — point Codex at the `AGENTS.md`. Codex auto-discovers an `AGENTS.md` at the repo root and in the working directory; either symlink it or copy it:

```bash
ln -s plugins/wisp/codex/AGENTS.md AGENTS.md          # repo root (if you don't already have one)
# — or, if a root AGENTS.md exists, append the relevant sections from plugins/wisp/codex/AGENTS.md
```

**Config (optional)** — to keep prompts in-repo instead of `~/.codex/prompts`, add to `~/.codex/config.toml`:

```toml
# Codex reads prompts from ~/.codex/prompts by default; symlinking keeps them versioned with the repo:
#   ln -s "$PWD/plugins/wisp/codex/prompts" ~/.codex/prompts/wisp   (then prompts appear as /wisp/wisp-start, etc.)
```

## Notes

- The Codex mirror is the **operator-facing subset** — the seven `/wisp-*` commands. The Claude Code plugin additionally ships skills (`wisp-quickstart`, `wisp-hardware-setup`, `wisp-configure`, `wisp-applications`, `wisp-model-training`, `wisp-advanced-sensing`, `wisp-cli-api`, `wisp-mmwave`, `wisp-verify`) and agents (`wisp-onboarding-guide`, `wisp-config-engineer`, `wisp-training-engineer`) that have no Codex equivalent — their content is folded into `AGENTS.md` and the prompt files.
- On Windows, ESP-IDF firmware builds go through the Python-subprocess pattern documented in `CLAUDE.local.md` (Git Bash / MSYS2 is not supported by ESP-IDF v5.4). Default ESP32 serial port: **COM8**.
