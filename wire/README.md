# wire

An encrypted session between two people who know each other's keys: a handshake, and ordered, reliable
streams both ways over datagrams that may be lost, doubled, late or forged.

**Nobody has audited this.** Blood's `std.crypto` is unaudited, and so is the handshake written here on
top of it. Do not trust it with anything that would hurt to lose.

`wire` has no socket, clock or random source. Its owner hands it what arrived and the time, and asks what
to send and when to come back:

```blood
while s.send(mut out, now) {
    // one datagram: send it, then clear `out`
}
let wake = s.due(now)       // nothing to do before this, if nothing arrives and nothing is written
s.receive(datagram, now)    // true means whoever sent it holds the key
s.stands(now)               // once false, it stays false
```

- `Dial` and `Knock` are the two sides of `Noise_IKpsk2_25519_ChaChaPoly_BLAKE2s`. They give `Keys`, once.
- `Session` is what follows. `open`, `write`, `finish`, `read` and `drop` work on streams by their number.
- A stream the other side gave up shows as `Flow.Gone` and holds its place until its owner calls `drop`.
- A stream opened with `bulk` waits for all others, and gets nothing while they fill the road. It leaves a quarter
  of the window free, so that the others need not wait for it. This goes for what this side sends. The other side
  says so for its own with `set_bulk`.
- Call `leave` and then `send` until it is false, or the keys stay in memory with the session.

## A packet

All numbers are small end first.

| Bytes | |
| --- | --- |
| 4 | `4, 0, 0, 0` |
| 4 | The number the receiver gave this session in the handshake |
| 8 | The packet's own number, counted from 0. It is also the cipher's nonce, so it is never used twice |
| up to 1,168 | Frames, sealed. The seal covers the 16 bytes above too |
| 16 | The tag |

| Frame | | After its first byte |
| --- | --- | --- |
| 0 | Padding | |
| 1 | Arrived | newest packet u64, microseconds since it came u32, runs u8, then for each run, newest first: gap u32, length u32 |
| 2, 3 | Data; 3 if the stream ends with it | stream u16, place u64, length u16, bytes |
| 4 | Room | stream u16, u64: the place they may send up to |
| 5 | Given up | stream u16 |
| 6 | Are you there | |
| 7 | Goodbye | |

The side that dialled opens the even streams, the other the odd ones. Losses, waiting and speed follow RFC
9002 with its NewReno. What differs: the first wait for an answer is shorter, doubling stops after three
times, and the window stops doubling early when answers begin to take longer. While nothing is missing, one
acknowledgement answers up to eight packets, but none waits longer than 5 ms.

## Limits

| | |
| --- | --- |
| A datagram | 1,200 bytes |
| Streams | 32 opened at once from both sides, 64 held. Each side can open 32,767 in a session |
| Waiting in a stream | 512 KiB to send, 1 MiB to be read. A friend who fills every stream makes us hold 64 MiB |
| Holes in a stream | 1,024. What would make more counts as lost and is sent again |
| Packets whose fate is open | 8,192 |
| Late packets | Refused if older than the last 64 runs of arrived ones |
| Silence | 30 seconds ends it. A packet goes at least every 15 |

A session does not change its keys. Dial again for new ones. A first message can be recorded and sent again,
so its payload has to say what makes it new.

## Tested

- The handshake, byte for byte against the published vectors of the cacophony project, and refused with any
  byte changed.
- Random lives: two people open, write, finish, read slowly, give up and fall idle over a road that loses up
  to 40 in 100, doubles, reorders, narrows and changes. Every byte arrives in order, every stream ends on both
  sides, nothing stays behind, and `due` never asks for a call that has nothing to do.
- Friends who send nonsense, or lies in well-formed frames, under a clock that jumps. Nothing traps, and what
  they can make us hold or compute is bounded.
- A settled session allocates nothing, and an idle one weighs less than 8 KiB.

```sh
blood test wire
blood bench
```
