import 'dart:async';

import 'package:drivers/assistants/request_assistant.dart';
import 'package:drivers/models/trips_history_model.dart';
import 'package:flutter_geofire/flutter_geofire.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../global/global.dart';
import '../global/map_key.dart';
import '../infoHandler/app_info.dart';
import '../models/direction_details_info.dart';
import '../models/directions.dart';
import '../models/user_model.dart';

class AssistantMethods {
  static void readCurrentOnLineUserInfo() {
    currentUser = firebaseAuth.currentUser;
    DatabaseReference userRef = FirebaseDatabase.instance
        .ref()
        .child("users")
        .child(currentUser!.uid);
    userRef.once().then((snap) {
      if (snap.snapshot.value != null) {
        userModelCurrentInfo = UserModel.fromSnapshot(snap.snapshot);
      }
    });
  }

  static Future<String> searchAddressForGeographicCoordinates(Position position,
      context) async {
    String apiUrl = "https://maps.googleapis.com/maps/api/geocode/json?latlng=${position
        .latitude},${position.longitude}&key=$mapKey";
    String humanReadableAddress = "";

    var requestResponse = await RequestAssistant.receiveRequest(apiUrl);

    if (requestResponse != "Error occurred. Failed. No Response.") {
      humanReadableAddress = requestResponse["results"][0]["formatted_address"];

      Directions userPickUpAddress = Directions(
        humanReadableAddress: humanReadableAddress,
        locationLatitude: position.latitude,
        locationLongitude: position.longitude,
        locationName: humanReadableAddress,
      );

      Provider.of<AppInfo>(context, listen: false).updatePickUpLocationAddress(
          userPickUpAddress);
    }

    return humanReadableAddress;
  }

  static Future<DirectionDetailsInfo> obtainOriginToDestinationDirectionDetails(
      LatLng originPosition, LatLng destinationPosition) async {
    String urlOriginToDestinationDirectionDetails = "https://maps.googleapis.com/maps/api/directions/json?origin=${originPosition
        .latitude},${originPosition.longitude}&destination=${destinationPosition
        .latitude},${destinationPosition.longitude}&key=$mapKey";
    var responseDirectionApi = await RequestAssistant.receiveRequest(
        urlOriginToDestinationDirectionDetails);

    if (responseDirectionApi == "Error occurred. Failed. No Response.") {
      return DirectionDetailsInfo();
    }

    DirectionDetailsInfo directionDetailsInfo = DirectionDetailsInfo();
    directionDetailsInfo.e_points =
    responseDirectionApi["routes"][0]["overview_polyline"]["points"];

    directionDetailsInfo.distance_text =
    responseDirectionApi["routes"][0]["legs"][0]["distance"]["text"];
    directionDetailsInfo.distance_value =
    responseDirectionApi["routes"][0]["legs"][0]["distance"]["value"];

    directionDetailsInfo.duration_text =
    responseDirectionApi["routes"][0]["legs"][0]["duration"]["text"];
    directionDetailsInfo.duration_value =
    responseDirectionApi["routes"][0]["legs"][0]["duration"]["value"];

    return directionDetailsInfo;
  }

  static pauseLiveLocationUpdates() {
    streamSubscriptionPosition!.pause();
    Geofire.removeLocation(firebaseAuth.currentUser!.uid);
  }

  static double calculateFareAmountFromOriginToDestination(
      DirectionDetailsInfo directionDetailsInfo) {
    double timeTravelledFareAmountPerMinute = (directionDetailsInfo
        .distance_value! / 60) * 0.1;
    double distanceTravelledFareAmountPerKilometer = (directionDetailsInfo
        .distance_value! / 1000) * 0.1;


    //usd
    double totalFareAmount = timeTravelledFareAmountPerMinute +
        distanceTravelledFareAmountPerKilometer;
    double localCurrencyTotalFare = totalFareAmount * 107;

    return double.parse(totalFareAmount.toStringAsFixed(1));

    if (driverVehicleType == "Boda") {
      double resultFareAmount = ((localCurrencyTotalFare.truncate()) * 0.8);
      print("resultFareAmount Boda: ${resultFareAmount}");
      resultFareAmount;
    }

    else if (driverVehicleType == "Bajaji") {
      double resultFareAmount = ((localCurrencyTotalFare.truncate()) * 1.5);
      print("resultFareAmount Bajaji: ${resultFareAmount}");
      resultFareAmount;
    }

    else if (driverVehicleType == "Car") {
      double resultFareAmount = ((localCurrencyTotalFare.truncate()) * 2.0);
      print("resultFareAmount Car: ${resultFareAmount}");
      resultFareAmount;
    }
    else {
      print("Fare:${localCurrencyTotalFare.truncate().toDouble()}");
      return localCurrencyTotalFare.truncate().toDouble();
    }

    //return double.parse(localCurrencyTotalFare.toStringAsFixed(1));
  }

  //retreive the trips key for online users
//trip key = ride request key

  static void readTripsKeysForOnlineDrivers(context) {
    FirebaseDatabase.instance.ref().child("All Ride Requests").orderByChild(
        "driverId").equalTo(firebaseAuth.currentUser!.uid).once().then((snap) {
      if (snap.snapshot.value != null) {
        Map keysTripId = snap.snapshot.value as Map;

        //count totatl no of trips and shre it with provider
        int overallTripsCounter = keysTripId.length;
        Provider.of<AppInfo>(context, listen: false).updateOverAllTripsCounter(
            overallTripsCounter);

        //share trip keys with provider
        List<String> tripsKeysList = [];
        keysTripId.forEach((key, value) {
          tripsKeysList.add(key);
        });
        Provider.of<AppInfo>(context, listen: false).updateOverAllTripsKeys(
            tripsKeysList);

        //get trips keys data  - read trips complete information
        readTripsHistoryInformation(context);
      }
    });
  }

  static void readTripsHistoryInformation(context) {
    var tripsAllKeys = Provider
        .of<AppInfo>(context, listen: false)
        .historyTripKeysList;

    for (String eachKey in tripsAllKeys) {
      FirebaseDatabase.instance.ref().child("All Ride Requests")
          .child(eachKey)
          .once()
          .then((snap) {
        var eachTripHistory = TripsHistoryModel.fromSnapshot(snap.snapshot);

        if ((snap.snapshot.value as Map)["status"] == "ended") {
          Provider.of<AppInfo>(context, listen: false)
              .updateOverAllTripsHistoryInformation(eachTripHistory);
        }
      });
    }
  }

//readDriverEarnings

  static void readDriverEarnings(context) {
    FirebaseDatabase.instance.ref().child("drivers").child(
        firebaseAuth.currentUser!.uid).child("earnings").once().then((snap) {
      if (snap.snapshot.value != null) {
        String driverEarnings = snap.snapshot.value.toString();
        Provider.of<AppInfo>(context, listen: false).updateDriverTotalEarnings(
            driverEarnings);
      }
    });

    readTripsKeysForOnlineDrivers(context);
  }

  static void readDriverRatings(context) {
    FirebaseDatabase.instance.ref().child("drivers").child(
        firebaseAuth.currentUser!.uid).child("ratings").once().then((snap) {
      if (snap.snapshot.value != null) {
        String driverRatings = snap.snapshot.value.toString();
        Provider.of<AppInfo>(context, listen: false).updateDriverAverageRatings(
            driverRatings);
      }
    });
  }
}
