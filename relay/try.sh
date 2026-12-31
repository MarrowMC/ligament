#!/usr/bin/env bash
# Plays through a relay for a moment, to see that it works: a pretend world, a host, a guest and a pretend game, all
# on this computer, with everything between them sent by the relay.
#
#     relay/try.sh relay.marrowmc.com:443
#
# It takes out/ligament and python3. What MIDWAY holds is run in the middle of the game, such as a restart.
set -euo pipefail
relay=${1:?usage: relay/try.sh ADDRESS:PORT}
orig=$PWD
ligament=$(realpath "${LIGAMENT:-out/ligament}")
dir=$(mktemp -d)
trap 'kill $(jobs -p) 2> /dev/null || true; rm -rf "$dir"' EXIT
cd "$dir"

# Waits until a file has a line like this, or says what it has instead.
wait_for() {
    for _ in $(seq 100); do
        if grep -qs "$2" "$1"; then return; fi
        sleep 0.2
    done
    echo "The relay at $relay does not work. After 20 seconds the $1 says:"
    cat "$1"
    exit 1
}

python3 -c '
import socket
s = socket.create_server(("127.0.0.1", 0)); print(s.getsockname()[1], flush=True)
c, _ = s.accept()
with c, c.makefile("rb") as r:
    for line in r: c.sendall(b"world:" + line)' > world &
wait_for world .
"$ligament" host --relay "$relay" --port "$(cat world)" --open --always-relay --keys host.keys 2> host < /dev/null &
wait_for host 'https://'
link=$(grep -o 'https://marrow[^ ]*' host)
"$ligament" join "$link" --relay "$relay" --always-relay --keys guest.keys 2> guest < /dev/null &
wait_for guest 'localhost:'
ORIG="$orig" MIDWAY=${MIDWAY:-true} python3 -c '
import os, socket, subprocess, sys, time
c = socket.create_connection(("127.0.0.1", int(sys.argv[1]))); c.settimeout(30)
r = c.makefile("rb")
def ask(what):
    at = time.time(); c.sendall(what + b"\n")
    said = r.readline()
    if said != b"world:" + what + b"\n": sys.exit(f"The world said {said}.")
    return (time.time() - at) * 1000
ask(b"first")
times = sorted(ask(b"%d" % n) for n in range(20))
subprocess.run(os.environ["MIDWAY"], shell=True, check=True, cwd=os.environ["ORIG"])
after = ask(b"last")
print(f"The relay works. A message went there and back in {times[10]:.0f} ms, and the last one in {after:.0f} ms.")' "$(grep -o 'localhost:[0-9]*' guest | cut -d: -f2)"
