# reach

Brings two people who play together to each other: an invite as a link, a door that only invited devices
pass, and the way between them. They meet at a relay and data flows over it at once. A direct way is
looked for beside it, and taken when an answer has come back over it.

**Nobody has audited this.** Blood's `std.crypto` is unaudited, and so is what is built on it here and in
[`wire`](../wire). Do not trust it with anything that would hurt to lose.

`Host` and `Guest` have no socket, clock or random source. `Live`, `Tunnel` and `resolve_relay` are the thin part that has:
one thread, one IPv4 UDP socket, DNS lookup for `host:port` relays, and the game's own TCP connections, one stream for each. The loop of a program
is four lines:

```blood
live.hear { from, bytes, now => host.receive(from, bytes, now, wall) }
live.pump(mut host.node)
live.say { mut out, now => host.send(mut out, now) }
live.wait(host.due(live.now))?
```

Beside the game the two programs have one more stream, the talk, for whatever they have to say to each other. The game
does not wait for it. A guest begins it with `open_talk`, a host allows it with `Config.talks`, and both use `hear_talk`,
`talk_room`, `say` and `end_talk` between `pump` and `say`. `talk.blood` says how a stream shows what it is for.

What happened is in `node.events`, who waits for a yes or no in `door.knocks`, and why a guest is out in
`node.over`. The formats are at the top of `invite.blood`, `road.blood`, `door.blood` and `peer.blood`.

## Who can do what

- **The link is the key to the door.** Whoever has it can knock. It holds the host's public key and a secret,
  and no address.
- **A device that was let in** shares a secret of its own with the host, which both make from the invite's.
  It comes back unasked, also after the invite is spent. `Host.block` shuts it out, whatever link it has.
- **The relay** sees both addresses, when and how much, and nothing of what is said. It cannot let anyone in,
  and cannot take a room from its host.
- **A stranger** costs the host one hash. No state is kept for them, and no answer is larger than what they sent.
- **A friend you connect to directly learns your internet address**, and the ones you have at home. They are told
  by you, sealed, and only after they were let in. With `hidden` nothing goes directly, and they are not told.
- **A friend who means harm** can end their own session. Seven of them can have us hold up to 53 MiB. One can
  have us look for them at addresses that are not theirs, two new ones a second after a first 15.

## Limits

| | |
| --- | --- |
| Friends at once | 7 |
| Connections of one friend at once | 4, and the talk. The game needs one, and one more to look at the list of worlds |
| Invites, known devices, waiting knocks | 16, 256 (blocked entries are never evicted; `try_block` reports when full), 8 |
| Knocks looked into | 16 a second, and 16 more from those who returned a cookie |
| A direct way that is dead | Noticed after 3 seconds. The relay has it from there and nothing is lost |
| A friend who is gone without a goodbye | Missed after 30 seconds |
| Added to a carried packet | 5 bytes |

Between two programs on one Windows 11 PC, a small message went there and back through the tunnel in 2.2 to 2.8 ms on
the direct way, against 0.1 ms without it, and 150 MB at 21 to 41 MB/s each way at once, over either way. Much of the added time is Windows,
which ends a short sleep half a ms late.

Not here: IPv6 between friends (the formats have room for it), asking the router for a port, TCP where UDP is
blocked, and packets larger than 1,200 bytes. Two routers that use a new port for each address, or one of them
and one that only lets known ports in, find no direct way. A device whose clock was set back is turned away
until its clock passes the time of its last visit.

## Tested

- A host, guests, the relay and four kinds of routers in a simulated world, in `relay/world_tests.blood`: a direct
  way where the routers allow one and the relay where not, a way that dies in the middle of a transfer, friends
  whose address changes, a relay that restarts, loss, delay and disorder. Every byte is checked.
- Recordings, forgeries and noise at every entry, floods of knocks, and friends who lie in sealed packets.
- Streams for things nobody knows, too many of them, and first bytes that come late.
- The game beside a talk of 167 KB and of three times that, on a known road of 15 ms: a small message of the game's took
  16.1 ms at most instead of 15.0, and 500 KB took 47.5 ms at most instead of 45.0.
- A game and a world on real sockets, in `relay/live_tests.blood`.

```sh
blood test reach
blood test relay
```
