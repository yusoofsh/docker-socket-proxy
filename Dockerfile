# syntax=docker/dockerfile:1

# Pin the current upstream master tree and build its Dockerfile contents
# directly so the ACLs and entrypoint cannot drift from the source branch.
FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS source

ADD https://github.com/Tecnativa/docker-socket-proxy/archive/1d2966298e83ca5253e1b95b54e9cf6d081855af.tar.gz /tmp/source.tar.gz
RUN echo '9ec0035edafe5dea7900b2f22cdf805a06d9862dbc1a329a0a12ac73bb09fde9  /tmp/source.tar.gz' | sha256sum -c - \
	&& mkdir -p /src \
	&& tar -xzf /tmp/source.tar.gz --strip-components=1 -C /src

FROM haproxy:3.5-alpine@sha256:41d4b184a81d499ecd2fbb5cd3e268a7c93d7c0a4398c26133e1efada4766cd4

EXPOSE 2375
ENV ALLOW_RESTARTS=0 \
	ALLOW_STOP=0 \
	ALLOW_START=0 \
	AUTH=0 \
	BUILD=0 \
	COMMIT=0 \
	CONFIGS=0 \
	CONTAINERS=0 \
	DISABLE_IPV6=0 \
	DISTRIBUTION=0 \
	EVENTS=1 \
	EXEC=0 \
	GRPC=0 \
	IMAGES=0 \
	INFO=0 \
	LOG_LEVEL=info \
	NETWORKS=0 \
	NODES=0 \
	PING=1 \
	PLUGINS=0 \
	POST=0 \
	SECRETS=0 \
	SERVICES=0 \
	SESSION=0 \
	SOCKET_PATH=/var/run/docker.sock \
	SWARM=0 \
	SYSTEM=0 \
	TASKS=0 \
	VERSION=1 \
	VOLUMES=0

COPY --from=source /src/system_files/usr/local/bin/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
COPY --from=source /src/system_files/usr/local/etc/haproxy/haproxy.cfg.template /usr/local/etc/haproxy/haproxy.cfg.template
USER root
RUN apk add --no-cache 'libcrypto3>=3.5.8-r0' 'libssl3>=3.5.8-r0' \
	&& touch /var/lib/haproxy/server-state

LABEL org.opencontainers.image.source="https://github.com/yusoofsh/docker-socket-proxy" \
	org.opencontainers.image.revision="1d2966298e83ca5253e1b95b54e9cf6d081855af" \
	io.yusoofsh.upstream.revision="1d2966298e83ca5253e1b95b54e9cf6d081855af"

CMD ["haproxy", "-f", "/tmp/haproxy.cfg"]
