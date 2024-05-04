import 'dart:async';

import 'package:drivers/assistants/assistant_methods.dart';
import 'package:drivers/assistants/black_theme_google_map.dart';
import 'package:drivers/global/global.dart';
import 'package:drivers/models/user_ride_request_information.dart';
import 'package:drivers/splashScreen/splash_screen.dart';
import 'package:drivers/widgets/fare_amount_collection_dialog.dart';
import 'package:drivers/widgets/progress_dialog.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class NewTripScreen extends StatefulWidget {

  UserRideRequestInformation? userRideRequestDetails;

  NewTripScreen({
    this.userRideRequestDetails,
});

  @override
  State<NewTripScreen> createState() => _NewTripScreenState();
}

class _NewTripScreenState extends State<NewTripScreen> {

  GoogleMapController? newTripGoogleMapController;
  final Completer<GoogleMapController> _controllerGoogleMap = Completer();

  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  String? buttonTitle = "Arrived";
  Color? buttonColor = Colors.green;


  Set<Marker> setOfMarkers = Set<Marker>();
  Set<Circle> setOfCircle = Set<Circle>();
  Set<Polyline> setOfPolyline = Set<Polyline>();
  List<LatLng> polylinePositionCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();

  double mapPadding = 0;
  BitmapDescriptor? iconAnimatedMarker;
  var GeoLocator = Geolocator();
  Position? onlineDriverCurrentPosition;

  String rideRequestStatus = "accepted";

  String durationFromOriginToDestination = "";

  bool isRequestDirectionDetails = false;

  //1. when driver accept the user ride request
  //originLatLng driverCurrent location
  //destinationLatLng = user Pickup location

  //2. when driver picks up the user in the car
  //originLatLng = user current location which will be also current location of the driver
  //destinationLatLng = user drop off location

  Future <void> drawPolyLineFromOriginToDestination(LatLng originLatLng, LatLng destinationLatLng, bool darkTheme) async {
    showDialog(context: context,
        builder: (BuildContext context) => ProgressDialog(message: "Please wait....",),
    );

    var directionDetailsInfo = await AssistantMethods.obtainOriginToDestinationDirectionDetails(originLatLng, destinationLatLng);

    Navigator.pop(context);

    PolylinePoints pPoints = PolylinePoints();
    List<PointLatLng> decodePolyLinePointsResultsList = pPoints.decodePolyline(directionDetailsInfo.e_points!);

    polylinePositionCoordinates.clear();

    if (decodePolyLinePointsResultsList.isNotEmpty){
      decodePolyLinePointsResultsList.forEach((PointLatLng pointLatLng) {
        polylinePositionCoordinates.add(LatLng(pointLatLng.latitude, pointLatLng.longitude));
      });
    }

    setOfPolyline.clear();

    setState(() {
      Polyline polyline = Polyline(
        polylineId: PolylineId("polylineID"),
        color: darkTheme? Colors.black : Colors.white,
        points: polylinePositionCoordinates,
        jointType: JointType.round,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        geodesic: true,
        width: 5,
      );

      setOfPolyline.add(polyline);
    });

    LatLngBounds boundsLatLng;
    if(originLatLng.latitude > destinationLatLng.latitude && originLatLng.longitude > destinationLatLng.longitude){
      boundsLatLng = LatLngBounds(
        southwest: destinationLatLng,
        northeast: originLatLng,
      );
    }

    else if(originLatLng.longitude > destinationLatLng.longitude){
      boundsLatLng = LatLngBounds(
        southwest: LatLng(originLatLng.latitude, destinationLatLng.longitude),
        northeast: LatLng(destinationLatLng.latitude, destinationLatLng.longitude),
      );
    }

    else if(originLatLng.latitude > destinationLatLng.latitude){
      boundsLatLng = LatLngBounds(
        southwest: LatLng(destinationLatLng.latitude, originLatLng.longitude),
        northeast: LatLng(originLatLng.latitude, destinationLatLng.longitude),
      );
    }

    else {
      boundsLatLng = LatLngBounds(
        southwest: originLatLng,
        northeast: destinationLatLng,
      );
    }

    newTripGoogleMapController!.animateCamera(CameraUpdate.newLatLngBounds(boundsLatLng, 65));

    Marker originMarker = Marker(
      markerId: MarkerId("originID"),
      position: originLatLng,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    );

    Marker destinationMarker = Marker(
      markerId: MarkerId("destinationID"),
      position: destinationLatLng,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    );

    setState(() {
      setOfMarkers.add(originMarker);
      setOfMarkers.add(destinationMarker);
    });

    Circle originCircle = Circle(
      circleId: CircleId("originCircleID"),
      center: originLatLng,
      radius: 12,
      strokeColor: Colors.white,
      strokeWidth: 3,
      fillColor:  Colors.green,
    );

    Circle destinationCircle = Circle(
      circleId: CircleId("destinationCircleID"),
      center: destinationLatLng,
      radius: 12,
      strokeColor: Colors.white,
      strokeWidth: 3,
      fillColor:  Colors.green,
    );

    setState(() {
      setOfCircle.add(originCircle);
      setOfCircle.add(destinationCircle);

    });

  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    saveAssignedDriverDetailsToUserRideRequest();
  }

  getDriverLocationUpdatesAtRealTime(){

    LatLng oldLatLng = LatLng(0, 0);

    streamSubscriptionDriverLivePosition = Geolocator.getPositionStream().listen((Position position) {
      driverCurrentPosition = position;
      onlineDriverCurrentPosition = position;

      LatLng latLngLiveDriverPosition = LatLng(onlineDriverCurrentPosition!.latitude, onlineDriverCurrentPosition!.longitude);

      Marker animatingMarker = Marker(
        markerId: MarkerId("AnimatedMarkerID"),
        position: latLngLiveDriverPosition,
        icon: iconAnimatedMarker!,
        infoWindow: InfoWindow(title: "This is your position"),
      );

      setState(() {
        CameraPosition cameraPosition = CameraPosition(
            target: latLngLiveDriverPosition, zoom: 18);
        newTripGoogleMapController!.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));

        setOfMarkers.add(animatingMarker);
        setOfMarkers.removeWhere((element) => element.markerId == "AnimatedMarker");
      });

      oldLatLng = latLngLiveDriverPosition;
      updateDurationTimeAtRealTime();

      //updating driver at real time in database

      Map driverLatLingDataMap = {
        "latitude": onlineDriverCurrentPosition!.latitude.toString(),
        "longitude": onlineDriverCurrentPosition!.longitude.toString(),
      };

      FirebaseDatabase.instance.ref().child("All Ride Requests").child(widget.userRideRequestDetails!.rideRequestId!).child("driverLocation").set(driverLatLingDataMap);

    });
  }

  updateDurationTimeAtRealTime() async {
    if(isRequestDirectionDetails == false){
      isRequestDirectionDetails = true;

      if(onlineDriverCurrentPosition == null){
        return;
      }

      var originLatLng =LatLng(onlineDriverCurrentPosition!.latitude, onlineDriverCurrentPosition!.longitude);

      var destinationLatLng;

      if(rideRequestStatus == "accepted"){
        destinationLatLng = widget.userRideRequestDetails!.originLatLng;  //user pickup location
      }

      else {
        destinationLatLng = widget.userRideRequestDetails!.destinationLatLng;  //user drop off location
      }

      var directionInformation = await AssistantMethods.obtainOriginToDestinationDirectionDetails(originLatLng, destinationLatLng);
      if(directionInformation != null) {
        setState(() {
          durationFromOriginToDestination = directionInformation.duration_text!;
        });
      }

      isRequestDirectionDetails = false;
    }
  }

  Future<void> createDriverIconMarker() async {
    if (iconAnimatedMarker == null) {
      ImageConfiguration imageConfiguration = createLocalImageConfiguration(context, size: Size(2, 2));
      BitmapDescriptor descriptor = await BitmapDescriptor.fromAssetImage(imageConfiguration, "images/car.png");
      iconAnimatedMarker = descriptor;
    }
  }

  saveAssignedDriverDetailsToUserRideRequest(){

    DatabaseReference databaseReference = FirebaseDatabase.instance.ref().child("All Ride Requests").child(widget.userRideRequestDetails!.rideRequestId!);

    Map driverLocationDataMap = {
      "latitude": driverCurrentPosition!.latitude.toString(),
      "longitude": driverCurrentPosition!.longitude.toString(),
    };

    if(databaseReference.child("driverId") != "waiting"){
      databaseReference.child("driverLocation").set(driverLocationDataMap);

      databaseReference.child("status").set("accepted");
      databaseReference.child("driverId").set(onlineDriverData.id);
      databaseReference.child("driverName").set(onlineDriverData.name);
      databaseReference.child("driverPhone").set(onlineDriverData.phone);
      databaseReference.child("ratings").set(onlineDriverData.ratings);
      databaseReference.child("car_details").set(onlineDriverData.car_model.toString() + " " + onlineDriverData.car_number.toString() + "( " + onlineDriverData.car_color.toString() + ")");

      saveRideRequestIdToDriverHistory();
    }
    else{
      Fluttertoast.showToast(msg: "this ride is already accepted by another driver. \n Reloading the app");
      Navigator.push(context, MaterialPageRoute(builder: (c) => SplashScreen()));
    }
  }

  saveRideRequestIdToDriverHistory(){
    DatabaseReference tripHistoryRef = FirebaseDatabase.instance.ref().child("drivers").child(firebaseAuth.currentUser!.uid).child("tripHistory");
    tripHistoryRef.child(widget.userRideRequestDetails!.rideRequestId!).set(true);
  }

  endTripNow() async {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) =>
            ProgressDialog(message: "Please wait.....",)
    );

    //get the trip direction details = distance travelled
    var currentDriverPositionLatLng = LatLng(
        onlineDriverCurrentPosition!.latitude,
        onlineDriverCurrentPosition!.longitude);

    var tripDirectionDetails = await AssistantMethods
        .obtainOriginToDestinationDirectionDetails(currentDriverPositionLatLng,
        widget.userRideRequestDetails!.originLatLng!);

    //fare amount
    double totalFareAmount = AssistantMethods
        .calculateFareAmountFromOriginToDestination(tripDirectionDetails);

    FirebaseDatabase.instance.ref().child("All Ride Requests").child(
        widget.userRideRequestDetails!.rideRequestId!).child("fareAmount").set(
        totalFareAmount.toString());

    FirebaseDatabase.instance.ref().child("All ride Requests").child(
        widget.userRideRequestDetails!.rideRequestId!).child("status").set(
        "ended");

    Navigator.pop(context);

    //display fareamount in dialogbox
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context)  => FareAmountCollectionDialog(
          totalFareAmount: totalFareAmount,

        )

    );

    // save fare amount to driver total earning
    saveFareAmountToDriverEarnings(totalFareAmount);

  }

  saveFareAmountToDriverEarnings(double totalFareAmount) {
    FirebaseDatabase.instance.ref().child("drivers").child(firebaseAuth.currentUser!.uid).child("earnings").once().then((snap)  {
    if (snap.snapshot.value != null) {
        double  oldEarnings = double.parse(snap.snapshot.value.toString());
    double driverTotalEarnings = totalFareAmount + oldEarnings;

    FirebaseDatabase.instance.ref().child("drivers").child(firebaseAuth.currentUser!.uid).child("earnings").set(driverTotalEarnings.toString());
    } else {
    // If no previous earnings exist, set the total earnings to the current fare amount
    FirebaseDatabase.instance.ref().child("drivers").child(firebaseAuth.currentUser!.uid).child("earnings").set(totalFareAmount.toString());
    }
  });
  }



  @override
  Widget build(BuildContext context) {

    createDriverIconMarker();

    bool darkTheme = MediaQuery.of(context).platformBrightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [

          //google map
          GoogleMap(
            padding: EdgeInsets.only(bottom: mapPadding),
            mapType: MapType.normal,
            myLocationButtonEnabled: true,
            initialCameraPosition: _kGooglePlex,
            markers: setOfMarkers,
            circles: setOfCircle,
            polylines: setOfPolyline,
            onMapCreated: (GoogleMapController controller) {

              _controllerGoogleMap.complete(controller);
              newTripGoogleMapController = controller;

              if(darkTheme == true) {
                setState(() {
                  blackThemeGoogleMap(newTripGoogleMapController);
                });
              }


              setState(() {
                mapPadding = 350;
              });

              var driverCurrentLatLng = LatLng((driverCurrentPosition!.latitude), driverCurrentPosition!. longitude);

              var userPickUpLatLng = widget.userRideRequestDetails!.originLatLng;

              drawPolyLineFromOriginToDestination(driverCurrentLatLng, userPickUpLatLng!, darkTheme);

              getDriverLocationUpdatesAtRealTime();
            },
          ),

          //ui
          Positioned(
            bottom: 0,
              left: 0,
              right: 0,

              child: Padding(
                padding: EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: darkTheme ? Colors.black : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white,
                        blurRadius: 18,
                        spreadRadius: 0.5,
                        offset: Offset(0.6, 0.6),
                      )
                    ]
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: Column(
                    children: [
                      //diration
                      Text(durationFromOriginToDestination,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkTheme ? Colors.amber.shade400 : Colors.black,
                      ),
                      ),

                      SizedBox(height: 10,),

                      Divider(
                        thickness: 1, color:  darkTheme ? Colors.amber.shade400 : Colors.grey,
                        ),
                        SizedBox(height:10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              widget.userRideRequestDetails!.userName!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                    color: darkTheme ? Colors.amber.shade400 : Colors.black,
                                  ),
                           ),

                          IconButton(
                            onPressed: (){},
                            icon: Icon(
                              Icons.phone,
                              color: darkTheme ? Colors.amber.shade400 : Colors.black,
                            ),
                          )
                        ],
                      ),

                      SizedBox(height: 10,),

                      Row(
                        children: [
                          Image.asset( "images/origin.png",
                            width: 30,
                            height: 30,
                          ),

                          SizedBox(width: 10,),

                          Expanded(child:
                          Container(
                            child: Text(
                              widget.userRideRequestDetails!.originAddress!,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: darkTheme ? Colors.amber.shade400 : Colors.black,
                              ),
                            ),
                          )
                          )
                        ],
                      ),

                      SizedBox(height: 10,),

                      Row(
                        children: [
                          Image.asset( "images/destination.png",
                            width: 30,
                        height: 30,
                          ),




                          SizedBox(width: 10,),

                          Expanded(child:
                          Container(
                            child: Text(
                              widget.userRideRequestDetails!.destinationAddress!,
                              style: TextStyle(
                                   fontSize: 16,
                                    color: darkTheme ? Colors.amber.shade400 : Colors.black,
                                    ),
                                  )
                                )
                               )
                             ],
                             ),

                          SizedBox(height: 10,),

                      Divider(
                        thickness: 1, color:  darkTheme ? Colors.amber.shade400 : Colors.grey,
                        ),

                        SizedBox(height:10),

                      ElevatedButton.icon(
                      onPressed:() async{
                        //driver has arrived at user pickup location (arrived button)

                        if(rideRequestStatus == "accepted"){
                          rideRequestStatus = "arrived";

                          FirebaseDatabase.instance.ref().child("All Ride Requests").child(widget.userRideRequestDetails!.rideRequestId!).child("status").set(rideRequestStatus);

                          setState(()   {
                            buttonTitle = "Let's Go";
                            buttonColor = Colors.lightGreen;
                          });

                          showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext Context) => ProgressDialog(message: "Loading......",)
                          );
                          await drawPolyLineFromOriginToDestination(
                          widget.userRideRequestDetails!.originLatLng!,
                          widget.userRideRequestDetails!.destinationLatLng!,
                          darkTheme
                          );

                          Navigator.pop(context);
                        }
                        //user has been picked from the users current location lets go button
                        else if(rideRequestStatus == "arrived") {
                          rideRequestStatus = "ontrip";

                          FirebaseDatabase.instance.ref().child(
                              "All Ride Requests")
                              .child(
                              widget.userRideRequestDetails!.rideRequestId!)
                              .child("status")
                              .set(rideRequestStatus);

                          setState(() {
                            buttonTitle = "End Trip";
                            buttonColor = Colors.red;
                          });
                        }

                          //user/driver has reached the drop of location - end trip button
                       else if(rideRequestStatus == "ontrip") {
                         endTripNow();
                            }
                            },


                        icon: Icon(Icons.directions_car, color: darkTheme ? Colors.black : Colors.white, size: 25,),
                        label: Text(
                        buttonTitle!,
                          style: TextStyle(
                            color: darkTheme ? Colors.black : Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),

                      )

                   )
                  ]
                    ),
                ),
              )

          )
    )
    ],
      ),
    );
  }
}
