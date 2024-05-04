import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smooth_star_rating_nsafe/smooth_star_rating.dart';
import '../global/global.dart';
import 'package:drivers/infoHandler/app_info.dart';

class RatingsTabPage extends StatefulWidget {
  const RatingsTabPage({Key? key}) : super(key: key);

  @override
  State<RatingsTabPage> createState() => _RatingsTabPageState();
}

class _RatingsTabPageState extends State<RatingsTabPage> {
  double ratingsNumber = 0;
  late String titleStarsRating;

  @override
  void initState() {
    super.initState();
    getRatingsNumber();
  }

  getRatingsNumber() {
    ratingsNumber = double.parse(
        Provider.of<AppInfo>(context, listen: false).driverAverageRatings);
    setupRatingsTitle();
  }

  setupRatingsTitle() {
    if (ratingsNumber >= 0) {
      titleStarsRating = "Very Bad";
    }

    if (ratingsNumber >= 1) {
      titleStarsRating = "Bad";
    }

    if (ratingsNumber >= 2) {
      titleStarsRating = "Good";
    }

    if (ratingsNumber >= 4) {
      titleStarsRating = "Very Good";
    }

    if (ratingsNumber >= 4) {
      titleStarsRating = "Excellent";
    }
  }

  @override
  Widget build(BuildContext context) {
    bool darkTheme = MediaQuery.of(context).platformBrightness == Brightness.dark;

    return Scaffold(
     backgroundColor: darkTheme ? Colors.black : Colors.white,

      body: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),

        backgroundColor: darkTheme ? Colors.grey : Colors.white,
        child: Container(
          margin: EdgeInsets.all(4),
          width: double.infinity,
          decoration: BoxDecoration(
            color: darkTheme ? Colors.black : Colors.white54,
            borderRadius: BorderRadius.circular(15),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 22.0,),

              Text("Your Ratings",
                  style: TextStyle(
                  fontSize: 22,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                  color: darkTheme ? Colors.amber.shade400: Colors.blue,
                ),
              ),

              SizedBox(height: 20,),

              SmoothStarRating(
              rating: ratingsNumber,
              allowHalfRating: true,
              starCount: 5,
                color: darkTheme ? Colors.amber.shade400: Colors.blue,
               size: 46,
              ),

              SizedBox(height: 12,),

              Text(
                titleStarsRating,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                  color: darkTheme ? Colors.amber.shade400: Colors.blue,

                ),
              ),

              SizedBox(height: 18.0,)
            ],
          ),
        ),
      )
    );
  }
}
