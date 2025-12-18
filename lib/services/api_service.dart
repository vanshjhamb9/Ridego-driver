import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:ridego_driver/config/config.dart';

class ApiService {
  Future<void> acceptRide(int rideId) async {
    final driverData = GetStorage().read('UserLogin');
    final response = await http.post(
      Uri.parse('${Config.baseUrl}${Config.acceptRequest}'),
      body: jsonEncode({
        'ride_id': rideId,
        'driver_id': driverData['id'],
      }),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${driverData['token']}',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to accept ride');
    }
  }

  Future<void> declineRide(int rideId) async {
    final driverData = GetStorage().read('UserLogin');
    final response = await http.post(
      Uri.parse('${Config.baseUrl}${Config.cancelRequest}'),
      body: jsonEncode({
        'ride_id': rideId,
        'driver_id': driverData['id'],
      }),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${driverData['token']}',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to decline ride');
    }
  }
}
