import 'package:flutter/material.dart';
import 'package:polashi_engine/polashi_engine.dart';
import 'package:polashi_session/polashi_session.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app/app_controller.dart';
import '../design/theme.dart';
import '../design/widgets.dart';
import 'help_screen.dart';
import 'session_screen.dart';
import '../l10n/l10n.dart';

class LobbyScreen extends StatelessWidget {
  const LobbyScreen({super.key, required this.state, required this.lobby});

  final ClientState state;
  final Lobby lobby;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final host = app.host;
    final players = lobby.players;
    return PolashiPage(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconButton(
              tooltip: context.t.leave,
              onPressed: () => askToLeave(context),
              icon: const Icon(Icons.close)),
          Expanded(
            child: Text(context.t.playerCount(players.length, maxPlayers),
                textAlign: TextAlign.center,
                style: Type.body(17, strong: true)),
          ),
          IconButton(
              tooltip: context.t.howToPlay,
              onPressed: () => HelpScreen.open(context),
              icon: const Icon(Icons.help_outline)),
        ]),
        OfflineBanner(state.status),
        Expanded(
          child: CustomScrollView(slivers: [
            if (app.isShared)
              SliverToBoxAdapter(child: _Invitation(app: app))
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                      host == null
                          ? context.t.atTheTable
                          : context.t.practiceTable,
                      style: Type.display(34)),
                ),
              ),
            if (host != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(context.t.dragSeats,
                      style: Type.body(15, color: Palette.muted)),
                ),
              ),
            SliverReorderableList(
              itemCount: players.length,
              onReorderItem: (from, to) => host?.moveSeat(players[from].id, to),
              itemBuilder: (context, i) => _PlayerRow(
                key: ValueKey(players[i].id),
                index: i,
                player: players[i],
                isMe: players[i].id == state.playerId,
                isHost: players[i].id == lobby.hostId,
                host: host,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ]),
        ),
        if (host == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(context.t.hostWillDeal,
                textAlign: TextAlign.center,
                style: Type.body(17, color: Palette.muted)),
          )
        else ...[
          if (players.length < maxPlayers)
            TextButton.icon(
                onPressed: host.addBot,
                icon: const Icon(Icons.add),
                label: Text(context.t.addBot)),
          FilledButton(
              onPressed: lobby.canStart ? host.start : null,
              child: Text(_startLabel(context.t))),
          const SizedBox(height: 16),
        ],
      ]),
    );
  }

  String _startLabel(AppLocalizations t) {
    final missing = minPlayers - lobby.players.length;
    if (missing > 0) return t.needPlayers(missing);
    if (lobby.canStart) return t.deal;
    final away = lobby.players.firstWhere((p) => !p.online);
    return t.waitingFor(away.name);
  }
}

class _Invitation extends StatelessWidget {
  const _Invitation({required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    final code = app.joinCode;
    if (code == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(context.t.noWifi, style: Type.body(17)),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Palette.ivory,
            borderRadius: BorderRadius.circular(18),
          ),
          child: QrImageView(
            data: code.uri,
            size: 168,
            padding: EdgeInsets.zero,
            semanticsLabel: context.t.qrLabel,
            eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square, color: Palette.night),
            dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Palette.night),
          ),
        ),
        const SizedBox(height: 14),
        FittedBox(
          child: SelectableText('$code',
              style: Type.body(34, strong: true).copyWith(letterSpacing: 3)),
        ),
        Text(context.t.shareCode,
            textAlign: TextAlign.center,
            style: Type.body(15, color: Palette.muted)),
        if (app.hasOtherAddress)
          TextButton(
              onPressed: app.useNextAddress, child: Text(context.t.otherCode)),
      ]),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    super.key,
    required this.index,
    required this.player,
    required this.isMe,
    required this.isHost,
    required this.host,
  });

  final int index;
  final LobbyPlayer player;
  final bool isMe;
  final bool isHost;
  final HostSession? host;

  @override
  Widget build(BuildContext context) {
    final host = this.host;
    final note = [
      if (isMe) context.t.you,
      if (isHost && !isMe) context.t.hostNote,
      if (player.isBot) context.t.botNote,
      if (!player.online) context.t.offlineNote,
    ].join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Arrive(
          from: const Offset(0, -0.6),
          duration: const Duration(milliseconds: 300),
          child: Material(
            color: Palette.panel,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 60,
              child: Row(children: [
                const SizedBox(width: 12),
                Avatar(
                    id: player.id,
                    name: player.name,
                    size: 38,
                    dim: !player.online),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(player.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Type.body(18, strong: true)),
                ),
                Text(note, style: Type.body(15, color: Palette.muted)),
                if (host != null && !isHost)
                  IconButton(
                      tooltip: context.t.removePlayer(player.name),
                      onPressed: () => host.removePlayer(player.id),
                      icon: const Icon(Icons.close, size: 20))
                else
                  const SizedBox(width: 16),
                if (host != null)
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(4, 18, 14, 18),
                      child: Icon(Icons.drag_handle, color: Palette.muted),
                    ),
                  ),
              ]),
            ),
          )),
    );
  }
}
