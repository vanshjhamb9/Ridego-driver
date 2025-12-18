import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ridego_driver/screen/ride_request_screen.dart';

void main() {
  testWidgets('RideRequestScreen displays ride details and buttons',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response('{"success": true}', 200);
    });
    // Build our app and trigger a frame.
    await tester.pumpWidget(MaterialApp(
      home: RideRequestScreen(
        pickupLocation: '123 Main St',
        destination: '456 Oak Ave',
        rideId: 1,
        client: mockClient,
      ),
    ));

    // Verify that the ride details are displayed.
    expect(find.text('New Ride Request'), findsOneWidget);
    expect(find.text('Pickup: 123 Main St'), findsOneWidget);
    expect(find.text('Destination: 456 Oak Ave'), findsOneWidget);

    // Verify that the countdown timer is displayed.
    expect(find.text('30'), findsOneWidget);

    // Verify that the "Accept" and "Decline" buttons are displayed.
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  });

  testWidgets('Tapping Accept button pops with true',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response('{"success": true}', 200);
    });

    await tester.pumpWidget(MaterialApp(
      home: RideRequestScreen(
        pickupLocation: '123 Main St',
        destination: '456 Oak Ave',
        rideId: 1,
        client: mockClient,
      ),
    ));

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(find.byType(RideRequestScreen), findsNothing);
  });

  testWidgets('Tapping Decline button pops with false',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response('{"success": true}', 200);
    });

    await tester.pumpWidget(MaterialApp(
      home: RideRequestScreen(
        pickupLocation: '123 Main St',
        destination: '456 Oak Ave',
        rideId: 1,
        client: mockClient,
      ),
    ));

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();

    expect(find.byType(RideRequestScreen), findsNothing);
  });

  testWidgets('Shows error message on failed API call',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response('Internal Server Error', 500);
    });

    await tester.pumpWidget(MaterialApp(
      home: RideRequestScreen(
        pickupLocation: '123 Main St',
        destination: '456 Oak Ave',
        rideId: 1,
        client: mockClient,
      ),
    ));

    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();

    expect(find.text('An error occurred. Please try again.'), findsOneWidget);
  });
}
