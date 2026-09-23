import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/keys/shared_preferences.keys.dart';

/// Persiste, em [SharedPreferences], os ids de Stories que o usuário já
/// abriu — usado pela fileira de Stories para pintar o anel do círculo em
/// cinza (já visto) em vez do gradiente de destaque.
class StoryViewedStore {
  Future<Set<String>> loadViewedIds() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getStringList(VIEWED_STORIES_KEY)?.toSet() ?? <String>{};
  }

  Future<void> markViewed(String id) async {
    if (id.isEmpty) return;
    final sp = await SharedPreferences.getInstance();
    final ids = sp.getStringList(VIEWED_STORIES_KEY)?.toSet() ?? <String>{};
    if (!ids.add(id)) return; // já estava marcado, evita gravação à toa
    await sp.setStringList(VIEWED_STORIES_KEY, ids.toList());
  }
}
