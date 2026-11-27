import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  // ──────────────────────────────────────────────
  // Auth state (generic, no real auth needed)
  // ──────────────────────────────────────────────
  bool _isOnboarded = false;
  bool get isOnboarded => _isOnboarded;

  // ──────────────────────────────────────────────
  // User profile
  // ──────────────────────────────────────────────
  UserProfile _user = UserProfile.defaultProfile();
  UserProfile get user => _user;

  // ──────────────────────────────────────────────
  // Recent scans (in-memory only for now)
  // DATABASE INTEGRATION: Replace with DB calls later
  // ──────────────────────────────────────────────
  List<RecentScan> _recentScans = List.from(DemoData.recentScans);
  List<RecentScan> get recentScans => _recentScans;

  // ──────────────────────────────────────────────
  // Today's nutrition summary
  // ──────────────────────────────────────────────
  int get todayCalories => 1840;
  int get todayProtein => 92;
  int get todayProteinGoal => 120;
  int get todayCarbs => 145;
  int get todayCarbsGoal => 200;
  int get todayFats => 54;
  int get todayFatsGoal => 70;
  double get hydrationLiters => 1.2;

  int get caloriesRemaining => _user.dailyCaloricGoal - todayCalories;
  double get metabolicFuelPercent => todayCalories / _user.dailyCaloricGoal;

  // ──────────────────────────────────────────────
  // Notifications setting
  // ──────────────────────────────────────────────
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    notifyListeners();
    _savePrefs();
  }

  // ──────────────────────────────────────────────
  // Init
  // ──────────────────────────────────────────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isOnboarded = prefs.getBool('onboarded') ?? false;
    _notificationsEnabled = prefs.getBool('notifications') ?? true;

    final userJson = prefs.getString('user_profile');
    if (userJson != null) {
      try {
        _user = UserProfile.fromMap(jsonDecode(userJson));
      } catch (_) {
        _user = UserProfile.defaultProfile();
      }
    }
    notifyListeners();
  }

  Future<void> completeOnboarding(UserProfile profile) async {
    _user = profile;
    _isOnboarded = true;
    await _savePrefs();
    notifyListeners();
  }

  Future<void> updateUser(UserProfile profile) async {
    _user = profile;
    await _savePrefs();
    notifyListeners();
  }

  // DATABASE INTEGRATION: Replace with DB insert later
  void addRecentScan(RecentScan scan) {
    _recentScans.insert(0, scan);
    if (_recentScans.length > 50) _recentScans.removeLast();
    notifyListeners();
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarded', _isOnboarded);
    await prefs.setBool('notifications', _notificationsEnabled);
    await prefs.setString('user_profile', jsonEncode(_user.toMap()));
  }

  // Reset to demo user (for testing)
  Future<void> resetToDemo() async {
    _user = UserProfile.defaultProfile();
    _isOnboarded = true;
    await _savePrefs();
    notifyListeners();
  }
}
