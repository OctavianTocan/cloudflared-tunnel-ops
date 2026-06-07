# Install and Authenticate Cloudflared

## Context

Use this when `cloudflared` is missing, outdated, or not authenticated on a server that will run a named Cloudflare Tunnel.

## Input

- Server shell access.
- Cloudflare account access in a browser.
- Target zone, for example `example.com`.

## Steps

### 1. Inspect the Host

Check OS, architecture, and whether `cloudflared` is already installed:

```bash
cat /etc/os-release
dpkg --print-architecture 2>/dev/null || uname -m
command -v cloudflared && cloudflared --version || true
```

On Ubuntu/Debian, prefer Cloudflare's official apt repository.

### 2. Install From the Official Apt Repo

```bash
install -d --mode=0755 /usr/share/keyrings
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg \
  -o /usr/share/keyrings/cloudflare-main.gpg
chmod 0644 /usr/share/keyrings/cloudflare-main.gpg
printf '%s\n' \
  'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' \
  > /etc/apt/sources.list.d/cloudflared.list
apt-get update
apt-get install -y cloudflared
cloudflared --version
```

Do not run broad upgrades unless the user asks. If package tooling reports unrelated pending kernel notices, record them but keep the Cloudflared task scoped.

### 3. Authenticate the Account

Start login:

```bash
cloudflared tunnel login
```

Give the user the printed URL. They must open it, log into Cloudflare, and authorize the zone that will own the hostname.

Expected result:

```text
You have successfully logged in.
... saved to: /root/.cloudflared/cert.pem
```

Verify without printing cert contents:

```bash
test -s /root/.cloudflared/cert.pem
ls -l /root/.cloudflared/cert.pem
```

### 4. List Existing Tunnels

```bash
cloudflared tunnel list
```

Reuse an existing tunnel only when the user asks or when it clearly owns the same service. Otherwise create a new named tunnel per app or app family.

## Done

Report the installed `cloudflared` version, cert path, and any existing tunnel names relevant to the next step.
