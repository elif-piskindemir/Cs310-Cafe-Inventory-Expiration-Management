
import 'package:shared_preferences/shared_preferences.dart';

class AlertPreferencesService {
  static const String _filterKey = 'selected_alert_filter';

  static Future<String> loadFilter() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_filterKey) ?? 'All';
  }

  static Future<void> saveFilter(String filter) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_filterKey, filter);
  }
}
