# together

One pack, one owner, and friends who follow it. This package decides what a change means, what the button says and what
the launcher does next. It opens no socket, no file and no clock: bytes and the time go in, bytes and a `Stage` come out.

## The rules it keeps

- **Nothing installs by itself.** Files are fetched at `Stage.Get`, and only a press leads there. A press answers the one
  pack that was shown. If the owner has put out another since, it is refused and the new change is shown.
- **One change is one click.** Ten mods the owner added are one revision, and three revisions a friend missed are one
  change.
- **The game restarts only when it has to.** The launcher says for each mod whether it can be swapped in while the game
  runs. One that cannot, or that nobody knows about, makes the whole change a restart. So does a mod that reaches outside
  the game or asks for more than it did, a removed mod, an older version and another Minecraft.
- **The owner's word is not taken.** A pack holds the id, version, side and one hash of each mod's source and assets. The
  ready-built files the registry adds for each system do not count, so friends on Windows and Linux agree. Names, sizes and
  permissions come from the follower's own registry, and a mod that differs there cannot be pressed.
- **A player's own mods are never lost.** Marrow turns away a player whose mods for both sides differ from the host's, so
  only client mods stay in the game beside the pack. The others are named and set aside, and `to_own` brings them back.

## A friend, from the invite to the world

```blood
// Alex has a world with JEI. The key is 32 random bytes that Alex keeps, the id is 16 more. `sams_key` is the one
// that Sam was let in with, which `reach` knows as `Peer.who`.
let jei = Mod.new("jei", "1.2.0", "client", [Layer { kind: "code", blake3: "ab12", size: 9_000 }])
let h = Host { pack: Pack.new(key, id, "Alex's pack", "26.4.1", [jei.clone()])? }
let line = Line.new(sams_key)
h.turn(.Open)

// Sam opens the invite. Bytes go both ways until nobody has any left.
let sam = Guest.new("Sam", .None)
let wire = std.bytes.Bytes.new()
sam.meet()
while sam.send(mut wire) {}
assert line.receive(mut h, wire)
wire.clear()
while line.send(h, mut wire) {}
assert sam.receive(wire, now) && sam.stage(now) is .Offer

// Sam's launcher looks the mods up itself and shows one button.
let mine = Mine {}
let facts: Vec<Fact> = [Fact { mod: jei.clone(), reaches_out: false, left: 9_000 }]
let .Some(f) = sam.follow else { fail Refused {} }
let c = f.change(mine, facts)
let hash = c.hash
assert sam.button(c, false, { id => id.clone() }) == .Some("Join: adds jei")
assert c.line({ id => id.clone() }) == "adds jei; downloads 1 MB"

// The click, the download, the game.
assert sam.press(c, now) && sam.stage(now) is .Get
sam.ready(hash, now)
assert sam.stage(now) is .Join
sam.joined()
assert sam.stage(now) is .Play
```

Keep `Guest.follow` on disk: `Pack.signed` holds a whole pack and `Pack.read` takes it back.

## What the launcher does

Ask for `stage` again after anything happened, and also as time passes.

| Stage | What to do |
| --- | --- |
| `Meeting` | Say that the pack is on its way. |
| `Offer` | Show `button` and `line`. `without` says what happens to a player in the world who does not press. |
| `Behind` | The same. The world went on with mods Marrow checks for, so they may drop out of it. |
| `Get` | Fetch and check every file of `follow.seen`, then call `ready` with its hash. Call `rest` if it fails. |
| `Wait` | Nothing. The game starts when the world opens, for up to 15 minutes. |
| `Join` | Close the game if it runs, start it with `follow.mods(extras)` into the world, then call `joined`. |
| `Swap` | Swap those same mods into the running game, then call `joined`, or `rest` if Marrow refuses. |
| `Play` | Nothing. |
| `Split` | The owner said two things that do not fit, as after an old backup. Ask, then `settle` or leave. |

On a press, first copy the worlds if `needs_backup` says so, and add `outside` to the mods the player trusts. Call `rest`
when the player closes the game or drops out, `lost` when the stream ends and `meet` when there is a new one. To leave,
throw the `Follow` away, after `to_own` if they want to keep a copy.

[`ligament`](../ligament) carries the talk over a session of `reach`, and calls `meet` and `lost`.

For the owner, `Pack.next` makes the revision, `Follow { seen: next, have: .Some(h.pack) }.change(..)` says what it means,
and `publish` puts it out once they pressed and the game starts with it or has swapped it in. `take` only marks a
suggestion: the launcher adds the mod to the owner's pack, with whatever else it needs.

`Fact.asks` is for the launcher to fill in: what the new version may do, by the registry's `caps`, that the one on this
computer may not. The button and the line then say so.

`Fact.live` is false unless the launcher knows better. Today Marrow swaps mods for `marrow dev` and not for players, so
until it does, leave it false and every change is a restart.

## Limits

| What | At most |
| --- | --- |
| Mods in a pack | 1,023 |
| A name, id or version | 64 bytes |
| A pack | 167,036 bytes |
| Suggestions of one friend without an answer | 8, however often they come back |
| Suggestions the owner keeps | 64, each with 8 names |

A suggestion belongs to the key a friend was let in with. The name beside it is only what they call themselves, and two
may use the same. Whoever lets in every device that has the link lets one person in with many keys, and those together can
fill the list.

A split cannot be seen by somebody who missed the revisions in between: only the very next one is held to the hash of the
one before.

BLAKE3 and Ed25519 are the standard library's, which nobody outside has audited, and neither has this.

## Numbers

| Mods | Signed pack |
| --- | --- |
| 10 | 690 bytes |
| 100 | 5,617 bytes |
| 1,000 | 55,703 bytes |

A mod costs 35 bytes and its id and version, which come to 19 bytes on average in the test's pack of 100. On a Windows PC,
working out what changed between two packs of 1,000 mods with 100 updates took 0.37 ms in the median, and reading and
checking a pack of 1,000 took 0.56 ms (`blood bench together`).

```sh
blood check
blood lint
blood test together
blood test together -k "every friend ends" --seeds 0:1000 --release
```
