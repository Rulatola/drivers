import 'package:drivers/infoHandler/app_info.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../global/global.dart';
import '../screens/trips_history_screen.dart';
class EarningsTabPage extends StatefulWidget {
  const EarningsTabPage({super.key});

  @override
  State<EarningsTabPage> createState() => _EarningsTabPageState();
}

class _EarningsTabPageState extends State<EarningsTabPage> {
  @override
  Widget build(BuildContext context) {
    bool darkTheme = MediaQuery.of(context).platformBrightness == Brightness.dark;

    return Container(

      color: darkTheme ? Colors.amber.shade400 : Colors.lightBlue,
      child: SingleChildScrollView(
        child: Column(
          children: [
            //earnings
            Container(
              color: darkTheme ? Colors.black : Colors.lightBlue,
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 80),
                child: Column(
                  children: [
                    Text("Your Earnings",
                      style: TextStyle(
                        color: darkTheme ? Colors.amber.shade400 : Colors.lightBlue,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 10,),

                    Text(
                      " " + Provider.of<AppInfo>(context, listen:false).driverTotalEarnings,
                      style: TextStyle(
                        color: darkTheme ? Colors.amber.shade400 : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 60,
                      ),
                    )
                  ],
                ),
              ),
            ),

            //total number of trips
            ElevatedButton(
                onPressed: (){
                  Navigator.push(context, MaterialPageRoute(builder: (c) => TripsHistoryScreen()));
                },
                style: ElevatedButton.styleFrom(
                    primary: Colors.white54
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    children: [
                      Image.asset(
                        onlineDriverData.car_type == "boda" ? "images/boda.png"
                            : onlineDriverData.car_type =="Bajaji" ? "images/bajaji.png"
                            : "images/car.png",
                        width: 80,
                        height: 80,
                      ),

                      SizedBox(width: 10,),

                      Text("Trips Completed",
                        style: TextStyle(
                          color: Colors.black,
                        ),
                      ),

                      Expanded(
                          child: Container(
                            child: Text(
                              Provider.of<AppInfo>(context, listen: false).allTripHistoryInformationList.length.toString(),
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black
                              ),
                            ),
                          )
                      )
                    ],
                  ),
                )
            )
          ],
        ),
      ),
    );
  }
}
