import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../global/global.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) :super(key: key);


  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final nameTextEditingControlller = TextEditingController();
  final phoneTextEditingControlller = TextEditingController();
  final addressTextEditingControlller = TextEditingController();

  DatabaseReference userRef = FirebaseDatabase.instance.ref().child("users");


  Future<void> showUserNameDialogAlert(BuildContext context, String name){

  nameTextEditingControlller.text = name;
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
                  controller: nameTextEditingControlller,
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
                    "name": nameTextEditingControlller.text.trim(),
                  }).then((value) {
                    nameTextEditingControlller.clear();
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

  Future<void> showUserPhoneDialogAlert(BuildContext context, String phone){

    phoneTextEditingControlller.text = phone;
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
                    controller: phoneTextEditingControlller,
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
                      "phone": phoneTextEditingControlller.text.trim(),
                    }).then((value) {
                      phoneTextEditingControlller.clear();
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
  Future<void> showUserAddressDialogAlert(BuildContext context, String address){

    addressTextEditingControlller.text = address;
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
                    controller: addressTextEditingControlller,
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
                      "address": addressTextEditingControlller.text.trim(),
                    }).then((value) {
                      addressTextEditingControlller.clear();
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
    return GestureDetector(
      onTap: (){
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar:AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            onPressed: (){
              Navigator.pop(context);
            },
            icon: Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
            ),
          ),
          title: Text(
            "Profile screen", style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black),
          ),
          centerTitle:true,
          elevation: 0.0,
        ) ,
        body: Center(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 50),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(50),
                  decoration: BoxDecoration(
                    color: Colors.lightBlue,
                    shape: BoxShape.circle,
                  ),

                  child: Icon(Icons.person, color: Colors.white,),
                ),

                SizedBox(height: 30,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${userModelCurrentInfo!.name!}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    IconButton(onPressed: (){
                      showUserNameDialogAlert(context, userModelCurrentInfo!.name!);
                    },
                    icon: Icon(
                      Icons.edit
                    ),)
                  ],
                ),

                Divider(
                  thickness: 1,
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${userModelCurrentInfo!.phone!}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    IconButton(onPressed: (){
                      showUserPhoneDialogAlert(context, userModelCurrentInfo!.phone!);
                    },
                      icon: Icon(
                          Icons.edit
                      ),)
                  ],
                ),


                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${userModelCurrentInfo!.address!}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    IconButton(onPressed: (){
                      showUserAddressDialogAlert(context, userModelCurrentInfo!.address!);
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
                  "${userModelCurrentInfo!.email!}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

              ],
            ),
          ),
        ),

      ),
    );
  }
}
