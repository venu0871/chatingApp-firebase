import 'package:chating_app/pages/auth/group_info.dart';
import 'package:chating_app/services/database_service.dart';
import 'package:chating_app/widgets/message_tile.dart';
import 'package:chating_app/widgets/text_input_decoration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  final String groupId;
  final String groupName;
  final String userName;

  const ChatPage({
    super.key,
    required this.groupId,
    required this.groupName,
    required this.userName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  Stream<QuerySnapshot>? chats;
  final messageCnt = TextEditingController();
  String admin = "";

  @override
  void initState() {
    getChatandAdmin();
    super.initState();
  }

  getChatandAdmin(){
    DatabaseService().getChats(widget.groupId).then((val){
      setState(() {
        chats = val;
      });
    });

    DatabaseService().getGroupAdmin(widget.groupId).then((val){
      setState(() {
        admin = val;
      });
    });

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: Text(
          widget.groupName,
          style: TextStyle(
            color: Colors.white,
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        backgroundColor:Colors.red,
        actions: [
          IconButton(onPressed: (){
            nextScreen(context, GroupInfo(
              groupId: widget.groupId,
              groupName: widget.groupName,
              adminName: admin,
            ));
          }, 
          icon: Icon(Icons.info,size: 30,color: Colors.white,))
        ],
      ),
      body:Stack(
        children: [
          //chat messages here
            chatMessage(),
          Container(
            alignment: Alignment.bottomCenter,
            width: MediaQuery.of(context).size.width,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20,vertical: 18),
              width: MediaQuery.of(context).size.width,
              color: Colors.grey[700],
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: messageCnt,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(color: Colors.white38,fontSize: 16,),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  SizedBox(width: 12,),
                  GestureDetector(
                    onTap: (){
                      sendMessage();
                    },
                    child: Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(30)
                      ),
                      child: Icon(Icons.send,color: Colors.white,),
                    ),
                  )


                ],
              ),
            ),
          )
        ],
      ) ,
    );
  }
  chatMessage(){
    return StreamBuilder(
      stream: chats, 
      builder: (context, AsyncSnapshot snapshot){
        return snapshot.hasData
        ? ListView.builder(
          itemCount: snapshot.data.docs.length,
          itemBuilder: (context,index){
            return MessageTile(
              message: snapshot.data.docs[index]['message'], 
              sender: snapshot.data.docs[index]['sender'], 
               sentByMe: widget.userName == 
               snapshot.data.docs[index]['sender']
              );

          })
          :Container(); 
      });

  }

  sendMessage(){
    if(messageCnt.text.isNotEmpty){
      Map<String,dynamic>chatMessageMap={
        "message":messageCnt.text,
        "sender":widget.userName,
        "time":DateTime.now().microsecondsSinceEpoch,
      };

      DatabaseService().sendMessage(widget.groupId, chatMessageMap);
      setState(() {
        messageCnt.clear();
      });
    }
  }
}
