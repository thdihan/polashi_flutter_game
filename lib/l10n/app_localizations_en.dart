// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Polashi';

  @override
  String get you => 'You';

  @override
  String get youInList => 'you';

  @override
  String get leave => 'Leave';

  @override
  String get cancel => 'Cancel';

  @override
  String get join => 'Join';

  @override
  String get host => 'Host';

  @override
  String get subtitle => 'Loyalty and betrayal, 1757';

  @override
  String get yourName => 'Your name';

  @override
  String get nameNeeded => 'Enter a name other players know';

  @override
  String get replaceTitle => 'Replace your saved game?';

  @override
  String get replaceBody =>
      'Hosting a new game deletes the one you paused earlier.';

  @override
  String get keepIt => 'Keep it';

  @override
  String get replace => 'Replace';

  @override
  String get resumeGame => 'Resume your game';

  @override
  String get returnToSeat => 'Return to your seat';

  @override
  String get practice => 'Practice with bots';

  @override
  String get howToPlay => 'How to play';

  @override
  String get settings => 'Settings';

  @override
  String playerCount(int n, int max) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return '$nString of $maxString players';
  }

  @override
  String get atTheTable => 'At the table';

  @override
  String get practiceTable => 'Practice table';

  @override
  String get dragSeats => 'Drag players to match where they sit.';

  @override
  String get hostWillDeal => 'The host will deal when everyone is here.';

  @override
  String get addBot => 'Add a bot';

  @override
  String needPlayers(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Needs $nString more players',
      one: 'Needs 1 more player',
    );
    return '$_temp0';
  }

  @override
  String get deal => 'Deal the cards';

  @override
  String waitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String get noWifi =>
      'No Wi-Fi found. Connect to a network or turn on your hotspot, then come back to this screen.';

  @override
  String get qrLabel => 'QR code for joining';

  @override
  String get shareCode =>
      'Players on this Wi-Fi can scan or type this to join.';

  @override
  String get otherCode => 'Not working? Try another code';

  @override
  String get hostNote => 'Host';

  @override
  String get botNote => 'Bot';

  @override
  String get offlineNote => 'Offline';

  @override
  String removePlayer(String name) {
    return 'Remove $name';
  }

  @override
  String get joinTitle => 'Join a game';

  @override
  String get joinHint => 'Use the same Wi-Fi as the host, or their hotspot.';

  @override
  String get checkCode => 'Check the code on the host’s screen';

  @override
  String get scanCode => 'Scan the code';

  @override
  String get scanTitle => 'Scan to join';

  @override
  String get scanHint => 'Point the camera at the code on the host’s screen.';

  @override
  String get scanWrong =>
      'That isn’t a Polashi code. Try the one on the host’s screen.';

  @override
  String get cameraDenied =>
      'Polashi may not use the camera. Allow it in your phone’s settings, or type the code.';

  @override
  String get cameraMissing =>
      'The camera isn’t available. Type the code instead.';

  @override
  String get typeInstead => 'Type the code instead';

  @override
  String get stopHosting => 'Stop hosting?';

  @override
  String get leaveTitle => 'Leave the game?';

  @override
  String get stopHostingBody =>
      'Pause to pick it up later from this phone, or end it for everyone.';

  @override
  String get leaveBody => 'You’ll go back to the home screen.';

  @override
  String get leaveSeatBody => 'Your seat stays yours, so you can come back.';

  @override
  String get stay => 'Stay';

  @override
  String get endForAll => 'End for all';

  @override
  String get pause => 'Pause';

  @override
  String get connecting => 'Looking for the game';

  @override
  String get connectingHint =>
      'If this takes long, check that you’re on the same Wi-Fi as the host and that their game is open.';

  @override
  String get endedWrongCode => 'That code didn’t work';

  @override
  String get endedWrongCodeBody =>
      'Check the code on the host’s screen and try again.';

  @override
  String get endedVersion => 'Different app versions';

  @override
  String get endedVersionBody =>
      'Everyone needs the same version of Polashi. Update and try again.';

  @override
  String get endedFull => 'The table is full';

  @override
  String get endedFullBody => 'A game holds ten players.';

  @override
  String get endedStarted => 'The game has started';

  @override
  String get endedStartedBody =>
      'Ask the host to let you in before the next one.';

  @override
  String get endedRemoved => 'You left the table';

  @override
  String get endedRemovedBody => 'The host removed you from the lobby.';

  @override
  String get endedReplaced => 'Playing on another device';

  @override
  String get endedReplacedBody => 'Your seat is open somewhere else.';

  @override
  String get endedByHost => 'The host ended the game';

  @override
  String get endedByHostBody => 'Thanks for playing.';

  @override
  String get endedError => 'The game closed';

  @override
  String get endedErrorBody => 'Something went wrong. Try joining again.';

  @override
  String get backHome => 'Back to home';

  @override
  String get reconnecting => 'Lost the host. Reconnecting…';

  @override
  String get saveBroken => 'That saved game can’t be opened.';

  @override
  String get cannotHost =>
      'This phone couldn’t open a game. Check that Wi-Fi is on.';

  @override
  String get notAllowed => 'That move isn’t allowed right now.';

  @override
  String get teamFull => 'The team is full. Tap someone to take them off.';

  @override
  String round(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'Round $nString';
  }

  @override
  String get myRole => 'My role';

  @override
  String get secretRole => 'Your secret role';

  @override
  String waitingForPlayers(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Waiting for $nString players.',
      one: 'Waiting for 1 player.',
    );
    return '$_temp0';
  }

  @override
  String get shieldScreen => 'Shield your screen, then hold the button.';

  @override
  String get ready => 'Ready';

  @override
  String get knowMyRole => 'I know my role';

  @override
  String get holdToLook => 'Hold to look';

  @override
  String get letGo => 'Let go to hide';

  @override
  String get showRole => 'Show my role';

  @override
  String get hideRole => 'Hide my role';

  @override
  String rejectedTeams(int n, int max) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return '$nString of $maxString teams rejected';
  }

  @override
  String get rejectedLabel => 'Rejected';

  @override
  String missionWonLabel(int round) {
    final intl.NumberFormat roundNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String roundString = roundNumberFormat.format(round);

    return 'Mission $roundString succeeded';
  }

  @override
  String missionLostLabel(int round) {
    final intl.NumberFormat roundNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String roundString = roundNumberFormat.format(round);

    return 'Mission $roundString failed';
  }

  @override
  String missionNeedsLabel(int round, int size) {
    final intl.NumberFormat roundNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String roundString = roundNumberFormat.format(round);
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String sizeString = sizeNumberFormat.format(size);

    return 'Mission $roundString needs $sizeString players';
  }

  @override
  String waitingReturn(String names) {
    return 'Waiting for $names to return';
  }

  @override
  String youLead(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'You lead. Tap $nString players for the mission';
  }

  @override
  String picking(String name, int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return '$name is picking $nString players';
  }

  @override
  String get voteOnTeam => 'Vote on this team';

  @override
  String get teamAway => 'The team is on its mission';

  @override
  String get tapMirMadan => 'Tap the player you think is Mir Madan';

  @override
  String get zafarLooking => 'Mir Zafar is looking for Mir Madan';

  @override
  String get seatLeader => 'leader';

  @override
  String get seatPicked => 'picked';

  @override
  String get seatDone => 'done';

  @override
  String get seatOffline => 'offline';

  @override
  String get loyalOnly => 'You can only play Loyal';

  @override
  String get lastChance =>
      'Last chance: if this team is rejected, the traitors win.';

  @override
  String get needsTwo => 'This mission fails only if two players betray it.';

  @override
  String get everyoneVotes => 'Everyone will vote on your team.';

  @override
  String pickMore(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'Pick $nString more';
  }

  @override
  String get callVote => 'Call the vote';

  @override
  String get oneGuess =>
      'You get one guess. Find Mir Madan and the traitors win.';

  @override
  String get pickPlayer => 'Pick a player';

  @override
  String itsName(String name) {
    return 'It’s $name';
  }

  @override
  String get talkItOver =>
      'Talk it over. Who can be trusted with this mission?';

  @override
  String get voteIn => 'Your vote is in.';

  @override
  String get cardIn => 'Your card is in.';

  @override
  String onMission(String names) {
    return 'On the mission: $names.';
  }

  @override
  String get guessPending =>
      'Bengal won three missions, but one guess can undo it all.';

  @override
  String get chooseCard => 'Choose a card';

  @override
  String playCard(String card) {
    return 'Play $card';
  }

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get loyal => 'Loyal';

  @override
  String get betray => 'Betray';

  @override
  String get theVote => 'The vote';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String votesFor(int yes, int no) {
    final intl.NumberFormat yesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String yesString = yesNumberFormat.format(yes);
    final intl.NumberFormat noNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String noString = noNumberFormat.format(no);

    return '$yesString for, $noString against.';
  }

  @override
  String get teamSetsOut => 'The team sets out.';

  @override
  String get crownMoves => 'The crown moves on.';

  @override
  String get theMission => 'The mission';

  @override
  String get missionWon => 'Mission won';

  @override
  String get missionLost => 'Mission lost';

  @override
  String get allLoyal => 'Everyone stayed loyal.';

  @override
  String betrayals(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nString betrayals.',
      one: '1 betrayal.',
    );
    return '$_temp0';
  }

  @override
  String get oneBetrayalSurvived => '1 betrayal, but this mission needed two.';

  @override
  String get zafarPoints => 'Mir Zafar points at';

  @override
  String get madanFound => 'Mir Madan is found';

  @override
  String get madanFoundBody => 'The traitors steal the win.';

  @override
  String get wrongGuess => 'Wrong guess';

  @override
  String get wrongGuessBody => 'Mir Madan escapes and Bengal is saved.';

  @override
  String get bengalSaved => 'Bengal is saved';

  @override
  String get traitorsWin => 'The traitors win';

  @override
  String get reasonMissions => 'Three missions were lost.';

  @override
  String get reasonRejected => 'Five teams in a row were rejected.';

  @override
  String get reasonFound => 'Mir Zafar found Mir Madan.';

  @override
  String get reasonSafe => 'Mir Zafar guessed wrong about Mir Madan.';

  @override
  String get youWon => 'You won.';

  @override
  String get youLost => 'You lost this one.';

  @override
  String get playAgain => 'Play again';

  @override
  String get hostCanRestart => 'The host can start another game.';

  @override
  String get abilityMirMadan => 'You know the traitors, except Ray Durlov';

  @override
  String get abilityMohonlal => 'One of the two you see is Mir Madan';

  @override
  String get abilityMirZafar => 'Find Mir Madan at the end to steal the win';

  @override
  String get abilityGhosheti => 'You appear as Mir Madan to Mohonlal';

  @override
  String get abilityRayDurlov => 'Mir Madan cannot see you';

  @override
  String get abilityUmichad =>
      'You and the other traitors don’t know each other';

  @override
  String get abilityLoyal => 'Loyal to Bengal';

  @override
  String get knowsNothing => 'You know no one’s side';

  @override
  String get watchAndListen => 'Watch and listen';

  @override
  String get oneIsMadan => 'One of these two is Mir Madan';

  @override
  String get fellowTraitors => 'Your fellow traitors';

  @override
  String get theseAreTraitors => 'These are traitors';

  @override
  String nameOr(String a, String b) {
    return '$a or $b';
  }

  @override
  String get helpGoal => 'The goal';

  @override
  String get helpGoalBody =>
      'Everyone gets a secret role. The loyal side wants three missions to succeed. The traitors want three to fail, without being caught.';

  @override
  String get helpRound => 'Each round';

  @override
  String get helpPick =>
      'The leader wears the crown and picks a team. Argue about it out loud.';

  @override
  String get helpVote =>
      'Everyone votes on the team. More than half must approve, or the crown moves on. Five rejected teams in a row and the traitors win.';

  @override
  String get helpMission =>
      'Each team member secretly plays Loyal or Betray. Only traitors can betray. The cards are mixed, so no one sees who played what.';

  @override
  String get helpResult =>
      'One betrayal fails the mission. With seven or more players, the fourth mission takes two.';

  @override
  String get helpEnd => 'The last guess';

  @override
  String get helpEndBody =>
      'If the loyal side wins three missions, Mir Zafar names who he thinks is Mir Madan. If he is right, the traitors win after all. So Mir Madan must help without being noticed.';

  @override
  String get helpRoles => 'The roles';

  @override
  String get helpRolesBody =>
      'Mir Madan, Mohonlal, Mir Zafar and Ghosheti Begum are always in play. Ray Durlov joins with seven players and Umichad with ten.';

  @override
  String get helpSizes => 'Players and teams';

  @override
  String get helpPlayers => 'Players';

  @override
  String get helpLoyal => 'Loyal';

  @override
  String get helpTraitors => 'Traitors';

  @override
  String helpMissionN(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'Mission $nString';
  }

  @override
  String get sound => 'Sound';

  @override
  String get soundHint =>
      'With everyone in one room, one phone making sounds is usually enough.';

  @override
  String get soundHosting => 'When hosting';

  @override
  String get soundAlways => 'Always';

  @override
  String get soundOff => 'Off';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationHint => 'Buzzes when it’s your turn.';

  @override
  String get language => 'Language';

  @override
  String get languagePhone => 'Phone’s language';

  @override
  String get licenses => 'Licences';
}
