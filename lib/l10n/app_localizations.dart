import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Polashi'**
  String get appName;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @youInList.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get youInList;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @host.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @subtitle.
  ///
  /// In en, this message translates to:
  /// **'Loyalty and betrayal, 1757'**
  String get subtitle;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @nameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a name other players know'**
  String get nameNeeded;

  /// No description provided for @replaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your saved game?'**
  String get replaceTitle;

  /// No description provided for @replaceBody.
  ///
  /// In en, this message translates to:
  /// **'Hosting a new game deletes the one you paused earlier.'**
  String get replaceBody;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @resumeGame.
  ///
  /// In en, this message translates to:
  /// **'Resume your game'**
  String get resumeGame;

  /// No description provided for @returnToSeat.
  ///
  /// In en, this message translates to:
  /// **'Return to your seat'**
  String get returnToSeat;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice with bots'**
  String get practice;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @playerCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} players'**
  String playerCount(int n, int max);

  /// No description provided for @atTheTable.
  ///
  /// In en, this message translates to:
  /// **'At the table'**
  String get atTheTable;

  /// No description provided for @practiceTable.
  ///
  /// In en, this message translates to:
  /// **'Practice table'**
  String get practiceTable;

  /// No description provided for @dragSeats.
  ///
  /// In en, this message translates to:
  /// **'Drag players to match where they sit.'**
  String get dragSeats;

  /// No description provided for @hostWillDeal.
  ///
  /// In en, this message translates to:
  /// **'The host will deal when everyone is here.'**
  String get hostWillDeal;

  /// No description provided for @addBot.
  ///
  /// In en, this message translates to:
  /// **'Add a bot'**
  String get addBot;

  /// No description provided for @needPlayers.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Needs 1 more player} other{Needs {n} more players}}'**
  String needPlayers(int n);

  /// No description provided for @deal.
  ///
  /// In en, this message translates to:
  /// **'Deal the cards'**
  String get deal;

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String waitingFor(String name);

  /// No description provided for @noWifi.
  ///
  /// In en, this message translates to:
  /// **'No Wi-Fi found. Connect to a network or turn on your hotspot, then come back to this screen.'**
  String get noWifi;

  /// No description provided for @qrLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code for joining'**
  String get qrLabel;

  /// No description provided for @shareCode.
  ///
  /// In en, this message translates to:
  /// **'Players on this Wi-Fi can scan or type this to join.'**
  String get shareCode;

  /// No description provided for @otherCode.
  ///
  /// In en, this message translates to:
  /// **'Not working? Try another code'**
  String get otherCode;

  /// No description provided for @hostNote.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get hostNote;

  /// No description provided for @botNote.
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get botNote;

  /// No description provided for @offlineNote.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineNote;

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removePlayer(String name);

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a game'**
  String get joinTitle;

  /// No description provided for @joinHint.
  ///
  /// In en, this message translates to:
  /// **'Use the same Wi-Fi as the host, or their hotspot.'**
  String get joinHint;

  /// No description provided for @checkCode.
  ///
  /// In en, this message translates to:
  /// **'Check the code on the host’s screen'**
  String get checkCode;

  /// No description provided for @scanCode.
  ///
  /// In en, this message translates to:
  /// **'Scan the code'**
  String get scanCode;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan to join'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the code on the host’s screen.'**
  String get scanHint;

  /// No description provided for @scanWrong.
  ///
  /// In en, this message translates to:
  /// **'That isn’t a Polashi code. Try the one on the host’s screen.'**
  String get scanWrong;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Polashi may not use the camera. Allow it in your phone’s settings, or type the code.'**
  String get cameraDenied;

  /// No description provided for @cameraMissing.
  ///
  /// In en, this message translates to:
  /// **'The camera isn’t available. Type the code instead.'**
  String get cameraMissing;

  /// No description provided for @typeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type the code instead'**
  String get typeInstead;

  /// No description provided for @stopHosting.
  ///
  /// In en, this message translates to:
  /// **'Stop hosting?'**
  String get stopHosting;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the game?'**
  String get leaveTitle;

  /// No description provided for @stopHostingBody.
  ///
  /// In en, this message translates to:
  /// **'Pause to pick it up later from this phone, or end it for everyone.'**
  String get stopHostingBody;

  /// No description provided for @leaveBody.
  ///
  /// In en, this message translates to:
  /// **'You’ll go back to the home screen.'**
  String get leaveBody;

  /// No description provided for @leaveSeatBody.
  ///
  /// In en, this message translates to:
  /// **'Your seat stays yours, so you can come back.'**
  String get leaveSeatBody;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @endForAll.
  ///
  /// In en, this message translates to:
  /// **'End for all'**
  String get endForAll;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Looking for the game'**
  String get connecting;

  /// No description provided for @connectingHint.
  ///
  /// In en, this message translates to:
  /// **'If this takes long, check that you’re on the same Wi-Fi as the host and that their game is open.'**
  String get connectingHint;

  /// No description provided for @endedWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn’t work'**
  String get endedWrongCode;

  /// No description provided for @endedWrongCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Check the code on the host’s screen and try again.'**
  String get endedWrongCodeBody;

  /// No description provided for @endedVersion.
  ///
  /// In en, this message translates to:
  /// **'Different app versions'**
  String get endedVersion;

  /// No description provided for @endedVersionBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone needs the same version of Polashi. Update and try again.'**
  String get endedVersionBody;

  /// No description provided for @endedFull.
  ///
  /// In en, this message translates to:
  /// **'The table is full'**
  String get endedFull;

  /// No description provided for @endedFullBody.
  ///
  /// In en, this message translates to:
  /// **'A game holds ten players.'**
  String get endedFullBody;

  /// No description provided for @endedStarted.
  ///
  /// In en, this message translates to:
  /// **'The game has started'**
  String get endedStarted;

  /// No description provided for @endedStartedBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the host to let you in before the next one.'**
  String get endedStartedBody;

  /// No description provided for @endedRemoved.
  ///
  /// In en, this message translates to:
  /// **'You left the table'**
  String get endedRemoved;

  /// No description provided for @endedRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'The host removed you from the lobby.'**
  String get endedRemovedBody;

  /// No description provided for @endedReplaced.
  ///
  /// In en, this message translates to:
  /// **'Playing on another device'**
  String get endedReplaced;

  /// No description provided for @endedReplacedBody.
  ///
  /// In en, this message translates to:
  /// **'Your seat is open somewhere else.'**
  String get endedReplacedBody;

  /// No description provided for @endedByHost.
  ///
  /// In en, this message translates to:
  /// **'The host ended the game'**
  String get endedByHost;

  /// No description provided for @endedByHostBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for playing.'**
  String get endedByHostBody;

  /// No description provided for @endedError.
  ///
  /// In en, this message translates to:
  /// **'The game closed'**
  String get endedError;

  /// No description provided for @endedErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try joining again.'**
  String get endedErrorBody;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Lost the host. Reconnecting…'**
  String get reconnecting;

  /// No description provided for @saveBroken.
  ///
  /// In en, this message translates to:
  /// **'That saved game can’t be opened.'**
  String get saveBroken;

  /// No description provided for @cannotHost.
  ///
  /// In en, this message translates to:
  /// **'This phone couldn’t open a game. Check that Wi-Fi is on.'**
  String get cannotHost;

  /// No description provided for @notAllowed.
  ///
  /// In en, this message translates to:
  /// **'That move isn’t allowed right now.'**
  String get notAllowed;

  /// No description provided for @teamFull.
  ///
  /// In en, this message translates to:
  /// **'The team is full. Tap someone to take them off.'**
  String get teamFull;

  /// No description provided for @round.
  ///
  /// In en, this message translates to:
  /// **'Round {n}'**
  String round(int n);

  /// No description provided for @myRole.
  ///
  /// In en, this message translates to:
  /// **'My role'**
  String get myRole;

  /// No description provided for @secretRole.
  ///
  /// In en, this message translates to:
  /// **'Your secret role'**
  String get secretRole;

  /// No description provided for @waitingForPlayers.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Waiting for 1 player.} other{Waiting for {n} players.}}'**
  String waitingForPlayers(int n);

  /// No description provided for @shieldScreen.
  ///
  /// In en, this message translates to:
  /// **'Shield your screen, then hold the button.'**
  String get shieldScreen;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @knowMyRole.
  ///
  /// In en, this message translates to:
  /// **'I know my role'**
  String get knowMyRole;

  /// No description provided for @holdToLook.
  ///
  /// In en, this message translates to:
  /// **'Hold to look'**
  String get holdToLook;

  /// No description provided for @letGo.
  ///
  /// In en, this message translates to:
  /// **'Let go to hide'**
  String get letGo;

  /// No description provided for @showRole.
  ///
  /// In en, this message translates to:
  /// **'Show my role'**
  String get showRole;

  /// No description provided for @hideRole.
  ///
  /// In en, this message translates to:
  /// **'Hide my role'**
  String get hideRole;

  /// No description provided for @rejectedTeams.
  ///
  /// In en, this message translates to:
  /// **'{n} of {max} teams rejected'**
  String rejectedTeams(int n, int max);

  /// No description provided for @rejectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejectedLabel;

  /// No description provided for @missionWonLabel.
  ///
  /// In en, this message translates to:
  /// **'Mission {round} succeeded'**
  String missionWonLabel(int round);

  /// No description provided for @missionLostLabel.
  ///
  /// In en, this message translates to:
  /// **'Mission {round} failed'**
  String missionLostLabel(int round);

  /// No description provided for @missionNeedsLabel.
  ///
  /// In en, this message translates to:
  /// **'Mission {round} needs {size} players'**
  String missionNeedsLabel(int round, int size);

  /// No description provided for @waitingReturn.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {names} to return'**
  String waitingReturn(String names);

  /// No description provided for @youLead.
  ///
  /// In en, this message translates to:
  /// **'You lead. Tap {n} players for the mission'**
  String youLead(int n);

  /// No description provided for @picking.
  ///
  /// In en, this message translates to:
  /// **'{name} is picking {n} players'**
  String picking(String name, int n);

  /// No description provided for @voteOnTeam.
  ///
  /// In en, this message translates to:
  /// **'Vote on this team'**
  String get voteOnTeam;

  /// No description provided for @teamAway.
  ///
  /// In en, this message translates to:
  /// **'The team is on its mission'**
  String get teamAway;

  /// No description provided for @tapMirMadan.
  ///
  /// In en, this message translates to:
  /// **'Tap the player you think is Mir Madan'**
  String get tapMirMadan;

  /// No description provided for @zafarLooking.
  ///
  /// In en, this message translates to:
  /// **'Mir Zafar is looking for Mir Madan'**
  String get zafarLooking;

  /// No description provided for @seatLeader.
  ///
  /// In en, this message translates to:
  /// **'leader'**
  String get seatLeader;

  /// No description provided for @seatPicked.
  ///
  /// In en, this message translates to:
  /// **'picked'**
  String get seatPicked;

  /// No description provided for @seatDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get seatDone;

  /// No description provided for @seatOffline.
  ///
  /// In en, this message translates to:
  /// **'offline'**
  String get seatOffline;

  /// No description provided for @loyalOnly.
  ///
  /// In en, this message translates to:
  /// **'You can only play Loyal'**
  String get loyalOnly;

  /// No description provided for @lastChance.
  ///
  /// In en, this message translates to:
  /// **'Last chance: if this team is rejected, the traitors win.'**
  String get lastChance;

  /// No description provided for @needsTwo.
  ///
  /// In en, this message translates to:
  /// **'This mission fails only if two players betray it.'**
  String get needsTwo;

  /// No description provided for @everyoneVotes.
  ///
  /// In en, this message translates to:
  /// **'Everyone will vote on your team.'**
  String get everyoneVotes;

  /// No description provided for @pickMore.
  ///
  /// In en, this message translates to:
  /// **'Pick {n} more'**
  String pickMore(int n);

  /// No description provided for @callVote.
  ///
  /// In en, this message translates to:
  /// **'Call the vote'**
  String get callVote;

  /// No description provided for @oneGuess.
  ///
  /// In en, this message translates to:
  /// **'You get one guess. Find Mir Madan and the traitors win.'**
  String get oneGuess;

  /// No description provided for @pickPlayer.
  ///
  /// In en, this message translates to:
  /// **'Pick a player'**
  String get pickPlayer;

  /// No description provided for @itsName.
  ///
  /// In en, this message translates to:
  /// **'It’s {name}'**
  String itsName(String name);

  /// No description provided for @talkItOver.
  ///
  /// In en, this message translates to:
  /// **'Talk it over. Who can be trusted with this mission?'**
  String get talkItOver;

  /// No description provided for @voteIn.
  ///
  /// In en, this message translates to:
  /// **'Your vote is in.'**
  String get voteIn;

  /// No description provided for @cardIn.
  ///
  /// In en, this message translates to:
  /// **'Your card is in.'**
  String get cardIn;

  /// No description provided for @onMission.
  ///
  /// In en, this message translates to:
  /// **'On the mission: {names}.'**
  String onMission(String names);

  /// No description provided for @guessPending.
  ///
  /// In en, this message translates to:
  /// **'Bengal won three missions, but one guess can undo it all.'**
  String get guessPending;

  /// No description provided for @chooseCard.
  ///
  /// In en, this message translates to:
  /// **'Choose a card'**
  String get chooseCard;

  /// No description provided for @playCard.
  ///
  /// In en, this message translates to:
  /// **'Play {card}'**
  String playCard(String card);

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @loyal.
  ///
  /// In en, this message translates to:
  /// **'Loyal'**
  String get loyal;

  /// No description provided for @betray.
  ///
  /// In en, this message translates to:
  /// **'Betray'**
  String get betray;

  /// No description provided for @theVote.
  ///
  /// In en, this message translates to:
  /// **'The vote'**
  String get theVote;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @votesFor.
  ///
  /// In en, this message translates to:
  /// **'{yes} for, {no} against.'**
  String votesFor(int yes, int no);

  /// No description provided for @teamSetsOut.
  ///
  /// In en, this message translates to:
  /// **'The team sets out.'**
  String get teamSetsOut;

  /// No description provided for @crownMoves.
  ///
  /// In en, this message translates to:
  /// **'The crown moves on.'**
  String get crownMoves;

  /// No description provided for @theMission.
  ///
  /// In en, this message translates to:
  /// **'The mission'**
  String get theMission;

  /// No description provided for @missionWon.
  ///
  /// In en, this message translates to:
  /// **'Mission won'**
  String get missionWon;

  /// No description provided for @missionLost.
  ///
  /// In en, this message translates to:
  /// **'Mission lost'**
  String get missionLost;

  /// No description provided for @allLoyal.
  ///
  /// In en, this message translates to:
  /// **'Everyone stayed loyal.'**
  String get allLoyal;

  /// No description provided for @betrayals.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 betrayal.} other{{n} betrayals.}}'**
  String betrayals(int n);

  /// No description provided for @oneBetrayalSurvived.
  ///
  /// In en, this message translates to:
  /// **'1 betrayal, but this mission needed two.'**
  String get oneBetrayalSurvived;

  /// No description provided for @zafarPoints.
  ///
  /// In en, this message translates to:
  /// **'Mir Zafar points at'**
  String get zafarPoints;

  /// No description provided for @madanFound.
  ///
  /// In en, this message translates to:
  /// **'Mir Madan is found'**
  String get madanFound;

  /// No description provided for @madanFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The traitors steal the win.'**
  String get madanFoundBody;

  /// No description provided for @wrongGuess.
  ///
  /// In en, this message translates to:
  /// **'Wrong guess'**
  String get wrongGuess;

  /// No description provided for @wrongGuessBody.
  ///
  /// In en, this message translates to:
  /// **'Mir Madan escapes and Bengal is saved.'**
  String get wrongGuessBody;

  /// No description provided for @bengalSaved.
  ///
  /// In en, this message translates to:
  /// **'Bengal is saved'**
  String get bengalSaved;

  /// No description provided for @traitorsWin.
  ///
  /// In en, this message translates to:
  /// **'The traitors win'**
  String get traitorsWin;

  /// No description provided for @reasonMissions.
  ///
  /// In en, this message translates to:
  /// **'Three missions were lost.'**
  String get reasonMissions;

  /// No description provided for @reasonRejected.
  ///
  /// In en, this message translates to:
  /// **'Five teams in a row were rejected.'**
  String get reasonRejected;

  /// No description provided for @reasonFound.
  ///
  /// In en, this message translates to:
  /// **'Mir Zafar found Mir Madan.'**
  String get reasonFound;

  /// No description provided for @reasonSafe.
  ///
  /// In en, this message translates to:
  /// **'Mir Zafar guessed wrong about Mir Madan.'**
  String get reasonSafe;

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You won.'**
  String get youWon;

  /// No description provided for @youLost.
  ///
  /// In en, this message translates to:
  /// **'You lost this one.'**
  String get youLost;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @hostCanRestart.
  ///
  /// In en, this message translates to:
  /// **'The host can start another game.'**
  String get hostCanRestart;

  /// No description provided for @abilityMirMadan.
  ///
  /// In en, this message translates to:
  /// **'You know the traitors, except Ray Durlov'**
  String get abilityMirMadan;

  /// No description provided for @abilityMohonlal.
  ///
  /// In en, this message translates to:
  /// **'One of the two you see is Mir Madan'**
  String get abilityMohonlal;

  /// No description provided for @abilityMirZafar.
  ///
  /// In en, this message translates to:
  /// **'Find Mir Madan at the end to steal the win'**
  String get abilityMirZafar;

  /// No description provided for @abilityGhosheti.
  ///
  /// In en, this message translates to:
  /// **'You appear as Mir Madan to Mohonlal'**
  String get abilityGhosheti;

  /// No description provided for @abilityRayDurlov.
  ///
  /// In en, this message translates to:
  /// **'Mir Madan cannot see you'**
  String get abilityRayDurlov;

  /// No description provided for @abilityUmichad.
  ///
  /// In en, this message translates to:
  /// **'You and the other traitors don’t know each other'**
  String get abilityUmichad;

  /// No description provided for @abilityLoyal.
  ///
  /// In en, this message translates to:
  /// **'Loyal to Bengal'**
  String get abilityLoyal;

  /// No description provided for @knowsNothing.
  ///
  /// In en, this message translates to:
  /// **'You know no one’s side'**
  String get knowsNothing;

  /// No description provided for @watchAndListen.
  ///
  /// In en, this message translates to:
  /// **'Watch and listen'**
  String get watchAndListen;

  /// No description provided for @oneIsMadan.
  ///
  /// In en, this message translates to:
  /// **'One of these two is Mir Madan'**
  String get oneIsMadan;

  /// No description provided for @fellowTraitors.
  ///
  /// In en, this message translates to:
  /// **'Your fellow traitors'**
  String get fellowTraitors;

  /// No description provided for @theseAreTraitors.
  ///
  /// In en, this message translates to:
  /// **'These are traitors'**
  String get theseAreTraitors;

  /// No description provided for @nameOr.
  ///
  /// In en, this message translates to:
  /// **'{a} or {b}'**
  String nameOr(String a, String b);

  /// No description provided for @helpGoal.
  ///
  /// In en, this message translates to:
  /// **'The goal'**
  String get helpGoal;

  /// No description provided for @helpGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone gets a secret role. The loyal side wants three missions to succeed. The traitors want three to fail, without being caught.'**
  String get helpGoalBody;

  /// No description provided for @helpRound.
  ///
  /// In en, this message translates to:
  /// **'Each round'**
  String get helpRound;

  /// No description provided for @helpPick.
  ///
  /// In en, this message translates to:
  /// **'The leader wears the crown and picks a team. Argue about it out loud.'**
  String get helpPick;

  /// No description provided for @helpVote.
  ///
  /// In en, this message translates to:
  /// **'Everyone votes on the team. More than half must approve, or the crown moves on. Five rejected teams in a row and the traitors win.'**
  String get helpVote;

  /// No description provided for @helpMission.
  ///
  /// In en, this message translates to:
  /// **'Each team member secretly plays Loyal or Betray. Only traitors can betray. The cards are mixed, so no one sees who played what.'**
  String get helpMission;

  /// No description provided for @helpResult.
  ///
  /// In en, this message translates to:
  /// **'One betrayal fails the mission. With seven or more players, the fourth mission takes two.'**
  String get helpResult;

  /// No description provided for @helpEnd.
  ///
  /// In en, this message translates to:
  /// **'The last guess'**
  String get helpEnd;

  /// No description provided for @helpEndBody.
  ///
  /// In en, this message translates to:
  /// **'If the loyal side wins three missions, Mir Zafar names who he thinks is Mir Madan. If he is right, the traitors win after all. So Mir Madan must help without being noticed.'**
  String get helpEndBody;

  /// No description provided for @helpRoles.
  ///
  /// In en, this message translates to:
  /// **'The roles'**
  String get helpRoles;

  /// No description provided for @helpRolesBody.
  ///
  /// In en, this message translates to:
  /// **'Mir Madan, Mohonlal, Mir Zafar and Ghosheti Begum are always in play. Ray Durlov joins with seven players and Umichad with ten.'**
  String get helpRolesBody;

  /// No description provided for @helpSizes.
  ///
  /// In en, this message translates to:
  /// **'Players and teams'**
  String get helpSizes;

  /// No description provided for @helpPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get helpPlayers;

  /// No description provided for @helpLoyal.
  ///
  /// In en, this message translates to:
  /// **'Loyal'**
  String get helpLoyal;

  /// No description provided for @helpTraitors.
  ///
  /// In en, this message translates to:
  /// **'Traitors'**
  String get helpTraitors;

  /// No description provided for @helpMissionN.
  ///
  /// In en, this message translates to:
  /// **'Mission {n}'**
  String helpMissionN(int n);

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @soundHint.
  ///
  /// In en, this message translates to:
  /// **'With everyone in one room, one phone making sounds is usually enough.'**
  String get soundHint;

  /// No description provided for @soundHosting.
  ///
  /// In en, this message translates to:
  /// **'When hosting'**
  String get soundHosting;

  /// No description provided for @soundAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get soundAlways;

  /// No description provided for @soundOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get soundOff;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @vibrationHint.
  ///
  /// In en, this message translates to:
  /// **'Buzzes when it’s your turn.'**
  String get vibrationHint;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone’s language'**
  String get languagePhone;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licenses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
