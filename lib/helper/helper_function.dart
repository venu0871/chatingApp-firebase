// import 'package:shared_preferences/shared_preferences.dart';

// class HelperFunction {

//   //keys
//   static String userLoggedInkey = 'LOGGEDINKEY';
//   static String userNameKey = 'USERNAMEKEY';
//   static String userEmailKey = 'USEREMAILKEY';


//   //saving the data to SF 
//   static Future<bool>saveUserLoggedInStatus(bool isUserLoggedIn)async{
//     SharedPreferences sf = await SharedPreferences.getInstance();
//     return await sf.setBool(userLoggedInkey, isUserLoggedIn);

//   }static Future<bool>saveUserNameSF(String userName)async{
//     SharedPreferences sf = await SharedPreferences.getInstance();
//     return await sf.setString(userNameKey, userName);

//   }static Future<bool>saveUserEmailSF(String userEmail)async{
//     SharedPreferences sf = await SharedPreferences.getInstance();
//     return await sf.setString(userEmailKey, userEmail);
//   }


//   // getting the data from SF
//   static Future<bool?>getUserLoggednStatus()async{
//     SharedPreferences sf = await SharedPreferences.getInstance();
//     return sf.getBool(userLoggedInkey);
//   }
  
//   static Future<String?>getUserEmailFromSF()async{
//     SharedPreferences sf = await SharedPreferences.getInstance();
//     return sf.getString(userEmailKey);
//   }
  
//   static Future<String?>getUserNameFromSF()async{
//     SharedPreferences sf = await SharedPreferences.getInstance();
//     return sf.getString(userNameKey);
//   }
// }

import 'package:shared_preferences/shared_preferences.dart';

class HelperFunction {
  //keys
  static String userLoggedInKey = "USERLOGGEDINKEY";
  static String userNameKey = "USERNAMEKEY";
  static String userEmailKey = "USEREMAILKEY";


  //save data to SF
  static Future<bool>saveUserLoggedInStatus(bool isUserLoggedIn)async{
    SharedPreferences sf = await SharedPreferences.getInstance();
    return await sf.setBool(userLoggedInKey, isUserLoggedIn);
  }static Future<bool>saveUserNameSF(String userName)async{
    SharedPreferences sf = await SharedPreferences.getInstance();
    return await sf.setString(userNameKey, userName);
  }static Future<bool>saveUserEmailSF(String userEmail)async{
    SharedPreferences sf = await SharedPreferences.getInstance();
    return await sf.setString(userEmailKey, userEmail);
  }


  //getting data from SF
  static Future<bool?>getUserLoggednStatus()async{
    SharedPreferences sf = await SharedPreferences.getInstance();
    return sf.getBool(userLoggedInKey);
  }static Future<String?>getUserNameFromSF()async{
    SharedPreferences sf = await SharedPreferences.getInstance();
    return sf .getString(userNameKey);
  }static Future<String?>getUserEmailFromSF()async{
    SharedPreferences sf = await SharedPreferences.getInstance();
    return sf.getString(userEmailKey);
  }
}