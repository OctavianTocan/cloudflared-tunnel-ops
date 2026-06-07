# Cloudflared Tunnel Ops

> A practical agent skill and Codex plugin for exposing localhost services through Cloudflare Tunnel with clean HTTPS/WSS hostnames and optional Zero Trust Access gates.

## What It Does

This skill teaches agents how to install `cloudflared`, authenticate Cloudflare accounts, create named tunnels, route DNS hostnames, configure systemd services, add Cloudflare Access protection, and debug common tunnel/WebSocket failures. It is built from a real VPS setup where a local Craft Agents server was exposed at a clean Cloudflare hostname without opening inbound ports.

## Structure

```text
.
├── SKILL.md
├── cookbook/
├── references/
├── scripts/
├── skills/cloudflared-tunnel-ops/
└── .codex-plugin/plugin.json
```

The root `SKILL.md` makes the repository installable with `npx skills`. The `.codex-plugin/plugin.json` and `skills/` copy make it usable as a local Codex plugin.

## Commands

| Command | Purpose |
| --- | --- |
| `/cloudflared-tunnel-ops install` | Install `cloudflared` and complete browser login. |
| `/cloudflared-tunnel-ops publish` | Create a named tunnel, DNS route, service config, and systemd service. |
| `/cloudflared-tunnel-ops access` | Add the matching Cloudflare Access app/policy through the dashboard. |
| `/cloudflared-tunnel-ops verify` | Verify tunnel health, hostname behavior, WebSocket URL config, and local-only exposure. |
| `/cloudflared-tunnel-ops troubleshoot` | Diagnose 403s, 502s, DNS issues, or insecure WebSocket errors. |

## Installation

```bash
npx skills add OctavianTocan/cloudflared-tunnel-ops
```

Manual global install:

```bash
mkdir -p ~/.agents/skills
cp -R . ~/.agents/skills/cloudflared-tunnel-ops
```

## Usage

```text
/cloudflared-tunnel-ops install
/cloudflared-tunnel-ops publish craftagents.example.com -> http://127.0.0.1:19100
/cloudflared-tunnel-ops access
/cloudflared-tunnel-ops verify
```

## License

MIT
