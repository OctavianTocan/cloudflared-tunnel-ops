# Verify Tunnel, Access, WebSocket, and Local Exposure

## Context

Use this after creating or changing a Cloudflare Tunnel hostname, Access policy, or app public WebSocket configuration.

## Input

- **HOSTNAME**
- **ORIGIN_URL**
- Optional expected app config path, for example `/api/config`
- Optional expected `wsUrl`, for example `wss://craftagents.example.com`

## Steps

### 1. Verify Cloudflared Service and Tunnel

```bash
systemctl is-active cloudflared
systemctl is-enabled cloudflared
systemctl status cloudflared --no-pager
cloudflared tunnel list
cloudflared tunnel info <tunnel-name-or-uuid>
journalctl -u cloudflared -n 120 --no-pager
```

Healthy tunnel info shows at least one connector and registered edge locations.

### 2. Verify Local Origin

```bash
curl -fsSI "$ORIGIN_URL"
ss -H -ltnp | rg '<origin-port>|cloudflared|:443|:80'
```

The app should listen on `127.0.0.1:<port>` or another intentionally private origin. `cloudflared` metrics should bind to `127.0.0.1`.

### 3. Verify Public Hostname Behavior

```bash
curl -sSI "https://$HOSTNAME" | sed -n '1,30p'
```

Interpretation:

- Cloudflare Access configured: expect a redirect or 403/challenge from Cloudflare before the app.
- No Access configured: expect the app's login page, app redirect, or origin response.
- 502/1033: tunnel or origin routing is broken.

### 4. Verify App WebSocket URL

For apps with a config endpoint, authenticate safely and confirm the browser-facing WebSocket URL is `wss://<hostname>`, not `ws://...` or a localhost URL.

Craft Agents pattern:

```bash
tmp_cookie=$(mktemp)
token=$(awk -F= '/^CRAFT_SERVER_TOKEN=/{print $2}' /path/to/craft-agents.env)
curl -sS -o /tmp/auth.json -w '%{http_code}\n' \
  -c "$tmp_cookie" \
  -H 'content-type: application/json' \
  --data "{\"password\":\"$token\"}" \
  "$ORIGIN_URL/api/auth"
curl -fsS -b "$tmp_cookie" "$ORIGIN_URL/api/config"
rm -f "$tmp_cookie" /tmp/auth.json
```

Do not print the token.

### 5. Verify Browser and Desktop Client

Open:

```text
https://<hostname>
```

Expected browser flow for gated apps:

```text
Cloudflare Access -> app login/token -> app UI
```

For WebSocket desktop clients, use:

```text
wss://<hostname>
```

## Done

Report the hostname, tunnel connector state, local socket surface, Access behavior, and WebSocket URL proof.
