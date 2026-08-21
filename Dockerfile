# This does NOT build raccha.ai's server. The real service is closed-source
# and already running at https://raccha.ai. This container exists only so
# directories that require a runnable Dockerfile for introspection checks
# (e.g. Glama) have something to build and run: a thin reverse proxy onto
# the real, live, remote MCP endpoint.
#
# ce-caddy, not nginx: fleet-standard hardened base (ce-base underneath —
# non-root, setuid-stripped, security-patched), and ce-otel is already
# wired into its entrypoint, so OTel activates for free the moment
# OTEL_EXPORTER_OTLP_ENDPOINT is set at runtime — no separate tracing setup
# needed. See Caddyfile for why it's not set by default here.
FROM ghcr.io/continuous-engineering/ce-caddy:latest
COPY Caddyfile /etc/caddy/Caddyfile
EXPOSE 8080
