import 'package:chating_app/pages/auth/home_page.dart';
import 'package:chating_app/pages/auth/register_page.dart';
import 'package:chating_app/services/auth_service.dart';
import 'package:chating_app/services/database_service.dart';
import 'package:chating_app/shared/constants.dart';
import 'package:chating_app/widgets/text_input_decoration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../helper/helper_function.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String email ="";
  String password = ""; 
  bool _isLoading = false;
  String pattern =
      r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{7,}$';
  String emailPattern =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';

  AuthService authService = AuthService();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body:  Center(
        child:_isLoading
      ? CircularProgressIndicator(color: Colors.red,strokeWidth: 3,)
      : SingleChildScrollView(
           child: SafeArea(
             child: Form(
               key: _formKey,
               child: Padding(
                 padding: const EdgeInsets.symmetric(horizontal: 20),
                 child: ConstrainedBox(
                   constraints: BoxConstraints(maxWidth: 400),
                   child:Column( 
                     crossAxisAlignment: CrossAxisAlignment.center,
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       SizedBox(height: size.height * 0.05),
                       Text(
                         'Groupie',
                         style: TextStyle(
                           fontSize: size.width * 0.1,
                           fontWeight: FontWeight.w600,
                         ),
                       ),
                       Text(
                         'Login now to see what they are talking!',
                         style: TextStyle(
                           fontWeight: FontWeight.w600,
                           fontSize: size.width * 0.03,
                         ),
                       ),
                       SizedBox(height: 20),
                       Image.asset(
                         'assets/images/login.jpg',
                         fit: BoxFit.cover,
                         height: size.height * 0.25,
                       ),
                       SizedBox(height: 10),
                   
                       //email field
                       TextFormField(
                         controller: _email,
                         keyboardType: TextInputType.emailAddress,
                         validator: (value) {
                           RegExp regex = RegExp(emailPattern);
                           if (value == null || value.isEmpty) {
                             return 'please enter the email';
                           } else if (!regex.hasMatch(value)) {
                             return 'please enter the valied email';
                           }
                           return null;
                         },
                         decoration: textInputDecoration.copyWith(
                           prefixIcon: Icon(
                             Icons.email,
                             color: Constants().primaryColor,
                           ),
                           hintText: 'Email',
                         ),
                       ),
                   
                       SizedBox(height: 15),
                       TextFormField(
                         controller: _password,
                         obscureText: true,
                         obscuringCharacter: 'x',
                         validator: (value) {
                           final regex = RegExp(pattern);
                           if (value == null || value.isEmpty) {
                             return 'please ente the password';
                           } else if (value.length < 7) {
                             return 'Must be more than 7 charater';
                           } else if (!regex.hasMatch(value)) {
                             return 'Password must contain upper, lower, digit & special character';
                           }
                           return null;
                         },
                         decoration: textInputDecoration.copyWith(
                           prefixIcon: Icon(
                             Icons.lock,
                             color: Constants().primaryColor,
                           ),
                           hintText: 'Password',
                         ),
                       ),
                       SizedBox(height: 20),
                       //sign in button
                       SizedBox(
                         width: double.infinity,
                         child: ElevatedButton(
                           onPressed: () {
                             setState(() {
                               login();
                             });
                           },
                           style: ElevatedButton.styleFrom(
                             backgroundColor: Constants().primaryColor,
                           ),
                           child: Text(
                             'Sign in',
                             style: TextStyle(
                               fontWeight: FontWeight.w600,
                               color: Colors.white,
                               fontSize: 15,
                             ),
                           ),
                         ),
                       ),
                       SizedBox(height: 15),
                       Text.rich(
                         TextSpan(
                           children: [
                             TextSpan(text: "Don't have an account? "),
                             TextSpan(
                               text: 'Register here',
                               style: TextStyle(
                                 color: Colors.red,
                                 decoration: TextDecoration.underline,
                               ),
                               recognizer: TapGestureRecognizer()
                                 ..onTap = () {
                                   nextScreen(context, RegisterPage());
                                 },
                             ),
                           ],
                         ),
                       ),
                   
                       SizedBox(height: size.height * 0.1),
                     ],
                   ),
                 ),
               ),
             ),
           ),
         ),
      ),
    );
  }

  void login()async{
    if(_formKey.currentState!.validate()){
      setState(() {
      
        email = _email.text;
        password = _password.text;
        _isLoading = true;
      });
      await authService.
      loginWithUserNameandPassword(email, password)
      .then((value)async{
        if(value == true) {
        QuerySnapshot snapshot = await DatabaseService(uid: FirebaseAuth.instance.currentUser!.uid)
          .gettingUserData(email);
      //saving the value to our shared preferences
        await HelperFunction.saveUserLoggedInStatus(true);
        await HelperFunction.saveUserEmailSF(email);
        await HelperFunction.saveUserNameSF(snapshot.docs[0]['fullName']);
        
        nextScreen(context, HomePage());

        }else{
          showsnackBar(context,Colors.red ,value.toString());
            setState(() {
              _isLoading = false;
            });
        }
      });

    }
  }
}
