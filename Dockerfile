# This does NOT build raccha.ai's server. The real service is closed-source
# and already running at https://raccha.ai. This container exists only so
# directories that require a runnable Dockerfile for introspection checks
# (e.g. Glama) have something to build and run: a thin reverse proxy onto
# the real, live, remote MCP endpoint.
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 8080
