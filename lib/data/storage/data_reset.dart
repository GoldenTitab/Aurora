import 'package:hive/hive.dart';

import 'migrations.dart';

class DataReset {
  static const List<String> _metaUserPrefixes = [
    'note:',
    'enote:',
    'uscore:',
    'frating:',
    'seen:',
    'ach:',
    'mission_claimed:',
    'mx:',
    'stat:',
    'manual_entries:',
    'card:',
    'cardinfo:',
    'wo:',
    'dismissed_new_ep',
    'heat:',
    'xpep:',
    'frdone:',
    'manual_pos:',
    'manual_note:',
    'sh:',
    'notif_aired:',
  ];

  static const List<String> _metaUserKeys = [
    'coins',
    'xp_total',
    'xp_log',
    'streak_count',
    'streak_max',
    'streak_last',
    'last_checkin',
    'import_done',
    'import_last',
    'search_history',
    'suggestion_cards',
    'last_suggestion',
    'card_recent',
    'first_launch',
  ];

  static const List<String> _wipeBoxes = [
    Boxes.watchStatus,
    Boxes.episodeProgress,
    Boxes.backup,
    Boxes.franchiseCache,
    Boxes.apiCache,
    'card_cache',
    'discover_cache',
    'home_cache',
  ];

  static Future<void> resetAll() async {
    final errors = <String>[];

    for (final name in _wipeBoxes) {
      try {
        if (Hive.isBoxOpen(name)) {
          await Hive.box<String>(name).clear();
        }
      } catch (e) {
        errors.add('$name: $e');
      }
    }

    try {
      final meta = Hive.box<String>(Boxes.meta);
      final toDelete = <String>[];
      for (final k in meta.keys.map((e) => e.toString())) {
        if (_metaUserKeys.contains(k) ||
            _metaUserPrefixes.any((p) => k.startsWith(p))) {
          toDelete.add(k);
        }
      }
      for (final k in toDelete) {
        try {
          await meta.delete(k);
        } catch (e) {
          errors.add('$k: $e');
        }
      }
    } catch (e) {
      errors.add('${Boxes.meta}: $e');
    }

    if (errors.isNotEmpty) {
      throw StateError('reset_incomplete: ${errors.join('; ')}');
    }
  }
}
