# Design

Playing Marrow together: one link opens a friend's world, and one person's change to the pack reaches everybody. No
server to rent, no port to open, no account of ours.

## Packages

| Package | Does | May touch |
| --- | --- | --- |
| `wire` | The handshake, and streams over datagrams between two people | nothing (`caps: []`) |
| `reach` | Invites, finding each other, the direct way and the way through the relay | sockets, clock, random |
| `relay` | The small server: introduces two people, and carries their packets if nothing else works | sockets, clock, random |
| `together` | The pack that everyone follows | nothing (`caps: []`) |
| `share` | What joins `reach` and `together`, for a launcher | what `reach` may |
| `ligament` | The program: `host` and `join` | sockets, clock, random, files, terminal |

The launcher (another repo) uses `reach`, `together` and what joins them. Nothing here draws anything or knows
Minecraft's protocol.

## Two things a player can do

- **Send a copy.** A pack link as it is today. The friend owns what they get, and later changes never touch it. It is the
  launcher's own code and not in this repo.
- **Play together.** A live pack with one owner. Friends follow it, may suggest mods, and can turn it into a
  copy of their own at any time. They keep their own client-only mods. Marrow turns away a player whose other mods differ
  from the host's, so those are set aside while they follow the pack, by name, and come back when they stop.

## Rules that are settled

1. **Nothing installs by itself.** Marrow's registry forbids it. A change is offered on the click people make anyway:
   "Restart and join: adds Mekanism". One click per change, never two. A mod that newly reaches outside the game, a removed
   mod and an older version are named on their own.
2. **Players send each other no files.** Only which mod, which version and its hash travel. Files come from the registry.
3. **Only the owner's changes count.** They are signed. Friends' suggestions wait for the owner's click.
4. **The game restarts only when it has to.** Minecraft fixes its blocks, items and entities as it starts, so a change to
   those needs a restart. A change that is only code can be swapped in while the world stays open, once Marrow offers that
   to players and not just to `marrow dev`. Whether a mod can be swapped is a fact the launcher hands in. If nobody knows,
   the answer is a restart. The click is the same either way.
5. **A world is backed up before a mod is removed or goes back a version.**
6. **Start through the relay, move to the direct way without a pause.** The relay can be told not to carry the game at all,
   and then the two wait for the direct way, and are told plainly if there is none.
7. **The relay reads nothing.** It sees addresses, sizes and times. It keeps nothing on disk.
8. **An invite never holds an address.** The direct way shows two friends each other's address, so a player can choose to
   always go through the relay.

## The road

`wire` numbers and seals packets without knowing which way they go, so the same session runs over both ways at once and a
packet that takes both is dropped the second time. The first byte of a datagram says what it is:

| First byte | What | Whose |
| --- | --- | --- |
| 1, 2, 3 | Handshake: first message, answer, cookie | `reach` |
| 4 | A session's packet | `wire` |
| 5 | A probe of one way, and its echo, under keys of their own derived from the session's | `reach` |
| 16 to 31 | To and from the relay | `reach` and `relay`, defined once in `reach` |

The handshake is `Noise_IKpsk2_25519_ChaChaPoly_BLAKE2s`: the invite names the host's key and holds the secret that is the
`psk`. A device that was let in once gets a secret of its own and is not asked about again.

Only the guest opens streams, and the first byte of each says what it is for: 1 is a connection of the game's, 2 is the
talk, where the two programs speak to each other beside it. A session has one talk, and today it carries `together`. A
stream for anything else, a second talk and one the host does not want are given up one by one, and the session goes on.
The talk waits for the game's streams on both sides and leaves a quarter of the window free, so the game does not wait for
a pack. `reach` does not know what is said in it, `together` does not know what carries it, and `share` joins the two.

## How it is written

- A core takes bytes and the time and gives back bytes and the next time. Sockets, clocks and random numbers live in one
  thin file per package. The cores have `caps: []` in spirit even where the package has more.
- What a stranger sends can never trap, allocate without a bound or make us send more than we got. What a friend sends can
  end the session, and nothing else.
- Time is `now: u64` in nanoseconds. There are no global values.
- Tests are sentences, seeded, and run on a simulated road. A claim in a README has a test.
- Comments say why, in plain words, and only where the code cannot.
- Small. When in doubt, leave it out and say so.
- Blood's crypto has not been audited. That is said wherever it matters.
- No names of AI models or tools anywhere: not in code, docs, commit messages or trailers.
- No em dashes. No number that was not measured. No made-up picture of something that does not exist yet.
- Dependencies have a permissive licence and a pinned version. Whoever clones this can build it from the README alone.
- Nothing that could surprise a player is on until they turn it on or are told in plain words.
