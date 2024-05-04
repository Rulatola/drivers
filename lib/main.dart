import 'package:drivers/screens/register_screen.dart';
import 'package:drivers/themeProvider/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'infoHandler/app_info.dart';


Future<void> main() async {
  runApp(const MyApp());
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: const FirebaseOptions(
          apiKey: "AIzaSyCWxJai81UMIBR4Xt5M5aLytwnmBKtbX00",
          appId: "1:768669811894:android:c46a91e4ff81ec1e7a1217",
          messagingSenderId: "768669811894",
          projectId: "ridesharing-1edff")
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AppInfo()),
      ],
      child: MaterialApp(
        title: 'Dynamic Ride Sharing',
        themeMode: ThemeMode.system,
        theme: MyTheme.lightTheme,
        darkTheme: MyTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: RegisterScreen(),
      ),
    );
  }
}
