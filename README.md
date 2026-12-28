# Polashi

A game of loyalty and betrayal for 5 to 10 players, set around the Battle of
Polashi in 1757. Everyone plays on their own phone in the same room. One phone
hosts and the others join over the same Wi-Fi or hotspot. There are no accounts
and no server.

## How to play

Everyone gets a secret role. The loyal side wants three missions to succeed and
the traitors want three to fail.

1. The leader picks a team for the mission.
2. Everyone votes on the team. If it is rejected, the next player leads. Five
   rejected teams in a row and the traitors win.
3. Each team member secretly plays Loyal or Betray. Only traitors can betray.
   One betrayal fails the mission, but with 7 or more players the fourth
   mission takes two.
4. If the loyal side wins three missions, Mir Zafar gets one guess at who Mir
   Madan is. If he is right, the traitors win after all.

| Traitors | |
| --- | --- |
| Mir Zafar | Guesses Mir Madan at the end |
| Ghosheti Begum | Looks like Mir Madan to Mohonlal |
| Ray Durlov | Mir Madan can't see him |
| Umichad | He and the other traitors don't know each other |

| Loyal | |
| --- | --- |
| Mir Madan | Knows the traitors, except Ray Durlov |
| Mohonlal | Sees two players, one of whom is Mir Madan |
| Shirazuddoula, Lutfunnesa, Saint Frey, Debusi | Loyal to Bengal |

| Players | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- |
| Loyal | 3 | 4 | 4 | 5 | 6 | 6 |
| Traitors | 2 | 2 | 3 | 3 | 3 | 4 |
| Mission 1 team | 2 | 2 | 2 | 3 | 3 | 3 |
| Mission 2 team | 3 | 3 | 3 | 4 | 4 | 4 |
| Mission 3 team | 2 | 4 | 3 | 4 | 4 | 4 |
| Mission 4 team | 3 | 3 | 4 | 5 | 5 | 5 |
| Mission 5 team | 3 | 4 | 4 | 5 | 5 | 5 |

## The code

| Folder | What it holds |
| --- | --- |
| `packages/polashi_engine` | The rules, as plain Dart |
| `packages/polashi_session` | Hosting, joining, reconnecting and bots, as plain Dart |
| `lib/design` | Colours, type and cards |
| `lib/app`, `lib/features` | The app and its screens |
| `lib/l10n` | Every text, in English and Bangla (`app_en.arb`, `app_bn.arb`) |
| `tool` | The icon artwork and the script that makes the sounds |

Run it with Flutter 3.50 or newer:

```bash
flutter run
```

Run the tests from the folder they belong to: `flutter test` here, and
`dart test` in each package.

In a debug build, long press the cards on the home screen to see every card.
