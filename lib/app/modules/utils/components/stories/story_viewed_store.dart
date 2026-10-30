import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/keys/shared_preferences.keys.dart';

class StoryViewedStore {
  Future<Set<String>> loadViewedIds() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getStringList(VIEWED_STORIES_KEY)?.toSet() ?? <String>{};
  }

  Future<void> markViewed(String id) async {
    if (id.isEmpty) return;
    final sp = await SharedPreferences.getInstance();
    final ids = sp.getStringList(VIEWED_STORIES_KEY)?.toSet() ?? <String>{};
    if (!ids.add(id)) return;
    await sp.setStringList(VIEWED_STORIES_KEY, ids.toList());
  }
}
