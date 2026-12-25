# ligament

Lets a friend into your Minecraft world by a link, and tells them which mods it is played with.

**Nobody has audited the crypto in this.** Play with people you know.

## Build it

Install Blood 0.0.22. On Windows it also needs the Visual Studio Build Tools with C++. Then, from the top of
the repository:

```sh
blood build ligament.main --release --opt s -o out/ligament      # out/ligament.exe on Windows
blood build relay.main --release --opt s -o out/relay
```

## Use it

There is no public relay yet, so someone has to run one that both of you can reach, and both have to say where:

```sh
./out/relay --port 4433
```

Open your world to LAN in Minecraft, which shows you a port, and give it here (`--relay` takes either a hostname like `relay.marrowmc.com:443` or an IPv4 address):

```sh
./out/ligament host --port 54321 --relay 192.0.2.1:4433
```

It prints a link. Your friend runs this, and is told what to type in Minecraft:

```sh
./out/ligament join "https://marrowmc.com/join#..." --relay 192.0.2.1:4433
```

You are asked before anyone new comes in. Whoever you let in once is not asked about again.

## Say which mods you play with

Marrow turns away a player whose mods differ from the host's. Write yours into a text file, say `pack.txt`:

```
name Alex's pack
game 26.4.1
mod bloodstream 0.0.1 client
layer code 3818a1996bd5db5663357cbc68305fdb6b26af0777bbd29a9f78238d2f1995db 66371
```

A mod is its id, version and side. Under it goes a line for each layer that `https://marrowmc.com/registry/v1/mods/ID.json`
lists for that version: its `kind`, `blake3` and `size`. Layers whose kind begins with `clot-` may be left out. Then
add `--pack pack.txt` to `ligament host`.

Your friend's window shows what a launcher would show them, each time it changes:

```
The host plays "Alex's pack", revision 1, for Minecraft 26.4.1.
Stage:  Offer
Button: Join: adds bloodstream
Line:   adds bloodstream
```

They press the button by typing `y` and Enter. **Nothing is installed.** What this program leaves to the launcher:

- It asks no registry, so it cannot say what a mod may do, how much there is to download, or whether the mod is there.
- It fetches no mod and starts no game. After a yes it says so and stops there. Your friend installs the mods themselves.
- It does not keep the pack or the yes for the next time, and does not connect again by itself.
- It has no way to suggest a mod, and does not show you what a friend's launcher suggests.

When you change the list, start your world again with the new mods, type `p` and Enter to put it out, and `o` and Enter
once the world is open. Your friends see one change, however much you edited.

`pack.txt.signed` appears beside the list. It holds the key that proves the pack is yours, and the newest revision. Keep it
to yourself, and keep it: without it your friends' launchers take the next list for somebody else's.

## Good to know

- **You and who you play with connect directly when possible, and then see each other's internet address.**
  With `--always-relay` on either side everything stays on the relay. To hide your own address, use it yourself.
  Whoever runs the relay sees both addresses in any case.
- `ligament.keys` holds this device's key and the devices you know. `--keys FILE` puts it somewhere else. Keep it to
  yourself.
- `--open` lets everyone in who has the link, without asking.
- A link works until you close the program. For a friend you let in, it works after that too.
- Close it with Ctrl+C, and your friends are told at once. If the computer or its network just stops, they notice after
  30 seconds.
- To try it on one PC, use `127.0.0.1:4433` as the relay and another `--keys` file for each side.

## For a launcher

The package [`share`](../share/share.blood) joins `together` to `reach`: an `Owner` beside a `reach.Host`, a `Follower` beside a `reach.Guest`, and one
call in the loop, after `pump` and before `say`. Neither touches a socket, a file or a clock.

```blood
live.pump(mut guest.node)
follower.turn(mut guest.node, live.now)
live.say { mut out, now => guest.send(mut out, now) }
```

`follower.guest` is the `together.Guest` to ask for its `stage`. When the way to the host is lost, dial again with a new
`reach.Guest` and go on with the same `Follower`: it tells `together` what happened, and keeps the pack, the yes to it and
the suggestions. A host sets `reach.Config.talks`, or no friend can ask for its pack.

## Tested

An owner and friends with the real sessions and the real relay between them, on a simulated road: joining, by the direct
way and by the relay alone, a pack of 1,023 mods in the middle of the game, a connection that breaks, friends and hosts who
talk nonsense, one friend who comes back ten times with new suggestions, and a road that loses 5 in 100.

```sh
blood test ligament
```
