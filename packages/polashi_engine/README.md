# polashi_engine

The rules of Polashi in pure Dart. No UI, no networking, no timers.

- `startGame` deals the roles.
- `applyAction` takes the state, a player and what they want to do, and returns
  the next state or throws a `RuleViolation`.
- `PlayerView.of` is what one player may see. It is the only thing the host
  sends to other phones. `GameState` holds every secret and stays on the host.

## Rules

- 5 to 10 players. First side to three missions, except that green must also
  survive Mir Zafar's guess.
- A team needs more than half the votes. A tie is a rejection, and five
  rejections in one round give red the game.
- One betrayal fails a mission, or two in round 4 with 7 or more players.
- Only reds can betray.
- Mir Madan, Mohonlal, Mir Zafar and Ghosheti Begum are always in play. Ray
  Durlov joins at 7 players and Umichad at 10.

| Role | Is shown |
|---|---|
| Mir Madan | The reds, except Ray Durlov |
| Mohonlal | Mir Madan and Ghosheti Begum, but not which is which |
| Mir Zafar, Ghosheti Begum, Ray Durlov | Each other |
| Everyone else, including Umichad | Nothing |

## Tests

```bash
dart test
```
