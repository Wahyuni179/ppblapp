import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LogHelper {
  static Future<void> addLog(String message) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> logs = prefs.getStringList('activityLogs') ?? [];

    String currentTime = DateFormat('dd MMM, HH:mm').format(DateTime.now());
    String newLog = "$currentTime|$message";

    logs.insert(0, newLog);
    if (logs.length > 50) logs.removeLast(); 

    await prefs.setStringList('activityLogs', logs);
  }

  static Future<List<String>> getLogs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('activityLogs') ?? [];
  }
}