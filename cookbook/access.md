# Add Cloudflare Access Protection

## Context

Use this when the tunneled hostname exposes a sensitive UI, admin panel, agent workspace, or app token prompt. Tunnel and DNS make the hostname reachable; Access adds the identity gate.

## Input

- **HOSTNAME**, for example `craftagents.example.com`
- **ALLOWED_EMAIL**, for example `user@example.com`

## Steps

### 1. Choose the Correct Application Type

In Cloudflare Zero Trust, choose:

```text
Access -> Applications -> Add an application -> Self-hosted and private
```

If the UI asks for destination type, choose **Public DNS** for a browser hostname like `craftagents.example.com`. Use **Private destinations** for WARP/private-network IPs or internal-only hostnames.

### 2. Create the Application

Use:

```text
Application name: <human name>
Application domain: <hostname>
```

Do not include `https://` or a port in the domain field.

### 3. Create the Allow Policy

Use:

```text
Action: Allow
Include: Emails
Email: <allowed-email>
```

Leave the default deny behavior in place for everyone else.

### 4. Optional Service Auth

Add Service Auth only if automation or a CLI client must bypass browser identity. Treat service tokens as secrets and never print them.

### 5. Understand the CLI Boundary

`cloudflared tunnel login` can create named tunnels and DNS routes. The `cloudflared access` subcommands are mostly client-side helpers; they do not create Access applications or policies from the login cert. Use the Zero Trust dashboard or Cloudflare API tokens for that.

## Done

Report whether Access is configured and the expected browser flow:

```text
Cloudflare Access login -> app's own login/token gate -> app UI
```
