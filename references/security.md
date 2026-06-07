# Cloudflared Tunnel Security Notes

- A Cloudflare Tunnel route makes a hostname reachable from Cloudflare's edge. It does not, by itself, create a user identity gate.
- Use Cloudflare Access for sensitive UIs and admin surfaces.
- Keep origins on `127.0.0.1` or another intentionally private bind whenever possible.
- Prefer named tunnels for durable services. Quick tunnels are useful for demos, not stable hostnames.
- Do not print or commit tunnel credential JSON, origin certs, API tokens, app tokens, or service auth tokens.
- Use `wss://` for browser-facing WebSocket URLs when the page loads over `https://`.
- Recreate Docker containers after env-file changes; Docker restart does not reload `--env-file`.
