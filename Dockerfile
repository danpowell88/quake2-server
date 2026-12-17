# Quake II dedicated server: Yamagi Quake II q2ded + deathmatch game module + official CTF, from source.
# No game data is included.
ARG YQ2_VERSION=QUAKE2_8_70
ARG CTF_VERSION=CTF_1_13

FROM debian:trixie-slim AS build
ARG YQ2_VERSION
ARG CTF_VERSION
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates git make gcc libc6-dev && \
    rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${YQ2_VERSION}" https://github.com/yquake2/yquake2.git /src/yq2 && \
    make -C /src/yq2 -j"$(nproc)" WITH_CURL=no WITH_OPENAL=no WITH_SDL3=no server game
RUN git clone --depth 1 --branch "${CTF_VERSION}" https://github.com/yquake2/ctf.git /src/ctf && \
    make -C /src/ctf -j"$(nproc)"
RUN mkdir -p /out/baseq2 /out/ctf && \
    cp /src/yq2/release/q2ded /out/q2ded && \
    cp /src/yq2/release/baseq2/game.so /out/baseq2/game.so && \
    cp /src/ctf/release/game.so /out/ctf/game.so

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Quake II dedicated server (Yamagi)" \
      org.opencontainers.image.source="https://github.com/danpowell88/quake2-server"
RUN useradd -r -u 10001 -m -d /home/q2 -s /usr/sbin/nologin q2 && mkdir -p /q2 && chown q2:q2 /q2
COPY --from=build /out /opt/q2-template
COPY entrypoint.sh server.cfg /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=27910 \
    HOSTNAME="Quake II" \
    GAME=baseq2 \
    START_MAP=q2dm1 \
    MAXCLIENTS=16 \
    EXTRA_ARGS=""
# /q2: server tree (configs, logs) - persisted. /gamedata: read-only baseq2 (and optional ctf) with the pak files.
VOLUME ["/q2"]
USER q2
EXPOSE 27910/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
