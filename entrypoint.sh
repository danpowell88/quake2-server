#!/bin/sh
# Prepare /q2 from the image (never overwriting your configs), link the game data, run q2ded.
set -eu
Q2=/q2
mkdir -p "$Q2/baseq2" "$Q2/ctf"
cp -f /opt/q2-template/q2ded "$Q2/q2ded"
cp -f /opt/q2-template/baseq2/game.so "$Q2/baseq2/game.so"
cp -f /opt/q2-template/ctf/game.so "$Q2/ctf/game.so"
[ -e "$Q2/baseq2/server.cfg" ] || cp /opt/server.cfg "$Q2/baseq2/server.cfg"
# Link pak*.pak (any case) and maps/ from /gamedata/<mod> into /q2/<mod>.
for mod in baseq2 ctf; do
  for f in /gamedata/$mod/*; do
    [ -e "$f" ] || continue
    n=$(basename "$f" | tr 'A-Z' 'a-z')
    case "$n" in pak*.pak|maps|players|*.pkz) ln -sfn "$f" "$Q2/$mod/$n" ;; esac
  done
done
if [ ! -e "$Q2/baseq2/pak0.pak" ]; then
  echo "No baseq2/pak0.pak under /gamedata (mount your Quake II baseq2 folder at /gamedata/baseq2)." >&2
  exit 1
fi
if [ "$GAME" = ctf ] && [ ! -e "$Q2/ctf/pak0.pak" ]; then
  echo "GAME=ctf needs ctf/pak0.pak under /gamedata/ctf." >&2
  exit 1
fi
# Yamagi joins the command line without quoting, so values with spaces go through a generated cfg.
GDIR="$Q2/$GAME"; mkdir -p "$GDIR"
printf 'set hostname "%s"\n' "$(printf %s "$HOSTNAME" | tr -d '"')" > "$GDIR/docker.cfg"
cd "$Q2"
# -portable keeps configs and logs in /q2 instead of ~/.yq2
exec ./q2ded -portable +set dedicated 1 +set deathmatch 1 +set game "$([ "$GAME" = baseq2 ] && echo "" || echo "$GAME")" \
  +set port "$PORT" +set maxclients "$MAXCLIENTS" +exec server.cfg +exec docker.cfg ${EXTRA_ARGS} +map "$START_MAP"
