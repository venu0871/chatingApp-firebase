import 'package:chating_app/shared/constants.dart';
import 'package:flutter/material.dart';

final textInputDecoration = InputDecoration(
  border: OutlineInputBorder(),
  errorStyle: TextStyle(fontSize: 15),
  hintStyle: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: Colors.black38,
  ),
  focusedBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Colors.blue, width: 2),
  ),

  errorBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Constants().primaryColor, width: 2),
  ),

  enabledBorder: OutlineInputBorder(
    borderSide: BorderSide(color: Colors.green, width: 2),
  ),
);

void nextScreen(context, page) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => page));
}

void nextScreenReplac(context, page) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (contex) => page),
  );
}

void showsnackBar( BuildContext context, Color color, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: TextStyle(fontSize: 14)),
      backgroundColor: color,
      duration: Duration(seconds: 2),
      action: SnackBarAction(
        label: 'Ok',
        onPressed: () {},
        textColor: Colors.white,
      ),
    ),
  );
}
