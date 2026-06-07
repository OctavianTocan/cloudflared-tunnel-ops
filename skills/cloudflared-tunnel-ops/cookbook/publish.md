# Publish a Localhost Service Through a Named Tunnel

## Context

Use this when a local origin such as `http://127.0.0.1:19100` needs a clean public HTTPS/WSS hostname without opening inbound VPS ports.

## Input

- **TUNNEL_NAME**, for example `craft-agents`
- **HOSTNAME**, for example `craftagents.example.com`
- **ORIGIN_URL**, for example `http://127.0.0.1:19100`

## Steps

### 1. Verify the Origin Is Local and Healthy

```bash
curl -fsSI "$ORIGIN_URL"
ss -H -ltnp | rg '127\.0\.0\.1|LISTEN'
```

If the app is bound to `0.0.0.0`, stop and either rebind it to loopback or get explicit user approval for public-origin exposure.

### 2. Create a Named Tunnel

List first to avoid duplicates:

```bash
cloudflared tunnel list
```

Create only if needed:

```bash
cloudflared tunnel create "$TUNNEL_NAME"
```

Record the UUID and credential JSON path. Do not print credential JSON content.

### 3. Route DNS

```bash
cloudflared tunnel route dns "$TUNNEL_NAME" "$HOSTNAME"
```

Expected result says a CNAME was added and names the tunnel ID.

### 4. Write System Config

Use `/etc/cloudflared/config.yml` for a host-level systemd service:

```yaml
tunnel: <tunnel-uuid>
credentials-file: /etc/cloudflared/<tunnel-uuid>.json
metrics: 127.0.0.1:20241

ingress:
  - hostname: <hostname>
    service: <origin-url>
  - service: http_status:404
```

Copy the tunnel credential from `/root/.cloudflared/<uuid>.json` to `/etc/cloudflared/<uuid>.json` with mode `0600`.

Validate before installing:

```bash
cloudflared --config /etc/cloudflared/config.yml tunnel ingress validate
```

### 5. Install and Start Systemd Service

```bash
cloudflared service install
systemctl status cloudflared --no-pager
journalctl -u cloudflared -n 120 --no-pager
cloudflared tunnel info "$TUNNEL_NAME"
```

Healthy output includes multiple registered tunnel connections and `systemctl` shows `active (running)` and `enabled`.

### 6. Configure Browser-Facing WebSocket URLs When Needed

If the origin app reports its own WebSocket URL to browsers, set its public WebSocket URL to `wss://<hostname>`.

For Craft Agents specifically:

```bash
CRAFT_WEBUI_WS_URL=wss://<hostname>
CRAFT_WEBUI_SECURE_COOKIE=true
```

Recreate Docker containers that use `--env-file`; plain `docker restart` does not reload env-file changes.

## Done

Report tunnel name/UUID, hostname, origin URL, config path, service state, and whether the app has been updated to return the public `wss://` URL.
