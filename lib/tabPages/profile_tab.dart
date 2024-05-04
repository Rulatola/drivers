import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../global/global.dart';

class ProfileTabPage extends StatefulWidget {
  const ProfileTabPage({super.key});

  @override
  State<ProfileTabPage> createState() => _ProfileTabPageState();
}

class _ProfileTabPageState extends State<ProfileTabPage> {

  final nameTextEditingController = TextEditingController();
  final phoneTextEditingController = TextEditingController();
  final addressTextEditingController = TextEditingController();

  DatabaseReference userRef = FirebaseDatabase.instance.ref().child("drivers");

  Future<void> showDriverNameDialogAlert(BuildContext context, String name){

    nameTextEditingController.text = name;
    return showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: Text(
                "Update"
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    controller: nameTextEditingController,
                  )
                ],
              ),
            ),

            actions: [
              TextButton(
                  onPressed: (){
                    Navigator.pop(context);
                  },
                  child: Text("Cancel", style: TextStyle(color: Colors.red),)
              ),

              TextButton(
                  onPressed: (){
                    userRef.child(firebaseAuth.currentUser!.uid).update({
                      "name": nameTextEditingController.text.trim(),
                    }).then((value) {
                      nameTextEditingController.clear();
                      Fluttertoast.showToast(msg: "Updated successfully. \n Reload the app to see changes");
                    }).catchError((errorMessage){
                      Fluttertoast.showToast(msg: "Error Occured. \n $errorMessage");

                    });
                    Navigator.pop(context);
                  },
                  child: Text("Ok", style: TextStyle(color: Colors.black),)
              ),
            ],
          );
        }
    );
  }

  Future<void> showDriverPhoneDialogAlert(BuildContext context, String phone){

    phoneTextEditingController.text = phone;
    return showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: Text(
                "Update"
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    controller: phoneTextEditingController,
                  )
                ],
              ),
            ),

            actions: [
              TextButton(
                  onPressed: (){
                    Navigator.pop(context);
                  },
                  child: Text("Cancel", style: TextStyle(color: Colors.red),)
              ),

              TextButton(
                  onPressed: (){
                    userRef.child(firebaseAuth.currentUser!.uid).update({
                      "phone": phoneTextEditingController.text.trim(),
                    }).then((value) {
                      phoneTextEditingController.clear();
                      Fluttertoast.showToast(msg: "Updated successfully. \n Reload the app to see changes");
                    }).catchError((errorMessage){
                      Fluttertoast.showToast(msg: "Error Occured. \n $errorMessage");

                    });
                    Navigator.pop(context);
                  },
                  child: Text("Ok", style: TextStyle(color: Colors.black),)
              ),
            ],
          );
        }
    );
  }

  Future<void> showDriverAddressDialogAlert(BuildContext context, String address){

    addressTextEditingController.text = address;
    return showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: Text(
                "Update"
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextFormField(
                    controller: addressTextEditingController,
                  )
                ],
              ),
            ),

            actions: [
              TextButton(
                  onPressed: (){
                    Navigator.pop(context);
                  },
                  child: Text("Cancel", style: TextStyle(color: Colors.red),)
              ),

              TextButton(
                  onPressed: (){
                    userRef.child(firebaseAuth.currentUser!.uid).update({
                      "address": addressTextEditingController.text.trim(),
                    }).then((value) {
                      addressTextEditingController.clear();
                      Fluttertoast.showToast(msg: "Updated successfully. \n Reload the app to see changes");
                    }).catchError((errorMessage){
                      Fluttertoast.showToast(msg: "Error Occured. \n $errorMessage");

                    });
                    Navigator.pop(context);
                  },
                  child: Text("Ok", style: TextStyle(color: Colors.black),)
              ),
            ],
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {

    bool darkTheme = MediaQuery.of(context).platformBrightness == Brightness.dark;

    return  GestureDetector(
      onTap: (){
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            onPressed: (){
            Navigator.pop(context);
        },

          icon: Icon(
            Icons.arrow_back_ios,
            color: darkTheme? Colors.amber.shade400 : Colors.black,
          ),
        ),
          title: Text(
            "Profile",
            style: TextStyle(
              color: darkTheme? Colors.amber.shade400 : Colors.black,
            ),
          ),
          centerTitle: true,
          elevation: 0.0,

      ),

        body: ListView(
          padding: EdgeInsets.all(0),
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 50),
                child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(50),
                    decoration: BoxDecoration(
                      color: darkTheme? Colors.amber.shade400 : Colors.lightBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person, color: darkTheme ? Colors.black : Colors.white,),
                  ),

                  SizedBox(height: 30,),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("${onlineDriverData.name}",
                        style: TextStyle(
                          color: darkTheme? Colors.amber.shade400 : Colors.blue,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      IconButton(
                        onPressed: (){
                          showDriverNameDialogAlert(context, onlineDriverData.name!);
                        },

                        icon: Icon(
                          Icons.edit,
                          color: darkTheme? Colors.amber.shade400 : Colors.blue,

                        ),
                      )

                    ],

                  ),

                  Divider(
                    thickness: 1,
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${onlineDriverData.phone!}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      IconButton(onPressed: (){
                        showDriverAddressDialogAlert(context, onlineDriverData.phone!);
                      },
                        icon: Icon(
                            Icons.edit
                        ),)
                    ],
                  ), Divider(
                    thickness: 1,
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${onlineDriverData.address!}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      IconButton(onPressed: (){
                        showDriverAddressDialogAlert(context, onlineDriverData.address!);
                      },
                        icon: Icon(
                            Icons.edit
                        ),)
                    ],
                  ),

                  Divider(
                    thickness: 1,
                  ),
                  Text(
                    "${onlineDriverData.email!}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  SizedBox(height: 20,),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${onlineDriverData.car_model!} \n ${onlineDriverData.car_color!} (${onlineDriverData.car_number!})",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: darkTheme ? Colors.amber.shade400 : Colors.blue,
                        ),
                      ),

                      Image.asset(
                        onlineDriverData.car_type == "car" ? "images/car.png"
                            : onlineDriverData.car_type =="Bajaji" ? "images/bajaji.png"
                            : "images/boda.png",
                        scale: 2,
                      ),
                  ]
                  )


                ],
                ),
              ),
            )
          ],
        ),

    )
    );
  }
}
