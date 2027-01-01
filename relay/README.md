# relay

Lets two friends find each other, and carries their game when no direct way is found. It listens on one UDP
port, keeps nothing on disk and says no address in what it prints.

**Nobody has audited this**, nor the crypto of Blood that it uses. What it carries is sealed between the two
friends. The relay cannot read it, but it does see their addresses, when they play and how much they send.

## Run it

With Blood 0.0.29, from the top of the repository:

```sh
blood build relay.main --release --opt s -o out/relay      # out/relay.exe on Windows
./out/relay --port 4433
```

| | |
| --- | --- |
| `--port N` | The UDP port, 443 if not said |
| `--rate KB` | What each link may carry in a second, both ways together, 2000 if not said |
| `--no-carry` | Only bring friends together. Friends without a direct way are told so |

There is no key to keep. A new one is made at each start, and hosts are back within seconds.

## Run it for others

It takes a Linux x86-64 server with systemd and glibc 2.34 or newer, such as Ubuntu 22.04 or Debian 12. Build `out/relay` there, or take
it from `ligament-linux-x86_64`, which each run of the CI workflow keeps:

```sh
sudo install -m 755 out/relay /usr/local/bin/ligament-relay
sudo install -m 644 relay/ligament-relay.service /etc/systemd/system/
sudo systemctl enable --now ligament-relay
```

- Open UDP port 443 in the server's firewall and in the provider's.
- Give the name one `A` record, straight to the server. A proxy for websites in front of it carries no UDP of ours, and
  with two servers behind one name a host and a guest could each ask another.
- What `--rate` allows is for each link. There is no limit for all of them together, so mind what the server's traffic costs.
- If other machines are in the same subnet as the server, say `IPAddressDeny=` and that subnet, such as `192.0.2.0/24`, under
  `[Service]` in `sudo systemctl edit ligament-relay`. Nobody plays from there, and 5,000 packets a second that only claim to be
  from machines there that do not exist held the relay up for 3 seconds at a time.
- To see that it works, run `relay/try.sh NAME:443` from another network, with `out/ligament` built. It plays through the relay for
  a moment and says how long a message took.

To update, install the new file and `sudo systemctl restart ligament-relay`. Who plays directly does not notice, and who plays
over the relay stands still for a few seconds.

The [Deploy relay](../.github/workflows/deploy.yml) workflow updates `/usr/local/bin/ligament-relay` on `relay.marrowmc.com` and
restarts `ligament-relay` after CI passes on `main` (or on manual dispatch from `main`), then checks it with `relay/try.sh`.
It runs in the `production` environment using `RELAY_SSH_KEY` and `RELAY_KNOWN_HOSTS`; `ligament-relay.service` is installed once
on the server and is not deployed by the workflow.

## How it works

A host holds a room, named by a hash of its public key. A guest who has an invite can work out that name and
asks for a link into the room. From then on whatever one end sends over the link goes to the other, as it is.
The packets are at the top of `reach/road.blood`.

- Nothing is kept, and no answer is larger than the question, until an address has sent back its cookie.
- A room belongs to who has the key behind its name. Whoever has only the link cannot take it.
- A carried packet costs a look at two tables: no hash, no copy, no memory.

## Limits

| | |
| --- | --- |
| Rooms | 16,384 |
| Links into a room | 8 |
| Rooms and links for one address | 64, and new ones at 2 a second after a first 32 |
| Addresses that hold something | 65,536 |
| Silence | 50 seconds ends a room or a link |
| Memory | A link is 56 bytes. With all its tables, a room takes about 400 bytes, 680 with one link and 1,350 with eight |

## Measured

On one Windows 11 PC, over loopback, with the relay, both friends and the test program sharing it: 200 MB went
through at 27 to 70 MB/s, which was 27,000 to 75,000 packets carried in a second at 43 to 82% of one core. The
part without the socket takes 25 ns for a packet.

On a Linux server, with everything on four cores of a Xeon E5-2680 v4, 50 MB went there and back at once at 35 to 55 MB/s
each way, and a small message in 0.7 to 1.1 ms, against 0.2 to 0.3 ms without the tunnel. That is both ways of getting there,
direct and through the relay.

```sh
blood test relay
```
