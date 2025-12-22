import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:ridego_driver/config/config.dart';
import 'package:ridego_driver/screen/ride_request_screen.dart';
import 'package:ridego_driver/services/api_service.dart';
import 'package:audioplayers/audioplayers.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    _configureLocalNotifications();

    // Only configure OneSignal on mobile platforms
    if (!kIsWeb) {
      _configureOneSignal();
    } else {
      print('OneSignal: Skipped on web platform');
    }

    _configureCallKit();
  }

  void _configureCallKit() {}

  Future<void> _acceptRideFromNotification(int rideId) async {
    try {
      await ApiService().acceptRide(rideId);
      _playSound('success.mp3');
    } catch (e) {
      _playSound('failure.mp3');
    }
  }

  Future<void> _declineRideFromNotification(int rideId) async {
    try {
      await ApiService().declineRide(rideId);
      _playSound('success.mp3');
    } catch (e) {
      _playSound('failure.mp3');
    }
  }

  void _playSound(String sound) {
    final player = AudioPlayer();
    player.play(AssetSource('sounds/$sound'));
  }

  void _configureLocalNotifications() {
    // Skip local notifications on web
    if (kIsWeb) {
      print('Local Notifications: Skipped on web platform');
      return;
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse:
            (NotificationResponse response) async {
      if (response.payload != null) {
        final Map<String, dynamic> data = jsonDecode(response.payload!);
        if (data.containsKey('ride_id')) {
          if (response.actionId == 'accept') {
            await ApiService().acceptRide(data['ride_id']);
          } else if (response.actionId == 'decline') {
            await ApiService().declineRide(data['ride_id']);
          } else {
            Get.to(() => RideRequestScreen(
                  pickupLocation: data['pickup_location'],
                  destination: data['destination'],
                  rideId: data['ride_id'],
                ));
          }
        }
      }
    });
  }

  void _configureOneSignal() {
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    OneSignal.initialize(Config.oneSignal);
    OneSignal.Notifications.requestPermission(true).then(
      (value) {
        print("Signal value:- $value");
      },
    );

    OneSignal.Notifications.addClickListener((event) {
      final Map<String, dynamic> data = event.notification.additionalData!;
      if (data.containsKey('ride_id')) {
        Get.to(() => RideRequestScreen(
              pickupLocation: data['pickup_location'],
              destination: data['destination'],
              rideId: data['ride_id'],
            ));
      }
    });

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.preventDefault();
      _showFullScreenNotification(event.notification);
    });
  }

  void _showFullScreenNotification(OSNotification notification) async {
    final Map<String, dynamic> data = notification.additionalData!;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'ride_channel',
      'Ride Requests',
      channelDescription: 'Channel for ride requests',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      ongoing: true,
      autoCancel: false,
      sound: RawResourceAndroidNotificationSound('ring'),
      ticker: 'ticker',
      actions: [
        AndroidNotificationAction('accept', 'Accept'),
        AndroidNotificationAction('decline', 'Decline'),
      ],
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      0,
      'New Ride Request',
      'You have a new ride request.',
      platformChannelSpecifics,
      payload: jsonEncode(data),
    );
  }
}
