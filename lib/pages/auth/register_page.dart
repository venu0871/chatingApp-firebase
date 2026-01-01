import 'package:chating_app/helper/helper_function.dart';
import 'package:chating_app/pages/auth/home_page.dart';
import 'package:chating_app/pages/auth/login_page.dart';
import 'package:chating_app/services/auth_service.dart';
import 'package:chating_app/widgets/text_input_decoration.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../shared/constants.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  String fullName="";
  String email = "";
  String password ="";

  final _formKey = GlobalKey<FormState>();
  String pattern =
      r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{7,}$';
  String emailPattern =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
  
  bool _isLoading = false;
  AuthService authService = AuthService();

  @override
  void dispose() {
   
    super.dispose();
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body:  Center(
        child: Form(
          key: _formKey,
          child: SafeArea(
            child:_isLoading 
        ? CircularProgressIndicator(color: Colors.red,strokeWidth: 5.0,)
        :  SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: size.height * 0.05),
                      Text(
                        'Groupie',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: size.width * 0.1,
                        ),
                      ),
        
                      Text(
                        'Create your account now to chat and explore',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: size.width * 0.03,
                        ),
                      ),
                      SizedBox(height: 20),
                      Image.asset(
                        'assets/images/register.jpg',
                        height: size.height * 0.28,
                        fit: BoxFit.cover,
                      ),
                      SizedBox(height: 10),
        
                      //Usere name formfield
                      TextFormField(
                        controller: _fullName,
                        validator: (value) {
                          final RegExp alphanumeric = RegExp(r'^[a-zA-Z0-9_-]+$');
                          if (value == null || value.isEmpty) {
                            return 'please enter flull name';
                          } else if (value.length < 3 || value.length > 14) {
                            return 'Username must be between 3 and 16 characters';
                          } else if (!alphanumeric.hasMatch(value)) {
                            return 'Username can only contain letters, numbers, underscores, or hyphens';
                          }
                          return null;
                        },
                        decoration: textInputDecoration.copyWith(
                          prefixIcon: Icon(
                            Icons.person,
                            color: Constants().primaryColor,
                          ),
                          hintText: 'Full Name',
                        ),
                      ),
                      SizedBox(height: 15),
        
                      //Email formfield
                      TextFormField(
                        controller: _email,
                        validator: (value) {
                          RegExp regex = new RegExp(emailPattern);
                          if (value == null || value.isEmpty) {
                            return 'please enter email';
                          } else if (!regex.hasMatch(value)) {
                            return 'please enter valid email';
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
                      //Password formfield
                      TextFormField(
                        controller: _password,
                        validator: (value) {
                          RegExp regExp = RegExp(pattern);
                          if (value == null || value.isEmpty) {
                            return 'please enter password';
                          } else if (value.length < 7) {
                            return 'Password length should be more than 7 characters';
                          } else if (!regExp.hasMatch(value)) {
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
                      //Register Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              register();
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Constants().primaryColor,
                          ),
                          child: Text(
                            'Register',
                            style: TextStyle(color: Colors.white, fontSize: 15),
                          ),
                        ),
                      ),
                      SizedBox(height: 15),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: "Already have an account? ",
                              style: TextStyle(fontSize: 15),
                            ),
                            TextSpan(
                              text: "login now",
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                fontSize: 15,
                                color: Colors.red,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  nextScreenReplac(context, LoginPage());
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
  void register() async{
    if(_formKey.currentState!.validate()){
      setState(() {
        fullName = _fullName.text;
        email = _email.text;
        password = _password.text;
        _isLoading = true;
      });
      await authService.
      registerUserWithEmailandPassword(fullName, email, password)
      .then((value)async{
        if(value == true) {
        //saving the shared preference state
        await HelperFunction.saveUserLoggedInStatus(true);
        await HelperFunction.saveUserEmailSF(email);
        await HelperFunction.saveUserNameSF(fullName);
        nextScreen(context, HomePage());

        }else{
          showsnackBar(context,Colors.red ,value);
            setState(() {
              _isLoading = false;
            });
        }
      });

    }
  }
}
