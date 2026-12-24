# ligament

Lets a friend into your Minecraft world by a link.

**Nobody has audited the crypto in this.** Play with people you know.

## Build it

Install Blood 0.0.21. On Windows it also needs the Visual Studio Build Tools with C++. Then, from the top of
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

Open your world to LAN in Minecraft, which shows you a port, and give it here:

```sh
./out/ligament host --port 54321 --relay 192.0.2.1:4433
```

It prints a link. Your friend runs this, and is told what to type in Minecraft:

```sh
./out/ligament join "https://marrowmc.com/join#..." --relay 192.0.2.1:4433
```

You are asked before anyone new comes in. Whoever you let in once is not asked about again.

## Good to know

- **You and who you play with connect directly when possible, and then see each other's internet address.**
  With `--always-relay` on either side everything stays on the relay. To hide your own address, use it yourself.
  Whoever runs the relay sees both addresses in any case.
- `ligament.keys` holds this device's key and the devices you know. `--keys FILE` puts it somewhere else. Keep it to
  yourself.
- `--open` lets everyone in who has the link, without asking.
- A link works until you close the program. For a friend you let in, it works after that too.
- Close it with Ctrl+C. Your friends notice after 30 seconds.
- To try it on one PC, use `127.0.0.1:4433` as the relay and another `--keys` file for each side.
