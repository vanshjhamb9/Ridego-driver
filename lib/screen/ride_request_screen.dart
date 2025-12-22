import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ridego_driver/config/config.dart';
import 'package:get_storage/get_storage.dart';
import 'package:ridego_driver/services/api_service.dart';

class RideRequestScreen extends StatefulWidget {
  final String pickupLocation;
  final String destination;
  final int rideId;
  final int duration;
  final http.Client? client; // Make this nullable

  const RideRequestScreen({
    super.key,
    required this.pickupLocation,
    required this.destination,
    required this.rideId,
    this.duration = 30,
    this.client, // Remove the default value from here
  });

  @override
  _RideRequestScreenState createState() => _RideRequestScreenState();
}

class _RideRequestScreenState extends State<RideRequestScreen> {
  late int _countdown;
  late Timer _countdownTimer;
  late http.Client _client; // Add this

  @override
  void initState() {
    super.initState();
    _client = widget.client ?? http.Client(); // Initialize here
    _countdown = widget.duration;
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() {
          _countdown--;
        });
      } else {
        timer.cancel();
        // Auto-decline or dismiss the screen
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    // Only close the client if we created it
    if (widget.client == null) {
      _client.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'New Ride Request',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text('Pickup: ${widget.pickupLocation}'),
            const SizedBox(height: 10),
            Text('Destination: ${widget.destination}'),
            const SizedBox(height: 30),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: _countdown / widget.duration,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey.shade300,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                ),
                Text(
                  '$_countdown',
                  style: const TextStyle(
                      fontSize: 48, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.0),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 15),
                  ),
                  onPressed: _acceptRide,
                  child: const Text('Accept', style: TextStyle(fontSize: 18)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.0),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 15),
                  ),
                  onPressed: _declineRide,
                  child: const Text('Decline', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _acceptRide() async {
    _showLoading();
    try {
      await ApiService().acceptRide(widget.rideId);
      Navigator.pop(context); // Dismiss loading dialog
      Navigator.pop(context, true);
    } catch (e) {
      Navigator.pop(context); // Dismiss loading dialog
      _showError();
    }
  }

  void _declineRide() async {
    _showLoading();
    try {
      await ApiService().declineRide(widget.rideId);
      Navigator.pop(context); // Dismiss loading dialog
      Navigator.pop(context, false);
    } catch (e) {
      Navigator.pop(context); // Dismiss loading dialog
      _showError();
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('An error occurred. Please try again.')),
    );
  }

  void _showLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
