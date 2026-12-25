# ligament

Play in a friend's Minecraft world by a link, and play it with the same mods. Written in
[Blood](https://github.com/anomalyco/blood) for [Marrow](https://marrowmc.com).

The two computers connect directly when they can. When they cannot, a small relay carries their packets, encrypted from
end to end. Nobody opens a port or rents a server for the game.

**Nobody has audited the crypto in this**, and it has not been used between two real homes yet. There is no public relay.

| Package | What it is |
| --- | --- |
| [`ligament`](ligament/README.md) | The program with `host` and `join`. Start here to try it. |
| [`relay`](relay/README.md) | The small server that introduces two people. |
| [`reach`](reach/README.md) | Invites, the direct way and the relay's, as a library. |
| [`together`](together/README.md) | The pack that friends follow, and what a change to it means, as a library. |
| [`share`](share/share.blood) | Joins `reach` and `together`, for a launcher. |
| [`wire`](wire/README.md) | The handshake, and streams over datagrams, as a library. |

[DESIGN.md](DESIGN.md) says how they fit together and which rules are settled. [AGENTS.md](AGENTS.md) says how to work here.

## Build and test

Install Blood 0.0.22, then from here:

```sh
blood build ligament.main --release --opt s -o out/ligament
blood build relay.main --release --opt s -o out/relay
blood test
```

The release builds and all tests run on Windows and Linux x86-64. macOS and arm64 have not been tried.

## License

[MIT](LICENSE)
