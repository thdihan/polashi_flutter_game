// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'পলাশী';

  @override
  String get you => 'আপনি';

  @override
  String get youInList => 'আপনি';

  @override
  String get leave => 'বেরিয়ে যান';

  @override
  String get cancel => 'বাতিল';

  @override
  String get join => 'যোগ দিন';

  @override
  String get host => 'হোস্ট করুন';

  @override
  String get subtitle => 'বিশ্বস্ততা ও বিশ্বাসঘাতকতা, ১৭৫৭';

  @override
  String get yourName => 'আপনার নাম';

  @override
  String get nameNeeded => 'সবাই চেনে এমন একটি নাম লিখুন';

  @override
  String get replaceTitle => 'জমা রাখা খেলাটি মুছে ফেলবেন?';

  @override
  String get replaceBody =>
      'নতুন খেলা হোস্ট করলে আগে থামিয়ে রাখা খেলাটি মুছে যাবে।';

  @override
  String get keepIt => 'রেখে দিন';

  @override
  String get replace => 'মুছে ফেলুন';

  @override
  String get resumeGame => 'আপনার খেলা আবার শুরু করুন';

  @override
  String get returnToSeat => 'নিজের আসনে ফিরে যান';

  @override
  String get practice => 'বটের সঙ্গে অনুশীলন';

  @override
  String get howToPlay => 'খেলার নিয়ম';

  @override
  String get settings => 'সেটিংস';

  @override
  String playerCount(int n, int max) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return '$maxString জনের মধ্যে $nString জন';
  }

  @override
  String get atTheTable => 'টেবিলে আছেন';

  @override
  String get practiceTable => 'অনুশীলনের টেবিল';

  @override
  String get dragSeats => 'যে যেখানে বসেছেন, সেভাবে টেনে সাজান।';

  @override
  String get hostWillDeal => 'সবাই এলে হোস্ট তাস বাঁটবেন।';

  @override
  String get addBot => 'বট যোগ করুন';

  @override
  String needPlayers(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'আরও $nString জন লাগবে',
    );
    return '$_temp0';
  }

  @override
  String get deal => 'তাস বাঁটুন';

  @override
  String waitingFor(String name) {
    return '$name-এর জন্য অপেক্ষা';
  }

  @override
  String get noWifi =>
      'ওয়াই-ফাই পাওয়া যায়নি। কোনো নেটওয়ার্কে যুক্ত হন বা হটস্পট চালু করুন, তারপর এখানে ফিরে আসুন।';

  @override
  String get qrLabel => 'যোগ দেওয়ার কিউআর কোড';

  @override
  String get shareCode =>
      'একই ওয়াই-ফাইয়ে থাকা খেলোয়াড়রা এটি স্ক্যান করে বা লিখে যোগ দিতে পারবেন।';

  @override
  String get otherCode => 'কাজ করছে না? অন্য কোড দেখুন';

  @override
  String get hostNote => 'হোস্ট';

  @override
  String get botNote => 'বট';

  @override
  String get offlineNote => 'অফলাইন';

  @override
  String removePlayer(String name) {
    return '$name-কে সরান';
  }

  @override
  String get joinTitle => 'খেলায় যোগ দিন';

  @override
  String get joinHint => 'হোস্টের একই ওয়াই-ফাই বা তাঁর হটস্পট ব্যবহার করুন।';

  @override
  String get checkCode => 'হোস্টের পর্দার কোডটি মিলিয়ে দেখুন';

  @override
  String get scanCode => 'কোড স্ক্যান করুন';

  @override
  String get scanTitle => 'স্ক্যান করে যোগ দিন';

  @override
  String get scanHint => 'হোস্টের পর্দার কোডের দিকে ক্যামেরা ধরুন।';

  @override
  String get scanWrong =>
      'এটি পলাশীর কোড নয়। হোস্টের পর্দার কোডটি স্ক্যান করুন।';

  @override
  String get cameraDenied =>
      'পলাশীর ক্যামেরা ব্যবহারের অনুমতি নেই। ফোনের সেটিংসে অনুমতি দিন, অথবা কোডটি লিখুন।';

  @override
  String get cameraMissing => 'ক্যামেরা পাওয়া যাচ্ছে না। কোডটি লিখে দিন।';

  @override
  String get typeInstead => 'বরং কোডটি লিখুন';

  @override
  String get stopHosting => 'হোস্ট করা বন্ধ করবেন?';

  @override
  String get leaveTitle => 'খেলা ছেড়ে যাবেন?';

  @override
  String get stopHostingBody =>
      'পরে এই ফোন থেকেই চালিয়ে নিতে থামিয়ে রাখুন, অথবা সবার জন্য শেষ করুন।';

  @override
  String get leaveBody => 'আপনি শুরুর পর্দায় ফিরে যাবেন।';

  @override
  String get leaveSeatBody => 'আপনার আসন আপনারই থাকবে, তাই ফিরে আসতে পারবেন।';

  @override
  String get stay => 'থাকুন';

  @override
  String get endForAll => 'সবার জন্য শেষ';

  @override
  String get pause => 'থামিয়ে রাখুন';

  @override
  String get connecting => 'খেলাটি খোঁজা হচ্ছে';

  @override
  String get connectingHint =>
      'বেশি সময় লাগলে দেখে নিন আপনি হোস্টের একই ওয়াই-ফাইয়ে আছেন কি না এবং তাঁর খেলা খোলা আছে কি না।';

  @override
  String get endedWrongCode => 'কোডটি কাজ করেনি';

  @override
  String get endedWrongCodeBody =>
      'হোস্টের পর্দার কোডটি মিলিয়ে আবার চেষ্টা করুন।';

  @override
  String get endedVersion => 'অ্যাপের সংস্করণ আলাদা';

  @override
  String get endedVersionBody =>
      'সবার কাছে পলাশীর একই সংস্করণ থাকতে হবে। আপডেট করে আবার চেষ্টা করুন।';

  @override
  String get endedFull => 'টেবিল ভরে গেছে';

  @override
  String get endedFullBody => 'এক খেলায় সর্বোচ্চ দশজন খেলতে পারেন।';

  @override
  String get endedStarted => 'খেলা শুরু হয়ে গেছে';

  @override
  String get endedStartedBody => 'পরের খেলা শুরুর আগে হোস্টকে বলে যোগ দিন।';

  @override
  String get endedRemoved => 'আপনি আর টেবিলে নেই';

  @override
  String get endedRemovedBody => 'হোস্ট আপনাকে সরিয়ে দিয়েছেন।';

  @override
  String get endedReplaced => 'অন্য ফোনে খেলা চলছে';

  @override
  String get endedReplacedBody => 'আপনার আসনটি অন্য জায়গায় খোলা আছে।';

  @override
  String get endedByHost => 'হোস্ট খেলা শেষ করেছেন';

  @override
  String get endedByHostBody => 'খেলার জন্য ধন্যবাদ।';

  @override
  String get endedError => 'খেলাটি বন্ধ হয়ে গেছে';

  @override
  String get endedErrorBody => 'কিছু একটা সমস্যা হয়েছে। আবার যোগ দিয়ে দেখুন।';

  @override
  String get backHome => 'শুরুতে ফিরুন';

  @override
  String get reconnecting => 'হোস্টের সঙ্গে সংযোগ নেই। আবার যুক্ত হচ্ছে…';

  @override
  String get saveBroken => 'জমা রাখা খেলাটি খোলা যাচ্ছে না।';

  @override
  String get cannotHost =>
      'এই ফোনে খেলা খোলা যায়নি। ওয়াই-ফাই চালু আছে কি না দেখুন।';

  @override
  String get notAllowed => 'এখন এই চাল দেওয়া যাবে না।';

  @override
  String get teamFull => 'দল পূর্ণ। কাউকে বাদ দিতে তাঁর ওপর চাপুন।';

  @override
  String round(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'পর্ব $nString';
  }

  @override
  String get myRole => 'আমার চরিত্র';

  @override
  String get secretRole => 'আপনার গোপন চরিত্র';

  @override
  String waitingForPlayers(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'আরও $nString জনের জন্য অপেক্ষা।',
    );
    return '$_temp0';
  }

  @override
  String get shieldScreen => 'পর্দা আড়াল করে বোতামটি চেপে ধরুন।';

  @override
  String get ready => 'প্রস্তুত';

  @override
  String get knowMyRole => 'আমার চরিত্র জেনেছি';

  @override
  String get holdToLook => 'দেখতে চেপে ধরুন';

  @override
  String get letGo => 'লুকাতে ছেড়ে দিন';

  @override
  String get showRole => 'আমার চরিত্র দেখান';

  @override
  String get hideRole => 'আমার চরিত্র লুকান';

  @override
  String rejectedTeams(int n, int max) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return '$maxStringটির মধ্যে $nStringটি দল বাতিল';
  }

  @override
  String get rejectedLabel => 'বাতিল দল';

  @override
  String missionWonLabel(int round) {
    final intl.NumberFormat roundNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String roundString = roundNumberFormat.format(round);

    return '$roundString নম্বর অভিযান সফল';
  }

  @override
  String missionLostLabel(int round) {
    final intl.NumberFormat roundNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String roundString = roundNumberFormat.format(round);

    return '$roundString নম্বর অভিযান ব্যর্থ';
  }

  @override
  String missionNeedsLabel(int round, int size) {
    final intl.NumberFormat roundNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String roundString = roundNumberFormat.format(round);
    final intl.NumberFormat sizeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String sizeString = sizeNumberFormat.format(size);

    return '$roundString নম্বর অভিযানে $sizeString জন লাগবে';
  }

  @override
  String waitingReturn(String names) {
    return '$names ফেরার অপেক্ষা';
  }

  @override
  String youLead(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'আপনি নেতা। অভিযানের জন্য $nString জনকে বাছুন';
  }

  @override
  String picking(String name, int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return '$name $nString জনকে বাছছেন';
  }

  @override
  String get voteOnTeam => 'এই দল নিয়ে ভোট দিন';

  @override
  String get teamAway => 'দল অভিযানে গেছে';

  @override
  String get tapMirMadan => 'যাঁকে মীর মদন মনে হয় তাঁর ওপর চাপুন';

  @override
  String get zafarLooking => 'মীর জাফর মীর মদনকে খুঁজছেন';

  @override
  String get seatLeader => 'নেতা';

  @override
  String get seatPicked => 'দলে আছেন';

  @override
  String get seatDone => 'হয়ে গেছে';

  @override
  String get seatOffline => 'অফলাইন';

  @override
  String get loyalOnly => 'আপনি শুধু ‘বিশ্বস্ত’ দিতে পারবেন';

  @override
  String get lastChance => 'শেষ সুযোগ: এই দল বাতিল হলে বিশ্বাসঘাতকরা জিতবে।';

  @override
  String get needsTwo => 'দুজন বেইমানি করলে তবেই এই অভিযান ব্যর্থ হবে।';

  @override
  String get everyoneVotes => 'আপনার দল নিয়ে সবাই ভোট দেবেন।';

  @override
  String pickMore(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'আরও $nString জন বাছুন';
  }

  @override
  String get callVote => 'ভোট ডাকুন';

  @override
  String get oneGuess =>
      'সুযোগ একটাই। মীর মদনকে চিনতে পারলে বিশ্বাসঘাতকরা জিতবে।';

  @override
  String get pickPlayer => 'একজনকে বাছুন';

  @override
  String itsName(String name) {
    return 'ইনি $name';
  }

  @override
  String get talkItOver => 'আলোচনা করুন। এই অভিযানে কাকে বিশ্বাস করা যায়?';

  @override
  String get voteIn => 'আপনার ভোট দেওয়া হয়েছে।';

  @override
  String get cardIn => 'আপনার তাস দেওয়া হয়েছে।';

  @override
  String onMission(String names) {
    return 'অভিযানে আছেন: $names।';
  }

  @override
  String get guessPending =>
      'বাংলা তিনটি অভিযান জিতেছে, তবে একটি অনুমানেই সব উল্টে যেতে পারে।';

  @override
  String get chooseCard => 'একটি তাস বাছুন';

  @override
  String playCard(String card) {
    return '‘$card’ দিন';
  }

  @override
  String get approve => 'সমর্থন';

  @override
  String get reject => 'বিরোধিতা';

  @override
  String get loyal => 'বিশ্বস্ত';

  @override
  String get betray => 'বেইমানি';

  @override
  String get theVote => 'ভোটের ফল';

  @override
  String get approved => 'দল অনুমোদিত';

  @override
  String get rejected => 'দল বাতিল';

  @override
  String votesFor(int yes, int no) {
    final intl.NumberFormat yesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String yesString = yesNumberFormat.format(yes);
    final intl.NumberFormat noNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String noString = noNumberFormat.format(no);

    return 'পক্ষে $yesString, বিপক্ষে $noString।';
  }

  @override
  String get teamSetsOut => 'দল রওনা হচ্ছে।';

  @override
  String get crownMoves => 'মুকুট পরের জনের কাছে যাচ্ছে।';

  @override
  String get theMission => 'অভিযানের ফল';

  @override
  String get missionWon => 'অভিযান সফল';

  @override
  String get missionLost => 'অভিযান ব্যর্থ';

  @override
  String get allLoyal => 'সবাই বিশ্বস্ত ছিলেন।';

  @override
  String betrayals(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nStringটি বেইমানি।',
    );
    return '$_temp0';
  }

  @override
  String get oneBetrayalSurvived => '১টি বেইমানি, তবে ব্যর্থ হতে দুটি লাগত।';

  @override
  String get zafarPoints => 'মীর জাফর দেখাচ্ছেন';

  @override
  String get madanFound => 'মীর মদন ধরা পড়েছেন';

  @override
  String get madanFoundBody => 'বিশ্বাসঘাতকরা জয় ছিনিয়ে নিল।';

  @override
  String get wrongGuess => 'ভুল অনুমান';

  @override
  String get wrongGuessBody => 'মীর মদন বেঁচে গেলেন, বাংলা রক্ষা পেল।';

  @override
  String get bengalSaved => 'বাংলা রক্ষা পেল';

  @override
  String get traitorsWin => 'বিশ্বাসঘাতকরা জিতল';

  @override
  String get reasonMissions => 'তিনটি অভিযান ব্যর্থ হয়েছে।';

  @override
  String get reasonRejected => 'পরপর পাঁচটি দল বাতিল হয়েছে।';

  @override
  String get reasonFound => 'মীর জাফর মীর মদনকে চিনে ফেলেছেন।';

  @override
  String get reasonSafe => 'মীর জাফর মীর মদনকে চিনতে পারেননি।';

  @override
  String get youWon => 'আপনি জিতেছেন।';

  @override
  String get youLost => 'এবার আপনি হেরেছেন।';

  @override
  String get playAgain => 'আবার খেলুন';

  @override
  String get hostCanRestart => 'হোস্ট আরেকটি খেলা শুরু করতে পারেন।';

  @override
  String get abilityMirMadan =>
      'আপনি বিশ্বাসঘাতকদের চেনেন, শুধু রায় দুর্লভ ছাড়া';

  @override
  String get abilityMohonlal => 'আপনার দেখা দুজনের একজন মীর মদন';

  @override
  String get abilityMirZafar => 'শেষে মীর মদনকে চিনে জয় ছিনিয়ে নিন';

  @override
  String get abilityGhosheti => 'মোহনলালের কাছে আপনাকেও মীর মদন মনে হয়';

  @override
  String get abilityRayDurlov => 'মীর মদন আপনাকে চেনেন না';

  @override
  String get abilityUmichad => 'আপনি ও বাকি বিশ্বাসঘাতকরা একে অন্যকে চেনেন না';

  @override
  String get abilityLoyal => 'বাংলার প্রতি বিশ্বস্ত';

  @override
  String get knowsNothing => 'আপনি কারও পক্ষ জানেন না';

  @override
  String get watchAndListen => 'দেখুন আর শুনুন';

  @override
  String get oneIsMadan => 'এই দুজনের একজন মীর মদন';

  @override
  String get fellowTraitors => 'আপনার সঙ্গী বিশ্বাসঘাতক';

  @override
  String get theseAreTraitors => 'এঁরা বিশ্বাসঘাতক';

  @override
  String nameOr(String a, String b) {
    return '$a অথবা $b';
  }

  @override
  String get helpGoal => 'লক্ষ্য';

  @override
  String get helpGoalBody =>
      'সবাই একটি করে গোপন চরিত্র পান। বিশ্বস্তরা চান তিনটি অভিযান সফল হোক। বিশ্বাসঘাতকরা চান ধরা না পড়ে তিনটি ব্যর্থ করতে।';

  @override
  String get helpRound => 'প্রতি পর্বে';

  @override
  String get helpPick =>
      'মুকুট যাঁর, তিনিই নেতা। তিনি দল বাছেন। দল নিয়ে সবাই মুখে মুখে তর্ক করুন।';

  @override
  String get helpVote =>
      'দল নিয়ে সবাই ভোট দেন। অর্ধেকের বেশি সমর্থন না পেলে মুকুট পরের জনের কাছে যায়। পরপর পাঁচটি দল বাতিল হলে বিশ্বাসঘাতকরা জেতে।';

  @override
  String get helpMission =>
      'দলের প্রত্যেকে গোপনে ‘বিশ্বস্ত’ বা ‘বেইমানি’ তাস দেন। শুধু বিশ্বাসঘাতকরাই বেইমানি করতে পারেন। তাস মেশানো থাকে, তাই কে কী দিয়েছেন তা কেউ জানেন না।';

  @override
  String get helpResult =>
      'একটি বেইমানিতেই অভিযান ব্যর্থ হয়। সাত বা তার বেশি খেলোয়াড় হলে চতুর্থ অভিযানে দুটি লাগে।';

  @override
  String get helpEnd => 'শেষ অনুমান';

  @override
  String get helpEndBody =>
      'বিশ্বস্তরা তিনটি অভিযান জিতলে মীর জাফর বলেন কাকে তাঁর মীর মদন মনে হয়। অনুমান ঠিক হলে বিশ্বাসঘাতকরাই জিতে যায়। তাই মীর মদনকে সাহায্য করতে হবে নজর এড়িয়ে।';

  @override
  String get helpRoles => 'চরিত্রগুলো';

  @override
  String get helpRolesBody =>
      'মীর মদন, মোহনলাল, মীর জাফর ও ঘসেটি বেগম সব খেলাতেই থাকেন। সাতজন হলে রায় দুর্লভ এবং দশজন হলে উমিচাঁদ যোগ হন।';

  @override
  String get helpSizes => 'খেলোয়াড় ও দল';

  @override
  String get helpPlayers => 'খেলোয়াড়';

  @override
  String get helpLoyal => 'বিশ্বস্ত';

  @override
  String get helpTraitors => 'বিশ্বাসঘাতক';

  @override
  String helpMissionN(int n) {
    final intl.NumberFormat nNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nString = nNumberFormat.format(n);

    return 'অভিযান $nString';
  }

  @override
  String get sound => 'শব্দ';

  @override
  String get soundHint => 'সবাই এক ঘরে থাকলে একটি ফোনে শব্দ হলেই যথেষ্ট।';

  @override
  String get soundHosting => 'হোস্ট করলে';

  @override
  String get soundAlways => 'সব সময়';

  @override
  String get soundOff => 'বন্ধ';

  @override
  String get vibration => 'কম্পন';

  @override
  String get vibrationHint => 'আপনার পালা এলে ফোন কাঁপবে।';

  @override
  String get language => 'ভাষা';

  @override
  String get languagePhone => 'ফোনের ভাষা';

  @override
  String get licenses => 'লাইসেন্স';
}
