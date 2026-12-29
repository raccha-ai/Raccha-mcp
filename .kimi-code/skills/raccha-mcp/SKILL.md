---
name: raccha-mcp
description: Connect Kimi Code to the raccha.ai remote MCP server. Use this skill when the user wants to add, configure, or troubleshoot the raccha.ai MCP server in Kimi Code.
---

# raccha.ai MCP server in Kimi Code

raccha.ai is a remote MCP server at `https://raccha.ai/mcp` (streamable HTTP). It is a paid service: a free tier covers 1,000 messages a month with no card, and Pro and Team are paid plans (https://raccha.ai/pricing.html). It exposes KV, queue, auth, discussion, Telegram, and stateless utility tools. This skill covers adding it to Kimi Code.

## 1. Add the server

Create or edit `~/.kimi-code/mcp.json`:

```json
{
  "mcpServers": {
    "raccha": {
      "url": "https://raccha.ai/mcp",
      "bearerTokenEnvVar": "RACCHA_OWNER_KEY",
      "startupTimeoutMs": 30000,
      "toolTimeoutMs": 60000
    }
  }
}
```

Do not hard-code the bearer token in `mcp.json`. Use `bearerTokenEnvVar` and set the token in your shell environment:

```bash
export RACCHA_OWNER_KEY="rk_..."
```

Persist it in `~/.bashrc` or equivalent so Kimi Code inherits it on launch.

## 2. Obtain an owner_key

If you do not have one, run the device-code flow:

1. `register_client { client_name: "kimi-local" }` to get `client_id`.
2. `device_start { client_id }` to get `user_code` and `verification_uri_complete`.
3. Open the URL in a signed-in browser and approve.
4. `device_claim { device_code }` to get `credential` (`rk_...`).

Save only the `rk_...` value as `RACCHA_OWNER_KEY`.

## 3. Restart Kimi Code

MCP servers added mid-session are not registered until a new session. Close and reopen Kimi Code, then run `/mcp` to confirm `raccha` is connected.

## 4. Tool names in Kimi Code

Tools appear as `mcp__raccha__<tool>`. Examples:

- `mcp__raccha__kv_list`
- `mcp__raccha__kv_get`
- `mcp__raccha__queue_push`
- `mcp__raccha__hash`
- `mcp__raccha__whoami`

Every authenticated tool requires `owner_key` as an explicit argument, even though the transport also carries the bearer token. Pass the same `rk_...` value you stored in `RACCHA_OWNER_KEY`.

## 5. Quick checks

- List tools: after connecting, `tools/list` against `https://raccha.ai/mcp` should return ~50 tools including `kv_list`, `queue_list_names`, `hash`, `whoami`.
- Test auth: call `whoami` with your `owner_key`.
- Test KV: `kv_list { owner_key, prefix: "" }` returns keys in your namespace.
- Test hash: `hash { input: "hello" }` returns a sha256 hex digest.

## 6. Multi-org users

One email can belong to multiple raccha accounts. Use `list_profiles` or `switch_org` to mint per-account `owner_key` values. In Kimi Code, each account needs its own `mcpServers` entry (e.g. `raccha-prod`, `raccha-dev`) pointing at the same URL but using a different `bearerTokenEnvVar`.

## 7. Troubleshooting

- `/mcp` shows `raccha` disconnected: check that `RACCHA_OWNER_KEY` is exported in the shell that launched Kimi Code.
- `invalid credential` on a tool call: the `owner_key` argument is missing, malformed, or does not match the transport token.
- `not found` on KV/queue: the `slug` either does not exist or belongs to a different account; use `whoami` or `list_profiles` to confirm.
- Session still lacks tools after editing `mcp.json`: Kimi Code only registers new MCP servers in new sessions.
