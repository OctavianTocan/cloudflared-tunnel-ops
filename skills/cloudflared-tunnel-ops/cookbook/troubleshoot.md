# Troubleshoot Cloudflared Tunnel Setups

## Context

Use this for Cloudflare 403/502/1033 responses, DNS route mistakes, Access login surprises, WebSocket errors, or localhost origin failures.

## Steps

### 1. Separate Edge, Tunnel, and Origin

Run:

```bash
curl -sSI "https://$HOSTNAME" | sed -n '1,40p'
cloudflared tunnel info "$TUNNEL_NAME"
systemctl status cloudflared --no-pager
journalctl -u cloudflared -n 160 --no-pager
curl -fsSI "$ORIGIN_URL"
```

Classify the failure:

- Cloudflare HTML challenge or Access page: edge is reachable; check Access policy.
- 1033 or tunnel unavailable: check tunnel connector and DNS route.
- 502: check ingress config, origin URL, and local app listener.
- Origin works locally but public fails: check Cloudflare route/DNS/Access.

### 2. Fix Insecure WebSocket Errors

Browser error:

```text
Failed to construct 'WebSocket': An insecure WebSocket connection may not be initiated from a page loaded over HTTPS.
```

Root cause: the app loaded over `https://` is trying to connect to `ws://`.

Fix the app's browser-facing WebSocket config to `wss://<hostname>`. For Craft Agents:

```bash
CRAFT_WEBUI_WS_URL=wss://<hostname>
CRAFT_WEBUI_SECURE_COOKIE=true
```

If the app runs in Docker with `--env-file`, recreate the container rather than only restarting it.

### 3. Fix Access App Type Confusion

Use **Self-hosted and private** for the application category. For a browser hostname, choose **Public DNS** if asked for destination type. Do not choose **Private destinations** unless the target is a private IP/internal hostname reached by WARP/private networking.

### 4. Fix Credentials and Secret Exposure

Do not print:

- `/root/.cloudflared/cert.pem`
- tunnel credential JSON files
- Cloudflare API tokens
- app login tokens
- Access service tokens

If a token appears in logs, rotate it before declaring the setup safe.

### 5. Fix Config Reload Mistakes

`cloudflared service install` reads `/etc/cloudflared/config.yml`. After changing that file:

```bash
cloudflared --config /etc/cloudflared/config.yml tunnel ingress validate
systemctl restart cloudflared
journalctl -u cloudflared -n 120 --no-pager
```

After changing Docker `--env-file`, recreate the app container.

## Done

Report the root cause, the layer it belonged to, the fix, and the verification command that proves it.
