# polashi_flutter_game

A new Flutter project.

# Cards

- **Red Team**
  - Mir Zafar
    - Gets to deduct who **Mir Madan** is at the end of 5th round
  - Ghosheti Begum
    - Confuses **Mohonlal** from recognizing **Mir Madan**
  - Ray Durlov
    - **Mir Madan** does not know he is red
  - Umichad
    - Does not know who the other reds are
- **Green Team**
  - Mir Madan
    - Knows who the other reds are except **Umichad**
  - Mohonlal
    - Knows that either one of **Ghosheti** or **Mir Madan** is actually **Mir Madan**
  - Saint Frey
  - Shirazuddoula
  - Lutfunnesa
  - Player 10

# Steps

- Assign a card to each player
    - Card distribution:
      ![Card distribution](https://github.com/thdihan/polashi_flutter_game/blob/main/assets/NoOfPlayers.png)
- only show the red team players who they are
  - all other read team players except **Umichad** will know who the others are
- **Mir Madan** will be shown who the red team players except **Ray Durlov** are
- **Mohonlal** will be shown either **Ghosheti Begum** or **Mir madan** is Mir madan
- then the team building phase will begin
- a random player will get to choose the team (how many will form the team is mentioned in the rulebook)
    -Team distribution:
    ![Team distribution](https://github.com/thdihan/polashi_flutter_game/blob/main/assets/NoOfTeamMembers.png)
- other players will chat to decide whether the team should be formed
- then they will get to vote whether the team should be built or not
- if the team is formed then the team members will get to vote either green or red.(the rule for # of cards needed to win is in the rulebook)
- then the game will continue in loop for 5 rounds max
- if green team is in the lead at the end of 5th round **Mir Zafar** will get to deduct who is **Mir Madan**, if he is correct then red team will win otherewise green team will win.
