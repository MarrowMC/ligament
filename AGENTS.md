# Working here

`wire`, `reach`, `together` and `share` are the libraries. The launcher uses them as it finds them, so what a program needs goes into a
library first, and `ligament` and `relay` only read arguments, talk to the person and run the loop.

- `wire`: the handshake, and streams over datagrams. No socket, clock or random source.
- `reach`: invites, the door, the direct way and the relay's. Only `live.blood` and `tunnel.blood` touch a socket.
- `relay`: the small server. `rooms.blood` decides, `main.blood` has the socket.
- `together`: the pack and what a change to it means. No socket, clock, file or random source.
- `share`: joins `reach` and `together` for a launcher, and asks for no disk and no process.
- `ligament`: the program. Its keys on disk go through `read_secret` and `write_secret`, nowhere else.

A protocol takes bytes and the time and gives back bytes and the next time. `wire` and `together` keep `caps: []`.

## Before you commit

With the Blood that `workspace.blood` names:

```sh
blood check --all-errors
blood lint
blood test
blood build ligament.main --release --opt s -o out/ligament
```

## Easy to break

- Bytes on the road, the link and the files on disk are fixed. Programs of two ages have to understand each other.
- A stranger never makes us trap, keep something or send more than we got. A friend can end the session and nothing else. Every list
  that they fill has a limit with a name.
- Text from outside is cleaned or refused where it comes in (`tidy`, `take_text`), before anyone sees it.
- What finishes later says what it was for, by a session's number or a pack's hash, and is dropped if that has passed.
- Every item and field says `pub` or `priv`. `pub` is for another package, and has a `///` that says what the code cannot.
- A fix has a test that fails without it. No number that was not measured, and no em dash.

[DESIGN.md](DESIGN.md) has the rules that are settled.
