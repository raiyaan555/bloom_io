import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Morning finance tips (9 AM)
  final List<Map<String, String>> morningTemplates = [
    {'title': '💰 Morning Finance Tip', 'body': 'Start your day by tracking yesterday’s expenses. Small habits = big savings.'},
    {'title': '📈 Market Watch', 'body': 'Review today’s stock/crypto trends before trading. Stay informed!'},
    {'title': '💡 Smart Investing', 'body': 'Remember: SIPs grow best with consistency. Keep investing!'},
    {'title': '🏦 Good Morning Investor', 'body': 'Check your budget and adjust goals for long-term success.'},
    {'title': '💳 Credit Reminder', 'body': 'Pay credit card bills on time. Interest eats wealth!'},
    {'title': '🌞 Rise & Save', 'body': 'Put aside 10% of today’s income for future security.'},
    {'title': '💹 Wealth Wisdom', 'body': 'Compounding works best when you start early. Invest today!'},
    {'title': '📊 Financial Discipline', 'body': 'Track your portfolio performance weekly. Small reviews matter.'},
    {'title': '🌟 Investment Tip', 'body': 'Diversify! Don’t put all your money in one asset.'},
    {'title': '💎 Morning Reminder', 'body': 'Gold is stable, but equity gives growth. Balance both!'},
    {'title': '🚀 Growth Mindset', 'body': 'Your money should work harder than you. Let it compound!'},
    {'title': '🔔 Finance Alert', 'body': 'Check for dividend updates or payouts this month.'},
    {'title': '📘 Learning Habit', 'body': 'Read 1 page of a finance book daily. Knowledge compounds too!'},
    {'title': '🎯 Goal Focus', 'body': 'Revisit your financial goals this morning. Stay aligned!'},
    {'title': '🪙 Wealth Tip', 'body': 'Build emergency funds first, then invest aggressively.'},
  ];

  // Afternoon finance boosters (1 PM)
  final List<Map<String, String>> afternoonTemplates = [
    {'title': '☀️ Midday Check', 'body': 'Review your spending so far today. Stay on track!'},
    {'title': '🍱 Lunch Money', 'body': 'Cook at home twice a week = 20% extra savings each month.'},
    {'title': '📊 Quick Audit', 'body': 'Midday is perfect for checking your portfolio briefly.'},
    {'title': '💡 Productivity Tip', 'body': 'Avoid impulse purchases during breaks. Small leaks sink big ships.'},
    {'title': '💸 Midday Saver', 'body': 'Set aside a small amount for today’s savings goal.'},
    {'title': '📈 Investment Boost', 'body': 'Check if you can add a little extra to your SIP this month.'},
    {'title': '🛍️ Smart Shopping', 'body': 'Before buying anything this afternoon, ask: “Do I really need this?”'},
    {'title': '⚡ Energy & Finance', 'body': 'Use this afternoon energy to rebalance your budget.'},
    {'title': '🎯 Mini Goal', 'body': 'Set a tiny financial task for today and complete it before evening.'},
    {'title': '📘 Finance Snack', 'body': 'Read a quick 2-min finance article at lunch. Knowledge adds up!'},
    {'title': '💳 Credit Check', 'body': 'Check your credit card usage this month. Keep debt under control.'},
    {'title': '🌟 Wealth Reminder', 'body': 'Consistency, not speed, wins in wealth building.'},
    {'title': '🏦 Bank Alert', 'body': 'Review if you can automate one more bill payment today.'},
    {'title': '🚀 Growth Pulse', 'body': 'Check if markets are moving. Stay informed, don’t overreact.'},
    {'title': '🔔 Midday Alert', 'body': 'Did you update your expense tracker? Quick updates = less stress later.'},
  ];

  // Night finance reflections (9 PM)
  final List<Map<String, String>> nightTemplates = [
    {'title': '🌙 Finance Wrap-up', 'body': 'Did you spend wisely today? Reflect and improve.'},
    {'title': '💤 Night Reminder', 'body': 'Check if you saved today. Even ₹100 counts!'},
    {'title': '📘 Learning Habit', 'body': 'Read 5 mins about personal finance before sleeping.'},
    {'title': '⭐ Wealth Reflection', 'body': 'Think: Did my money grow today, or shrink?'},
    {'title': '🛌 Good Night Saver', 'body': 'A small SIP today = a stress-free tomorrow.'},
    {'title': '📊 Daily Review', 'body': 'Note down your expenses today. Awareness = control.'},
    {'title': '💡 Investment Insight', 'body': 'Don’t chase quick gains. Think long-term wealth.'},
    {'title': '🌃 Night Wisdom', 'body': 'Set tomorrow’s financial goal before sleeping.'},
    {'title': '🍵 Relax & Reflect', 'body': 'Investing is like tea – patience makes it stronger.'},
    {'title': '📈 Market Check', 'body': 'Review market summary before closing the day.'},
    {'title': '🌌 Sleep Rich', 'body': 'Your habits today decide your financial freedom tomorrow.'},
    {'title': '💳 Debt Reminder', 'body': 'Avoid late payments. Sleep debt-free, not stressed.'},
    {'title': '🎯 Wealth Focus', 'body': 'Track if you’re closer to your target corpus today.'},
    {'title': '⚡ Night Note', 'body': 'Financial peace is better than material show-off.'},
    {'title': '🌹 Good Night Investor', 'body': 'Dream of wealth, but act with discipline tomorrow.'},
  ];

  Future<void> init() async {
    tz.initializeTimeZones();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(currentTimeZone));

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    debugPrint('Notification tapped: ${notificationResponse.payload}');
  }

  Future<void> scheduleDailyNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();

    // Morning → 9 AM
    await _scheduleDailyNotification(
      id: 1,
      hour: 9,
      minute: 0,
      templates: morningTemplates,
    );

    // Afternoon → 1 PM
    await _scheduleDailyNotification(
      id: 2,
      hour: 13,
      minute: 0,
      templates: afternoonTemplates,
    );

    // Night → 9 PM
    await _scheduleDailyNotification(
      id: 3,
      hour: 21,
      minute: 0,
      templates: nightTemplates,
    );
  }

  Future<void> _scheduleDailyNotification({
    required int id,
    required int hour,
    required int minute,
    required List<Map<String, String>> templates,
  }) async {
    final template =
    templates[DateTime.now().millisecondsSinceEpoch % templates.length];

    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        template['title']!,
        template['body']!,
        _nextInstanceOfTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_notifications',
            'Daily Finance Notifications',
            channelDescription: 'Daily finance notifications (morning, afternoon, night)',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        matchDateTimeComponents: DateTimeComponents.time,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint("⚠️ Exact alarms not permitted, falling back: $e");
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        template['title']!,
        template['body']!,
        _nextInstanceOfTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_notifications',
            'Daily Finance Notifications',
            channelDescription: 'Daily finance notifications (morning, afternoon, night)',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        matchDateTimeComponents: DateTimeComponents.time,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
    tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> scheduleTestNotificationIn5Seconds() async {
    final template = morningTemplates[
    DateTime.now().millisecondsSinceEpoch % morningTemplates.length];
    final scheduledTime =
    tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));

    try {
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        999,
        template['title']!,
        template['body']!,
        scheduledTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_notifications',
            'Daily Finance Notifications',
            channelDescription: 'Daily finance notifications (morning, afternoon, night)',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      debugPrint('✅ Test notification scheduled (like real one, in 5s)');
    } catch (e) {
      debugPrint("⚠️ Exact alarms not permitted for test: $e");
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        999,
        template['title']!,
        template['body']!,
        scheduledTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_notifications',
            'Daily Finance Notifications',
            channelDescription: 'Daily finance notifications (morning, afternoon, night)',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }
}
