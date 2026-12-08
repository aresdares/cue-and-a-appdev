import 'package:appdev_project/services/authentication.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../databases/database.dart';
import '../services/note_editor.dart';
import '../themes/colors.dart';
import '../pages/flashcard_page.dart';

class UiBuilder {
  //updated by FRONTEND
<<<<<<< HEAD
  static AppBar appBarBuilder(caller, String title, {bool accessNote = false, bool hideStudyAccess = false, bool disableMenu = false, bool disableBack = false, bool enableSearch = false, TextEditingController? inSearch, void Function()? onSearch,void Function()? forSort, String? sortBy, int? sortIndex}){
    List<Widget> titleWidgets = [Text(
      title, 
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: AppColors.textMain, fontSize: 28, fontWeight: FontWeight.w900, height: 1.1)
    )];
=======
  static AppBar appBarBuilder(
    caller,
    String title, {
    bool accessNote = false,
    bool disableMenu = false,
    bool hideStudyAccess = false,
//disableBack needed for root dashboard or else it breaks
    bool disableBack = false,
    bool enableSearch = false,
    TextEditingController? inSearch,
    void Function()? onSearch,
    void Function()? forSort,
    String? sortBy,
    int? sortIndex,
  }) {
    final bool isCentered = caller.widget is FlashcardPage;
    List<Widget> titleWidgets = [
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.textMain,
          fontSize: (MediaQuery.sizeOf(caller.context).width < 600)?20:28,
          fontWeight: FontWeight.w900,
          height: 1.1,
        ),
      ),
    ];
>>>>>>> b448a139dd6e90344135777abef95d0f918429b4

    if (accessNote) {
      titleWidgets.add(noteTitleBuilder(caller));
    }

    if (sortBy != null) {
      titleWidgets.add(
        Padding(
          padding: EdgeInsets.only(top: 2),
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: AppColors.textMain, fontSize: (MediaQuery.sizeOf(caller.context).width < 600)?10:13, fontWeight: FontWeight.bold),
              children: [
                TextSpan(text: "Arranged by: "),
                TextSpan(text: sortBy,
                style: TextStyle(color: AppColors.forwardBlue, fontWeight: FontWeight.bold))
              ]
            ),
          )
        )
      );
    }

    List<Widget> leadingWidgets = [
      SizedBox(width: (MediaQuery.sizeOf(caller.context).width < 600)?5:3)
    ];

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

    double computedLead = (MediaQuery.sizeOf(caller.context).width < 600)?5:16;
    if (!disableMenu) computedLead += (MediaQuery.sizeOf(caller.context).width < 600)?44:70;
    if (!disableBack) computedLead += (MediaQuery.sizeOf(caller.context).width < 600)?80/1.5:80;
    //if (enableSearch) computedLead += 285;

    return AppBar(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent, 
      elevation: 0,
      toolbarHeight: (MediaQuery.sizeOf(caller.context).width < 600)?80:85,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isCentered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: titleWidgets
      ),
      centerTitle: isCentered,
      leadingWidth: computedLead,
      leading: Row(
        spacing: (MediaQuery.sizeOf(caller.context).width < 600)?10:20,
        children: leadingWidgets,
      ),
      actions: [
        if (enableSearch)...[
<<<<<<< HEAD
          searchBar(inSearch ?? TextEditingController(), onSearch, forSort,sortIndex??0, hintText: accessNote ? "Find in $title..." : ''),
          SizedBox(width: 15)
=======
          searchBar(inSearch ?? TextEditingController(), onSearch, forSort,sortIndex ?? 0,caller.context, hintText: accessNote ? "Find in $title..." : ''),
<<<<<<< HEAD
          SizedBox(width: (MediaQuery.sizeOf(caller.context).width < 600)?5:15)
>>>>>>> cd181e08bc22a95e3b69565d42bc42ea88f11d68
=======
          SizedBox(width: (MediaQuery.sizeOf(caller.context).width < 600)?4:15)
>>>>>>> fb20cf125c312c890b19f876216f6df9c7171e55
        ],
        SizedBox(width: (MediaQuery.sizeOf(caller.context).width < 600)?4:20),
        if (accessNote && !hideStudyAccess && caller.widget is! FlashcardPage)...[
          quickAccessStudyButton(
            caller,
            accent: AppColors.flashcards,
            icon: Icons.style_outlined,
            tooltip: "Flashcards",
            onTap: () {
              Navigator.push(caller.context,
              MaterialPageRoute(builder: (context) => FlashcardPage(userSettings: caller.widget.userSettings, noteId: caller.widget.noteId, flashcard: true)));
            }
          ),
          SizedBox(width: (MediaQuery.sizeOf(caller.context).width < 600)?10:20),
          quickAccessStudyButton(
            caller,
            accent: AppColors.fibs,
            icon: Icons.edit_note_rounded,
            tooltip: "Fill in the Blanks",
            onTap: () {
              Navigator.push(caller.context,
              MaterialPageRoute(builder: (context) => FlashcardPage(userSettings: caller.widget.userSettings, noteId: caller.widget.noteId, flashcard: false)));
            }
          ),
          SizedBox(width: (MediaQuery.sizeOf(caller.context).width < 600)?15:30),
        ],
        if (caller.widget.userSettings.user != null)
        Padding(
          padding: EdgeInsets.only(right: (MediaQuery.sizeOf(caller.context).width < 600)?10.0:24),
          child: pfpButton(caller)
        ),
      ],
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: Divider(color: AppColors.borders, height: 1, thickness: 1),
        ),
      ),
    );
  }

  //updated by FRONTEND
  static Drawer drawerBuilder(caller){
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
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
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
          width: (MediaQuery.sizeOf(caller.context).width < 600)?32:50,
          height: (MediaQuery.sizeOf(caller.context).width < 600)?32:50,
          child: Icon(Icons.menu_rounded, color: AppColors.textMain, size: (MediaQuery.sizeOf(caller.context).width < 600)?35/1.5:35),
        ),
      ),
    );
  }

  // Back button meant for appbar - updated by FRONTEND
  static Widget backButton(caller, context, {double size = 50}){
    return Container(
      padding: EdgeInsets.only(left: (MediaQuery.sizeOf(caller.context).width < 600)?6:10),
      decoration: BoxDecoration(
        color: AppColors.forwardBlue,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.textMain.withAlpha(90),
            blurRadius: 3,
            offset: Offset(0, 3)
          )
        ]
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
            width: (MediaQuery.sizeOf(caller.context).width < 600)?size/1.5625:size,
            height: (MediaQuery.sizeOf(caller.context).width < 600)?size/1.5625:size,
            child: Icon(Icons.arrow_back_rounded,
            color: AppColors.forwardBlue,
            size: (MediaQuery.sizeOf(caller.context).width < 600)?size/1.5:size * 0.62),
          )
        )
      )
    );
  }

  static Widget quickAccessStudyButton(caller,{required Color accent, required IconData icon, required String tooltip, required VoidCallback onTap}) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: EdgeInsets.only(left: 7),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.textMain.withAlpha(90),
              blurRadius: 3,
              offset: Offset(0, 3),
            )
          ]
        ),
        child: Material(
          color: AppColors.tops,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: SizedBox(
              width: (MediaQuery.sizeOf(caller.context).width < 600)?50/1.3:50,
              height: (MediaQuery.sizeOf(caller.context).width < 600)?50/1.3:50,
              child: Icon(icon, color: accent, size: 25)
            )
          )
        )
      )
    );
  }

  // PFP button meant for appbar - updated by FRONTEND
  static Widget pfpButton(caller) {
    return PopupMenuButton(
      color: AppColors.tops,
      elevation: 2,
      tooltip: "Account",
      onSelected: (value) {
          Authentication auth = Authentication();
          print(value);
          caller.setState((){
            print("logging out");
            auth.signOut(); //logout();    
            print(caller.widget.userSettings);
            caller.widget.userSettings.clearUser();
          });
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry>[
          PopupMenuItem(
          onTap: () => confirmUser(context,false),
          child: Row(
            children: [
              Icon(Icons.mail_outline_rounded, color: AppColors.textMain, size: 20),
              SizedBox(width: 10),
              Text("Change Email", style: TextStyle(color: AppColors.textMain, fontSize: 15))
            ]
          )
        ),
        PopupMenuItem(
          onTap: () => confirmUser(context,true),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, color: AppColors.textMain, size: 20),
              SizedBox(width: 10),
              Text("Change Password", style: TextStyle(color: AppColors.textMain, fontSize: 15))
            ]
          )
          //ListTile(title: Text('Change Password')),
        ),
        PopupMenuItem(
          value: 1,
          onTap: () {
            Authentication auth = Authentication();
            caller.setState(() {
              print("logging out");
              Navigator.of(caller.context).popUntil((route) => route.isFirst); // FRONTEND: added as logging out in other areas other than dashboard puts an error
              print(caller.widget.userSettings);
              caller.widget.userSettings.clearUser();
              auth.signOut(); //logout();
            });
          },
          child: Row(
            children: [
              Icon(Icons.logout_rounded, color: AppColors.backwardRed, size: 20),
              SizedBox(width: 10),
              Text("Logout", style: TextStyle(color: AppColors.backwardRed, fontSize: 15, fontWeight: FontWeight.bold))
            ]
<<<<<<< HEAD
          )
=======
          ),
>>>>>>> b448a139dd6e90344135777abef95d0f918429b4
        ),
      ],
      child: Material(
        color: AppColors.tops,
        elevation: 2,
        shape: CircleBorder(),
        child: CircleAvatar(
          radius: (MediaQuery.sizeOf(caller.context).width < 600)?20:25, // ADJUST FOR FRONTEND
          backgroundImage: NetworkImage('https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=thumbnail_unscaled'), // PLACEHOLDER
          backgroundColor: AppColors.tops,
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
            return Dialog(
              backgroundColor: AppColors.tops,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)
              ),
              child: Container(
                width: 500,
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Confirm User Credentials",
                      style: TextStyle(color: AppColors.textMain, fontSize: (MediaQuery.sizeOf(context).width < 600)?20:25, fontWeight: FontWeight.w900)
                    ),
                    SizedBox(height: 20),
                    if((MediaQuery.sizeOf(context).width < 600))
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children:[ 
                                Text(
                                "Confirm Password:",
                                style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                              )
                            ]
                          ),
                          Container(
                            child: TextField(
                              obscureText: true,
                              controller: textVal,
                              style: TextStyle(color: AppColors.textMain, fontSize: 16),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.forwardBlue, width: 1.5)
                                ),
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.newFill,
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                              ),
                            )
                          )
                        ]
                      ),
                    if(!(MediaQuery.sizeOf(context).width < 600))
                      Row(
                        children: [
                          SizedBox(
                            width: 175,
                            child: Text(
                              "Confirm Password:",
                              style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                            )
                          ),
                          Expanded(
                            child: TextField(
                              obscureText: true,
                              controller: textVal,
                              style: TextStyle(color: AppColors.textMain, fontSize: 16),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.forwardBlue, width: 1.5)
                                ),
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.newFill,
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                              ),
                            )
                          )
                        ]
                      ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(width: 50, height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.addLightBlue,
                            foregroundColor: AppColors.borderSkyBlue,
                            elevation: 2,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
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
                              Navigator.pop(thisIsEditContext); //unsafe? FRONTEND (added to remove prev dialog)
                              changeAccount(context, changePassword);
                            }
                          },
                          child: Icon(Icons.check_rounded, size: 30)
                        )),
                        SizedBox(width: 10),
                        SizedBox(width: 50, height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.newFill,
                            foregroundColor: AppColors.borders,
                            elevation: 2,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => Navigator.pop(thisIsEditContext),
                          child: Icon(Icons.close_rounded, size: 30)
                        )),
                      ],
                    )
                  ],
                )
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
            return Dialog(
              backgroundColor: AppColors.tops,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)
              ),
              child: Container(
                width: 500,
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Change ${(changePassword)?"Password":"Email"}",
                      style: TextStyle(color: AppColors.textMain, fontSize: 25, fontWeight: FontWeight.w900)
                    ),
                    SizedBox(height: 20),
                    if((MediaQuery.sizeOf(context).width < 600))
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "New ${(changePassword)?"Password":"Email"}: ",
                                style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                              )
                            ]
                          ),
                          Container(
                            child: TextField(
                              obscureText: changePassword,
                              controller: textVal,
                              style: TextStyle(color: AppColors.textMain, fontSize: 16),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.forwardBlue, width: 1.5)
                                ),
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.newFill,
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                              ),
                            )
                          )
                        ]
                      ),
                    if(!(MediaQuery.sizeOf(context).width < 600))
                      Row(
                        children: [
                          SizedBox(
                            width: 150,
                            child: Text(
                              "New ${(changePassword)?"Password":"Email"}: ",
                              style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                            )
                          ),
                          Expanded(
                            child: TextField(
                              obscureText: changePassword,
                              controller: textVal,
                              style: TextStyle(color: AppColors.textMain, fontSize: 16),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.borders.withAlpha(90))
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(color: AppColors.forwardBlue, width: 1.5)
                                ),
                                isDense: true,
                                filled: true,
                                fillColor: AppColors.newFill,
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)
                              ),
                            )
                          )
                        ]
                      ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(width: 50, height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.addLightBlue,
                            foregroundColor: AppColors.borderSkyBlue,
                            elevation: 2,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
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
                            Navigator.popUntil(thisIsEditContext, (route) => route.isFirst);
                            await Future.delayed(Duration(seconds: 5));
                            ScaffoldMessenger.of(context).clearSnackBars();
                          },
                          child: Icon(Icons.check_rounded, size: 30)
                        )),
                        SizedBox(width: 10),
                        SizedBox(width: 50, height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.newFill,
                            foregroundColor: AppColors.borders,
                            elevation: 2,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: (){
                            Navigator.pop(thisIsEditContext);
                          },
                          child: Icon(Icons.close_rounded, size: 30)
                        )),
                      ],
                    )
                  ]
                )
              )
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

<<<<<<< HEAD
  static Widget searchBar(TextEditingController inSearch, void Function()? onSearch, void Function()? forSort, int sortIndex, {String hintText = ''}){
=======
  static Widget searchBar(
    TextEditingController inSearch,
    void Function()? onSearch,
    void Function()? forSort,
    int sortIndex,
    BuildContext context,
    {String hintText = ''}
  ) {
>>>>>>> b448a139dd6e90344135777abef95d0f918429b4
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: AppColors.tops,
          elevation: 2,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: (MediaQuery.sizeOf(context).width < 600)?40:50,
            width: (MediaQuery.sizeOf(context).width < 600)?120.0:300.0,
            padding: EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(
              color: AppColors.tops,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borders.withAlpha(90)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: inSearch,
                    onFieldSubmitted: (_)=> onSearch?.call(),
                    style: TextStyle(color: AppColors.textMain, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: TextStyle(color: AppColors.borders.withAlpha(90), fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero
                    ),
                  )
                ),
                Container(
                  width: 2,
                  height: (MediaQuery.sizeOf(context).width < 600)?24:35,
                  color: AppColors.borders.withAlpha(90)
                ),
                SizedBox(width: (MediaQuery.sizeOf(context).width < 600)?2:4),
                IconButton(
                  onPressed: onSearch,
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  constraints: BoxConstraints(),
                  style: ButtonStyle(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap, 
                  ),
                  icon: Icon(Icons.search_rounded, color: AppColors.textMain, size: (MediaQuery.sizeOf(context).width < 600)?16:24)
                ),
              ]
            )
          )
        ),
        if (forSort != null)...[
          SizedBox(width: (MediaQuery.sizeOf(context).width < 600)?4:10),
          Material(
            color: AppColors.tops,
            elevation: 2,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: forSort,
              child: Container(
                width: (MediaQuery.sizeOf(context).width < 600)?40:50,
                height: (MediaQuery.sizeOf(context).width < 600)?40:50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borders.withAlpha(90))
                ),
                child: Icon(Icons.sort_rounded, color: AppColors.forwardBlue, size: 30)
              )
            )
          )
        ]
      ],
    );
  }

  // Logic function. Ignore for frontend
  static Widget noteTitleBuilder(caller) {
    if (caller.widget.userSettings.user == null ||
        FirebaseAuth.instance.currentUser == null) {
      return noteTitleText('');
    } // FRONTEND: added to remove null type error on logging out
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
