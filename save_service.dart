// lib/services/save_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player.dart';

class SaveService {
  static const _key = 'fl_player_v2';
  static const _slotPrefix = 'fl_slot_';
  static const int maxSlots = 3;

  // ── AUTO SAVE ──────────────────────────────────────────────────
  static Future<void> save(Player p) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(p.toJson());
    await prefs.setString(_key, json);
  }

  // ── LOAD ──────────────────────────────────────────────────────
  static Future<Player?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_key);
      if (json == null) return null;
      return Player.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ── SAVE SLOT ─────────────────────────────────────────────────
  static Future<void> saveSlot(int slot, Player p) async {
    assert(slot >= 0 && slot < maxSlots);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_slotPrefix$slot', jsonEncode(p.toJson()));
  }

  static Future<Player?> loadSlot(int slot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString('$_slotPrefix$slot');
      if (json == null) return null;
      return Player.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<List<Player?>> loadAllSlots() async {
    final slots = <Player?>[];
    for (int i = 0; i < maxSlots; i++) {
      slots.add(await loadSlot(i));
    }
    return slots;
  }

  // ── DELETE ────────────────────────────────────────────────────
  static Future<void> delete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<void> deleteSlot(int slot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_slotPrefix$slot');
  }

  // ── EXISTS ────────────────────────────────────────────────────
  static Future<bool> hasSave() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_key);
  }
}
