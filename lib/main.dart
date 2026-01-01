import 'package:chating_app/helper/helper_function.dart';
import 'package:chating_app/pages/auth/home_page.dart';
import 'package:chating_app/pages/auth/login_page.dart';
import 'package:chating_app/shared/constants.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if(kIsWeb){
    //run the initialization for web
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: Constants.apiKey, 
        appId: Constants.appId, 
        messagingSenderId: Constants.messagingSenderId, 
        projectId: Constants.projectId)
    );

  }else{
    //run the initilizatin for android, ios
    await Firebase.initializeApp();

  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    getUserLoggedInStatus();
  }

  void getUserLoggedInStatus() async {
    await HelperFunction.getUserLoggednStatus().then(
      (value) {
        if(value != null){
          setState(() {
            _isSignedIn = value;
          });
        }
      }   //_isSignedIn = value ?? false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primaryColor: Constants().primaryColor,
        scaffoldBackgroundColor: Colors.white,
      ),
      debugShowCheckedModeBanner: false,
      home: _isSignedIn ? HomePage() : LoginPage(),
    );
  }
}
