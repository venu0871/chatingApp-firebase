import 'package:chating_app/helper/helper_function.dart';
import 'package:chating_app/pages/auth/login_page.dart';
import 'package:chating_app/pages/auth/profile_page.dart';
import 'package:chating_app/pages/auth/search_page.dart';
import 'package:chating_app/services/auth_service.dart';
import 'package:chating_app/services/database_service.dart';
import 'package:chating_app/shared/constants.dart';
import 'package:chating_app/widgets/group_tile.dart';
import 'package:chating_app/widgets/text_input_decoration.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String userName ="";
  String email ="";
  AuthService authService = AuthService();
  Stream? groups;
   bool isLoading = false;
   String groupName = " ";


  @override
  void initState() {
    gettingUserData();
    super.initState();
  }

  //string manipulation
  String getId(String res){
    return res.substring(0,res.indexOf("_"));
  }

  String getName(String res){
    return res.substring(res.indexOf("_")+1);
  }

  void gettingUserData()async{
    await HelperFunction.getUserEmailFromSF().then((value){
      setState(() {
        email = value! ;
      });
    });
    await HelperFunction.getUserNameFromSF().then((value){
      setState(() {
        userName = value!;
      });
    });
  // getting the list of snapshots in our stream
  await DatabaseService(uid: FirebaseAuth.instance.currentUser!.uid).getUserGroups().then((snapshot){
    setState(() {
      groups = snapshot;
    });
  });

  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        elevation: 0,
        centerTitle: true,

        title: Text(
          'Groups',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: size.width * 0.07,
            color: Colors.white,
          ),
        ),
        leading: Builder( // Use a Builder to get the correct context
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu,color: Colors.white,size: 30,),
            onPressed: () => Scaffold.of(context).openDrawer(), // Open the drawer
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              nextScreen(context, SearchPage());
            },
            icon: Icon(Icons.search, color: Colors.white, size: 30),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [

            Icon(Icons.account_circle, size: 150, color: Colors.grey[700]),
            Text(
              userName,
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
                Navigator.pop(context);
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
                nextScreenReplac(context, ProfilePage(userName: userName, email: email));
              },
              
              leading: Icon(Icons.group),
              title: Text("Profile",style: TextStyle(color: Colors.black),),
              contentPadding: EdgeInsets.symmetric(horizontal: 20,vertical: 5),
            ),
            ListTile(
              onTap: ()async{
                showDialog(
                  barrierDismissible: false,
                  context: context, builder: (context){
                  return AlertDialog(
                    title: Text('Logout'),
                    content: Text('Are you sure you want to logout?'),
                    actions: [
                      IconButton(onPressed: (){
                        Navigator.pop(context);
                      }, 
                      icon: Icon(Icons.cancel,color: Colors.red
                      ,)),
                      
                      IconButton(onPressed: ()async{
                       await authService. signOut();
                       
                       Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_)=>LoginPage()), (route)=>false);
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
      body: groupList(),
      floatingActionButton: FloatingActionButton(
        onPressed: (){
        popUpDialog(context);
      },
      shape: CircleBorder(),
      backgroundColor: Colors.red,
      child: Icon(Icons.add,color: Colors.white,size: 30,),),
      
    );
  }
 void popUpDialog(BuildContext context){
    showDialog(
      barrierDismissible: false,
      context: context, 
      builder: (context){
      return StatefulBuilder(
        builder: (context, setState) {
        return AlertDialog(
          title: Text('Create a group',
          textAlign: TextAlign.left,),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              isLoading == true
              ? Center(child: CircularProgressIndicator(color: Colors.red,strokeWidth: 2,))
              :TextField(
                onChanged: (value){
                  setState(() {
                    groupName = value;
                  });
                },
                style: TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Constants().primaryColor),
                    borderRadius: BorderRadius.circular(20)
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.red),
                    borderRadius: BorderRadius.circular(20)
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.green),
                    borderRadius: BorderRadius.circular(20)
                  ),
        
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(onPressed: (){
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Constants().primaryColor,
              shape: RoundedRectangleBorder()
            ),
             child: Text('CANCEL',style: TextStyle(color: Colors.white),)),
             
        
             ElevatedButton(
              onPressed: () async{
              if(groupName!= ""){
                setState((){
                  isLoading = true;
                });
                DatabaseService(uid: FirebaseAuth.instance.currentUser!.uid)
                .createGroup(userName,FirebaseAuth.instance.currentUser!.uid, groupName)
                .whenComplete((){
                  isLoading = false;
                });
                Navigator.of(context).pop();
                showsnackBar(context, Colors.green, "Group created successfully.");
              }
             },
            style: ElevatedButton.styleFrom(
              backgroundColor: Constants().primaryColor,
              shape: RoundedRectangleBorder()
              
            ),
             child: Text('CREATE',style: TextStyle(color: Colors.white),)),
          ],
        );
        }
      );
      
    });

  }
   groupList(){
    return StreamBuilder(
      stream: groups, 
      builder: (context, AsyncSnapshot snapshot){
        //make some checks
        if(snapshot.hasData){
          if(snapshot.data['groups'] != null){
            if(snapshot.data['groups'].length != 0){
              return ListView.builder(
                itemCount: snapshot.data['groups'].length,
                itemBuilder: (context,index){
                  int reverseIndex = snapshot.data['groups'].length - index - 1;
              
                  return GroupTile(
                    groupId: getId(snapshot.data['groups'][reverseIndex]),
                    groupName: getName(snapshot.data['groups'][reverseIndex]),
                    userName: snapshot.data['fullName'],                  
                  );

              });
            }else{
              return noGroupWidget();
            }

          }else{
            return noGroupWidget();
          }
        }else{
          return Center(child: CircularProgressIndicator(color: Colors.red,strokeWidth: 3,));
        }
      });


  }

  noGroupWidget(){
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 25),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
          GestureDetector(
            onTap: (){
              popUpDialog(context);
            },
            child: Icon(Icons.add_circle,
            color: Colors.grey[700],size: 75,),
          ),
          SizedBox(height: 20,),
          Text("you've not joined any groups, tap on the add icon to create a group or also search from top search button.",
          textAlign: TextAlign.center,),
      ]
    ),
  );
  }
}
