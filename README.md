# quake2-server

Docker image for a Quake II deathmatch server: [Yamagi Quake II](https://github.com/yquake2/yquake2) 8.70 `q2ded` with its deathmatch game module, plus the official [CTF](https://github.com/yquake2/ctf) module, all built from source.

**No game data is included.** Mount your Quake II `baseq2` folder (with `pak0.pak`, and `pak1.pak`/`pak2.pak` if you have them) read-only at `/gamedata/baseq2`. For CTF, also mount a `ctf` folder with its `pak0.pak` at `/gamedata/ctf` and set `GAME=ctf`.

- Runs as an unprivileged user and needs no capabilities.
- `/q2` holds the server tree. Binaries are refreshed from the image on start; `baseq2/server.cfg` is created only if missing.
- GitHub Actions builds `ghcr.io/danpowell88/quake2-server:latest` on every push and weekly.

## Run

```sh
docker run -d --name quake2 -p 27910:27910/udp \
  -v /path/to/quake2/baseq2:/gamedata/baseq2:ro -v /path/to/q2-data:/q2 \
  --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e HOSTNAME="My Quake II server" ghcr.io/danpowell88/quake2-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `27910` | UDP port |
| `HOSTNAME` | `Quake II` | Server name |
| `GAME` | `baseq2` | `baseq2` (deathmatch) or `ctf` |
| `START_MAP` | `q2dm1` | First map |
| `MAXCLIENTS` | `16` | Player slots |
| `EXTRA_ARGS` | | Extra `+set`/`+exec` arguments |
