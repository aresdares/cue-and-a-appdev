import 'package:appdev_project/services/authentication.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../firebase_options.dart';
import '../databases/database.dart';
import '../services/note_editor.dart';
import '../themes/colors.dart';

class UiBuilder {
  //updated by FRONTEND
  static AppBar appBarBuilder(
    caller,
    String title, {
    bool accessNote = false,
    bool disableMenu = false,
//disableBack needed for root dashboard or else it breaks
    bool disableBack = false,
    bool enableSearch = false,
    TextEditingController? inSearch,
    void Function()? onSearch,
    void Function()? forSort,
    String? sortBy,
    int? sortIndex,
  }) {
    List<Widget> titleWidgets = [
      Text(
        title,
        style: TextStyle(
          color: AppColors.textMain,
          fontSize: 28,
          fontWeight: FontWeight.w900,
        ),
      ),
    ];

    if (accessNote) {
      titleWidgets.add(noteTitleBuilder(caller));
    }

    List<Widget> leadingWidgets = [SizedBox(width: 8)];

    if (!disableMenu) {
      leadingWidgets.add(
        Builder(
          builder: (context) {
            return menuButton(caller, context);
          },
        ),
      );
    }
    if (!disableBack) {
      leadingWidgets.add(backButton(caller, caller.context));
    }
    if (enableSearch) {
      leadingWidgets.add(searchBar(inSearch!, onSearch, forSort!, sortIndex!));
    }

    return AppBar(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent, //FRONTEND: won't change a lot other than if we scroll beyond the appbar point
      elevation: 0,
      toolbarHeight: 85,
      title: Column(mainAxisSize: MainAxisSize.min, children: titleWidgets),
      centerTitle: true,
      leadingWidth: enableSearch ? 420 : 160,
      leading: Row(spacing: 20, children: leadingWidgets),
      actions: caller.widget.userSettings.user != null
          ? <Widget>[
              Padding(
                padding: EdgeInsets.only(right: 24),
                child: pfpButton(caller),
              ),
            ]
          : null,
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: Divider(color: AppColors.borders, height: 1, thickness: 1),
        ),
      ),
    );
  }

  //updated by FRONTEND (not final)
  static Drawer drawerBuilder(caller) {
    return Drawer(
      width: 340,
      backgroundColor: AppColors.bg,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.tops),
            child: Align(
              child: Text(
                "Menu",
                style: TextStyle(
                  color: AppColors.textMain,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              children: [
                shuffleToggleButton(caller),
                filterCheckBox(caller),
                Divider(color: AppColors.borders, height: 24),
                scoringMode(caller),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Note Title - updated by FRONTEND
  static Widget noteTitleText(text) {
    return Text(
      'Note: $text',
      style: TextStyle(
        color: AppColors.borders,
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Menu Button - updated by FRONTEND
  static Widget menuButton(caller, context) {
    return Material(
      color: AppColors.tops,
      elevation: 2,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => caller.setState(() {
          Scaffold.of(context).openDrawer();
        }),
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(Icons.menu_rounded, color: AppColors.textMain, size: 35),
        ),
      ),
    );
  }

  // Back button meant for appbar - updated by FRONTEND
  static Widget backButton(caller, context) {
    return Container(
      padding: EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: AppColors.forwardBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Material(
        color: AppColors.tops,
        elevation: 2,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => caller.setState(() {
            if (context.mounted) {
              Navigator.pop(context);
            }
          }),
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(
              Icons.arrow_back_rounded,
              color: AppColors.forwardBlue,
              size: 35,
            ),
          ),
        ),
      ),
    );
  }

  // PFP button meant for appbar - updated by FRONTEND
  static Widget pfpButton(caller) {
    return PopupMenuButton(
      itemBuilder: (BuildContext context) => <PopupMenuEntry>[
        PopupMenuItem(
          onTap: () => confirmUser(context,false),
          child: ListTile(title: Text('Change Email')),
        ),
        PopupMenuItem(
          onTap: () => confirmUser(context,true),
          child: ListTile(title: Text('Change Password')),
        ),
        PopupMenuItem(
          onTap: () {
            Authentication auth = Authentication();
            caller.setState(() {
              print("logging out");
              auth.signOut(); //logout();
              print(caller.widget.userSettings);
              caller.widget.userSettings.clearUser();
            });
          },
          child: ListTile(title: Text('Logout')),
        ),
      ],
      child: Material(
        color: AppColors.tops,
        elevation: 2,
        shape: CircleBorder(),
        child: const CircleAvatar(
          radius: 24, // ADJUST FOR FRONTEND
          backgroundImage: NetworkImage(
            'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=thumbnail_unscaled',
          ), // PLACEHOLDER
          backgroundColor: Colors.grey,
        ),
      ),
    );
  }
static void confirmUser(BuildContext context, bool changePassword){
    //For name changing
    final textVal = TextEditingController();

    showDialog(
      //Differentiated context and thisIsEditContext cuz a lot of things didnt work when I didnt differentiate them
      context: context,
      builder: (BuildContext thisIsEditContext) {
        return StatefulBuilder(
          builder: (thisIsEditContext, setState) {
            return AlertDialog(
              title: Row(children: [Text("Confirm User Credentials")]),
              content: SizedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 20,
                  children: [
                    Row(
                      children: [
                        Text("Confirm Password: "),
                        SizedBox(
                          width: 200,
                          child: TextField(controller: textVal),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () async{
                            Authentication auth=Authentication();
                            SnackBar snackBar;
                            bool success=false;
                            try{
                              print(textVal.text.trim());
                              success=await auth.reauthUser(textVal.text.trim());
                              if (success) {
                                snackBar = SnackBar(content: Text("Successfully Authenticated"));
                              } else {
                                snackBar = SnackBar(content: Text("Incorrect password. Please try again."));
                              }
                            }
                            on FirebaseAuthException catch(e){
                              snackBar=SnackBar(content: Text(e.message??"An Error Occured during Reauthentication"));
                            }
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            if (success){
                              changeAccount(context, changePassword);
                            }
                          },
                          child: Text("Submit"),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(thisIsEditContext),
                          child: Text("Cancel"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  
  static void changeAccount(BuildContext context, bool changePassword){
    //For name changing
    final textVal = TextEditingController();

    showDialog(
      //Differentiated context and thisIsEditContext cuz a lot of things didnt work when I didnt differentiate them
      context: context,
      builder: (BuildContext thisIsEditContext) {
        return StatefulBuilder(
          builder: (thisIsEditContext, setState) {
            return AlertDialog(
              title: Row(children: [Text("Change ${(changePassword)?"Password":"Email"}")]),
              content: SizedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 20,
                  children: [
                    Row(
                      children: [
                        Text("New ${(changePassword)?"Password":"Email"}: "),
                        SizedBox(
                          width: 200,
                          child: TextField(controller: textVal),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () async{
                            Authentication auth=Authentication();
                            SnackBar snackBar;
                            if(!changePassword){
                              try{
                                await auth.changeEmail(textVal.text.trim());
                                snackBar=SnackBar(content: Text("Successfully sent Email Change Link to New Email"));
                              }
                              on FirebaseAuthException catch(e){
                                if(e.code!='requires-recent-login'){
                                  snackBar=SnackBar(content: Text(e.code));
                                }
                                else{
                                  snackBar=SnackBar(content: Text("An Error Occured during Confirmation of Credentials"));
                                }
                              }
                              ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            }
                            else{
                              try{
                                await auth.changePassword(textVal.text.trim());
                                snackBar=SnackBar(content: Text("Successfully changed Password"));
                              }
                              on FirebaseAuthException catch(e){
                                if(e.code!='requires-recent-login'){
                                  snackBar=SnackBar(content: Text(e.code));
                                }
                                else{
                                  snackBar=SnackBar(content: Text("An Error Occured during Confirmation of Credentials"));
                                }
                              }
                            }
                            ScaffoldMessenger.of(context).showSnackBar(snackBar);
                            //Double popping to go back to root widget
                            Navigator.pop(thisIsEditContext);
                            Navigator.pop(thisIsEditContext);
                            //Pls reco something better
                            await Future.delayed(Duration(seconds: 5));
                            ScaffoldMessenger.of(context).clearSnackBars();
                          },
                          child: Text("Submit"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            //Double popping to go back to root widget
                            Navigator.pop(thisIsEditContext);
                            Navigator.pop(thisIsEditContext);
                            //Pls reco something better
                          },
                          child: Text("Cancel"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  //updated by FRONTEND
  static Widget shuffleToggleButton(caller) {
    return CheckboxListTile(
      activeColor: AppColors.forwardBlue,
      title: Text(
        "Shuffle flashcard/question order",
        style: TextStyle(color: AppColors.textMain, fontSize: 15),
      ),
      value: caller.widget.userSettings.shuffle,
      onChanged: (bool? value) => caller.setState(() {
        value ??= true;
        caller.widget.userSettings.shuffle = value!;
      }),
    );
  }

  //updated by FRONTEND
  static Widget filterCheckBox(caller) {
    return CheckboxListTile(
      activeColor: AppColors.forwardBlue,
      title: Text(
        "Only allow key nouns/verbs as blanks",
        style: TextStyle(color: AppColors.textMain, fontSize: 15),
      ),
      value: caller.widget.userSettings.filterWords,
      onChanged: (bool? value) => caller.setState(() {
        value ??= true;
        caller.widget.userSettings.filterWords = value!;
      }),
    );
  }

  static Widget scoringMode(caller) {
    String text = "Track Progress: ";
    text += caller.widget.userSettings.flashScoring ? "ON" : "OFF";

    return ElevatedButton(
      onPressed: () => caller.setState(() {
        caller.widget.userSettings.flashScoring =
            !caller.widget.userSettings.flashScoring;
      }),
      child: Text(text),
    );
  }

  static Widget searchBar(
    TextEditingController inSearch,
    void Function()? onSearch,
    void Function() forSort,
    int sortIndex,
  ) {
    return Row(
      children: [
        SizedBox(
          height: 40,
          width: 200,
          child: TextFormField(
            controller: inSearch,
            onFieldSubmitted: (_) => onSearch?.call(),
          ),
        ),
        IconButton(onPressed: onSearch, icon: Icon(Icons.search)),
        IconButton(
          onPressed: () {
            forSort();
          },
          icon: Icon(Icons.sort),
        ),
      ],
    );
  }

  // Logic function. Ignore for frontend
  static Widget noteTitleBuilder(caller) {
    //  TITLE + LISTENER
    return StreamBuilder<Note>(
      //  streamNote from my note_editor.dart
      //
      stream: NoteEditor().streamNote(caller, caller.widget.noteId),
      //  builder boilerplate
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return noteTitleText('Loading Title...');
        }
        return noteTitleText(snapshot.data!.title);
      },
    );
  }
}
