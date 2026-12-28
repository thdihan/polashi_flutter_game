# polashi_session

Hosts and joins Polashi games over a local network, on top of
`polashi_engine`. No internet, accounts or server.

```dart
// Host
final host = HostSession.create(hostName: 'Nadia', store: store);
final server = await LanServer.start(host);
final code = server.codeFor((await localAddresses()).first); // K7QX2-MP9TA
final me = host.joinAsHost();

// Everyone else
final me = joinGame(JoinCode.tryParse(input)!, name: 'Rafi', token: token);
```

Both sides then draw `me.state` and call `me.act(...)`.

- **The host decides everything.** After each change it sends every phone its
  own complete `PlayerView`, so a missed update does no harm.
- **Seats belong to tokens.** Keep the token from `newToken()` in app storage
  and pass it again to return to the same seat, even after an app restart.
- **Phones reconnect by themselves** until the host ends the game.
- **The host can restart.** `HostSession.resume(store)` reopens the last game.
  If the host's address has changed, players enter the new code with their old
  token.
- `suspend()` pauses a game for later. `end()` finishes it for everyone and
  deletes the save.

Traffic on the local network is not encrypted. The code keeps strangers out of
the lobby, but someone skilled on the same Wi-Fi could read the messages.

## Tests

```bash
dart test
```
