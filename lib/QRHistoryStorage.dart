
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class QRHistoryStorage {
  static const String key = 'qr_history';

  // SAVE SCANNED QR
  static Future<void> saveScan(String type, String data) async {
    await saveHistory(type, data, 'Scanned');
  }

  // SAVE CREATED QR
  static Future<void> saveCreated(String type, String data) async {
    await saveHistory(type, data, 'Created');
  }

  // COMMON SAVE METHOD
  static Future<void> saveHistory(
      String type, String data, String action) async {

    final prefs = await SharedPreferences.getInstance();

    List<String> history = prefs.getStringList(key) ?? [];

    final item = {
      'type': type,
      'data': data,
      'date': DateTime.now().toString(),
      'action': action,
    };

    history.insert(0, jsonEncode(item));

    await prefs.setStringList(key, history);
  }

  // GET HISTORY
  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> history = prefs.getStringList(key) ?? [];

    return history.map((item) {
      return Map<String, dynamic>.from(jsonDecode(item));
    }).toList();
  }

  // DELETE SINGLE ITEM
  static Future<void> deleteItem(int index) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> history = prefs.getStringList(key) ?? [];

    if (index >= 0 && index < history.length) {
      history.removeAt(index);
      await prefs.setStringList(key, history);
    }
  }

  // CLEAR ALL HISTORY
  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
