---
name: raccha-mcp
description: Connect to and authenticate with the raccha.ai MCP server with zero prior information. Use this skill whenever you need to use raccha.ai tools (KV, queue, stats, Telegram, utilities) on behalf of a user.
type: prompt
whenToUse: Any task that requires calling raccha.ai MCP tools — KV storage, queues, stats, Telegram, or stateless utilities — especially when no raccha credentials are configured yet.
---

# raccha.ai MCP — Zero-Info Onboarding

This skill lets you connect to raccha.ai's MCP server and obtain credentials without asking the user for endpoints, client IDs, or pre-shared secrets. Everything is discoverable from `https://raccha.ai`.

## Discovery

Before connecting, read the server's discovery document:

```
GET https://raccha.ai/.well-known/mcp
```

It returns the Official MCP Registry `server.json` shape. The field you need is `remotes[0].url`, which is `https://raccha.ai/mcp` (streamable HTTP).

## Connect to the MCP server

Use streamable HTTP transport against `https://raccha.ai/mcp`.

## Onboard a new user/device

If the user does not already have a raccha.ai `owner_key`, run the DCR + device-code flow end to end over MCP. Do not ask the user for secrets; only ask them to confirm the client name and to approve the browser prompt.

### 1. Register this client

Call the MCP tool:

```json
{
  "name": "register_client",
  "arguments": {
    "client_name": "<descriptive name, e.g. Kimi Desktop — Shree>"
  }
}
```

Save the returned `client_id`. There is no client_secret.

### 2. Start a device-code sign-in

Call:

```json
{
  "name": "device_start",
  "arguments": {
    "client_id": "<client_id from step 1>"
  }
}
```

The response contains:

- `user_code` — short human-readable code, e.g. `ABCD-1234`
- `verification_uri` — `https://raccha.ai/device.html`
- `verification_uri_complete` — the same URL with the user code pre-filled
- `device_code` — opaque polling token
- `interval` — minimum seconds between polls (respect it)
- `expires_in` — total lifetime of the code in seconds

Show the user:

> Open `https://raccha.ai/device.html?user_code=ABCD-1234` in a browser where you are already signed in, confirm the code, and approve the request.

Do not proceed until the user confirms they have approved or denied.

### 3. Claim the credential

Poll the MCP tool:

```json
{
  "name": "device_claim",
  "arguments": {
    "device_code": "<device_code from step 2>"
  }
}
```

Wait at least `interval` seconds between calls. Handle the RFC 8628 error vocabulary returned as tool errors:

- `authorization_pending` — keep polling
- `slow_down` — increase the wait interval
- `access_denied` — user rejected; stop
- `expired_token` — code expired or already claimed; start over

On success the response contains:

- `credential` — the bearer secret (`rk_...` owner_key or `ak_...` access_key)
- `credential_type` — `owner_key` or `access_key`
- `account_id`, `slug`, `label`

Store the credential securely (e.g. project `.secrets/kimi-credentials.env`, mode 600). The credential is returned exactly once.

## Existing user

If the user already has an `owner_key` or `access_key`, use it directly. Pass it as the `owner_key` argument to every tool that requires auth.

## Auth rules

- `register_client` and `device_start` are unauthenticated.
- `device_claim` is unauthenticated but requires the matching `device_code`.
- All other raccha tools require a valid `owner_key` argument.
- An `owner_key` grants full access to its account. An `access_key` is scoped to the roles it was issued with.

## Common tools

| Tool | Purpose |
|------|---------|
| `kv_put` / `kv_get` | Namespace-scoped JSON key/value storage |
| `queue_push` / `queue_pop` | Namespace-scoped FIFO queues |
| `stats` | Account counts |
| `telegram_pair_code` / `telegram_send` | Telegram bot integration |
| `jwt_decode`, `hash`, `cert_inspect`, `ip_cidr` | Stateless utilities, no auth required |
| `whoami` | Confirm which account an `owner_key` belongs to |

## Errors

- `unknown client_id — register it first via POST /register` — call `register_client` before `device_start`.
- `missing credential` / `invalid credential` — the `owner_key` is missing, malformed, revoked, or belongs to a different account.
