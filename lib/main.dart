import 'package:appdev_project/pages/dashboard_page.dart';
import 'package:appdev_project/pages/note_editor_page.dart';
import 'package:appdev_project/pages/test_home_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
 
import './pages/login_page.dart';
import './pages/flashcard_page.dart'; 

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  User? user = FirebaseAuth.instance.currentUser;

  // if (user == null) {
  //   try {
  //     UserCredential cred =
  //         await FirebaseAuth.instance.signInWithEmailAndPassword(
  //       email: 'kmltestcreation1@gmail.com', // my credentials - KM
  //       password: '123456',
  //     );
  //     user = cred.user;
  //   } catch (_) {
  //     UserCredential cred =
  //         await FirebaseAuth.instance.createUserWithEmailAndPassword(
  //       email: 'stephen_test@group4.com',
  //       password: 'password123',
  //     );
  //     user = cred.user;
  //   }
  // }
  
    print(user != null ? user.uid : "no user"); // DEBUG

  final UserSettings userSettings = UserSettings(user: user);
  runApp(CueAndA(userSettings: userSettings));
}




class CueAndA extends StatelessWidget {
  const CueAndA({super.key, required this.userSettings});

  final UserSettings userSettings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Cue and A",
      initialRoute: "/",
      routes: {
        "/": (context) => TestHomepage(userSettings: userSettings,),//Remove and reroute login before submission
        "/login": (context) => LogApp(userSettings: userSettings),
        "/dashboard": (context) => Dashboard(userSettings: userSettings,), // DASHBOARD
        "/editor": (context) => NoteEditorPage(userSettings: userSettings, noteId: "pVAR4EdsMejEHzWoqihN"), // NOTE EDITOR
        "/flashcards": (context) => FlashcardPage(userSettings: userSettings, noteId: "pVAR4EdsMejEHzWoqihN", flashcard: true), // FLASHCARDS
      }
    );
  }
}

class UserSettings{
  User? user;
  String? uid;
  bool shuffle = true;
  bool filterWords = true;
  bool flashScoring = true;

  UserSettings({this.user}){
    if(user != null){
      this.uid = user!.uid;
    }
  }

  void setUser(User user){
    print("setting user");
    this.user = user;
    this.uid = user.uid;
  }
  
  void clearUser(){
    print("clearing user");
    this.user = null;
    this.uid = null;
  }
}