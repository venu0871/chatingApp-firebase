import 'package:chating_app/helper/helper_function.dart';
import 'package:chating_app/pages/auth/chat_page.dart';
import 'package:chating_app/services/database_service.dart';
import 'package:chating_app/widgets/text_input_decoration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final searchCnt = TextEditingController();
  bool isLoading = false;
  QuerySnapshot? searchSnapshot;
  bool hasUserSearched = false;
  String userName = " ";
  bool isJoined = false;
  User? user;

  @override
  void initState() {
    getCurrentUserIdandName();
    super.initState();
  }

  getCurrentUserIdandName()async{
    await HelperFunction.getUserNameFromSF().then((value){
      setState(() {
        userName = value!;
      });
    });
    user = FirebaseAuth.instance.currentUser;
  }

  String getName(String r) {
    return r.substring(r.indexOf("_") + 1);
  }

  String getId(String res) {
    return res.substring(0, res.indexOf("_"));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 30,
        backgroundColor: Colors.red,
        
        centerTitle: true,
        title: Text(
          'Search',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 27,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.red,
            padding: EdgeInsets.symmetric(horizontal: 15,vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchCnt,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: "Search groups.....",
                      hintStyle: TextStyle(color: Colors.white,fontSize: 16)
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: (){
                    initiateSearchMethod();
                  },
                  child: Container(
                    height: 35,
                    width: 35,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(40),
                      
                    ),
                    child: Icon(Icons.search,color: Colors.white,),
                  ),
                )
              ],
            ),
          ),
          isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.red,strokeWidth: 3,))
          :groupList(),

        ],
      ),
    );
  }
  initiateSearchMethod()async{
    if(searchCnt.text.isNotEmpty){
      setState(() {
        isLoading = true;
      });
      await DatabaseService()
      .serachByName(searchCnt.text)
      .then((snapshot){
        setState(() {
          searchSnapshot = snapshot;
          isLoading = false;
          hasUserSearched = true;
        });
      });
    }
  }
  groupList(){
    return hasUserSearched 
    ? ListView.builder(
      shrinkWrap: true,
      itemCount: searchSnapshot!.docs.length,
      itemBuilder: (context,index){
        return groupTile(
            userName,
            searchSnapshot!.docs[index]['groupId'],
            searchSnapshot!.docs[index]['groupName'],
            searchSnapshot!.docs[index]['admin'],
        );
      }) 
      : Container();

  }

  joinedOrNot(String userName,String groupId,String groupName,String admin)async{
    await DatabaseService(uid: user!.uid).isUserJoined(groupName, groupId, userName).then((value){
      setState(() {
        isJoined = value;
      });
    });
  }
  Widget groupTile(String userName,String groupId,String groupName,String admin){
    //function to check whether user already exists in group
    joinedOrNot(userName,groupId,groupName,admin);
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
      leading: CircleAvatar(
        radius: 30,
        backgroundColor: Colors.red,
        child: Text(
          groupName.substring(0,1).toUpperCase(),
          style: TextStyle(color: Colors.white),
        ),
        
      ),
      title: Text(groupName,
      style: TextStyle(fontWeight: FontWeight.w600),),
      subtitle: Text("Admin: ${getName(admin)}"),
      trailing: InkWell(
        onTap: ()async{
          await DatabaseService(uid: user!.uid)
          .toggleGroupJoin(groupId, userName, groupName);
          if(isJoined){
            setState(() {
              isJoined = !isJoined;
            });
            showsnackBar(context, Colors.green, "Successfully joined be group");
            Future.delayed(Duration(seconds: 2),(){
              nextScreen(context, ChatPage(groupId: groupId, groupName: groupName, userName: userName));
            });
          }else{
            setState(() {
              isJoined = !isJoined;
              showsnackBar(context, Colors.red, "left the grop $groupName");
              Future.delayed(Duration(seconds: 2));
              
            });
          }
        },
        child: isJoined
         ? Container(
          padding: EdgeInsets.symmetric(vertical: 10,horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.black,
            border: Border.all(color: Colors.white,width: 1),
          ),
          child: Text("Joined",
          style: TextStyle(color: Colors.white,fontSize: 15),),
         )
         :Container(
          padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.red,
          ),
          child: Text("Join now",style: TextStyle(color: Colors.white),),
         ),
      ),
    );
  }
}