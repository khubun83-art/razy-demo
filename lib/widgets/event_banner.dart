import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../pages/raffle_page.dart';
import '../state/progress.dart';
import '../state/raffle.dart';
import '../theme.dart';
import 'smooth_page_route.dart';

/// A scrolling strip on the home page while there is news or an open event.
class EventBanner extends StatefulWidget {
  const EventBanner({super.key, this.store, this.uid});

  /// Replaceable in tests.
  final RaffleStore? store;
  final String? uid;

  @override
  State<EventBanner> createState() => _EventBannerState();
}

class _EventBannerState extends State<EventBanner>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  String _text = '';

  /// The open event's name, when there is no written announcement.
  String _event = '';
  RaffleStore? _store;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final signedIn =
        Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;
    _store = widget.store ?? (signedIn ? FirestoreRaffle() : null);
    final store = _store;
    if (store == null) return;
    var text = '';
    try {
      text = await store.news();
    } catch (_) {
      // Rules not published yet.
    }
    try {
      final raffle = await store.current();
      if (text.isEmpty && raffle != null && !raffle.drawn) {
        _event = raffle.title;
      }
    } catch (_) {
      // Offline.
    }
    if (!mounted || (text.isEmpty && _event.isEmpty)) return;
    setState(() => _text = text);
    if (!MediaQuery.disableAnimationsOf(context)) _move.repeat();
  }

  void _openEvent() {
    final user = widget.uid == null ? FirebaseAuth.instance.currentUser : null;
    final uid = widget.uid ?? user?.uid;
    if (uid == null) return;
    Navigator.of(context).push(
      SmoothPageRoute(
        RafflePage(
          store: _store!,
          uid: uid,
          name:
              user?.displayName ?? user?.email?.split('@').first ?? 'ผู้เรียน',
          admin: false,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the learner's account changes.
    ProgressScope.of(context);
    if (_text.isEmpty && _event.isEmpty) return const SizedBox.shrink();
    final shown = _text.isNotEmpty
        ? _text
        : tr(
            context,
            'มีกิจกรรม: $_event — กดเพื่อเล่น',
            'Event: $_event. Tap to play',
          );
    return GestureDetector(
      onTap: _openEvent,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: cardDecoration(context, border: AppColors.accent),
        child: ClipRect(
          child: LayoutBuilder(
            builder: (context, box) => AnimatedBuilder(
              animation: _move,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(
                  _move.isAnimating ? 1 - 2 * _move.value : 0,
                  0,
                ),
                child: child,
              ),
              child: SizedBox(
                width: box.maxWidth,
                child: Text(
                  shown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
