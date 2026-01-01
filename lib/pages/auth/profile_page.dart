import 'package:chating_app/pages/auth/home_page.dart';
import 'package:chating_app/services/auth_service.dart';
import 'package:flutter/material.dart';

import '../../widgets/text_input_decoration.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
 final  String userName;
 final  String email;
  const ProfilePage({super.key,required this.userName,required this.email});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AuthService authService = AuthService();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        elevation: 0,
        centerTitle: true,
        title: Text('Profile',
        style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 27)),
        leading: Builder( // Use a Builder to get the correct context
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu,color: Colors.white,size: 30,),
            onPressed: () => Scaffold.of(context).openDrawer(), // Open the drawer
          ),
        ),

        
      ),
      drawer: Drawer(
        child: ListView(
          children: [

            Icon(Icons.account_circle, size: 150, color: Colors.grey[700]),
            Text(
             widget. userName,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 30,),
            Divider(
              height: 2,
            ),
            ListTile(
              onTap: (){
                nextScreen(context, HomePage());
              },
              selectedColor: Colors.red,
              selected: true,
              leading: Icon(Icons.group),
              title: Text("Groups",style: TextStyle(color: Colors.black),),
              contentPadding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
            ),
            ListTile(
              onTap: (){
                Navigator.pop(context);
                 },
              selected: true,
              leading: Icon(Icons.group),
              title: Text("Profile",style: TextStyle(color: Colors.black),),
              contentPadding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
            ),
            ListTile(
              onTap: ()async{
                showDialog(
                 // barrierDismissible: false,
                  context: context, 
                  builder: (context){
                  return AlertDialog(
                    title: Text('Logout'),
                    content: Text('Are you sure you want to logout?'),
                    actions: [
                      IconButton(
                        onPressed: (){
                        Navigator.pop(context);
                      }, 
                      icon: Icon(
                        Icons.cancel,color: Colors.red
                      ,)),
                      
                      IconButton(
                        onPressed: ()async{
                       await authService. signOut();
                       Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_)=>LoginPage()), 
                        (route)=>false);
                      }, 
                      icon: Icon(Icons.done,color: Colors.green
                      ,))
                    ],
                  );
                });
                
              },
              
              leading: Icon(Icons.exit_to_app),
              title: Text("Logout",style: TextStyle(color: Colors.black),),
              contentPadding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
            ),

          ],
        ),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(vertical: 170,horizontal: 40),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(Icons.account_circle,
            size: 200,
            color: Colors.grey,),
            SizedBox(height: 15,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
            
              children: [
                Text('Full Name :',style: TextStyle(fontSize: 17,fontWeight: FontWeight.w700),),
                Text(widget.userName,style: TextStyle(fontSize: 17,fontWeight: FontWeight.w700),),
        
              ],
            ),
            Divider(height: 20,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Email :',style: TextStyle(fontSize: 17,fontWeight: FontWeight.w700),),
                Text(widget.email,style: TextStyle(fontSize: 17,fontWeight: FontWeight.w700),),


              ],
            )
          ],
        
        ),
      ),
    );
  }
}