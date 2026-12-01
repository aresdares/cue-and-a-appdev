import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';
import '../databases/database.dart';

import '../services/flashcards.dart';
import '../services/ui_builder.dart';

import '../themes/colors.dart';

import '../main.dart';
import 'dart:math';

class FlashcardPage extends StatefulWidget {
  new({super.key, required this.userSettings, required this.noteId, required this.flashcard});

  final random = Random();
  final String noteId;
  final bool flashcard;
  final UserSettings userSettings;

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage> {

  // CONFIG VARS
  User? user;
  String? noteId;
  bool? flashcard;

  // DATA VARS
  String noteTitle = "";
  List<ContentItem> noteContent = [];
  List<ContentItem> cardContent = [];
  List<ContentItem> previousCardContent = [];
  List<String> blankedInfo = [];

  // LOGIC VARS
  final TextEditingController blankController = TextEditingController();
  String cardText = "";
  bool showtopic = false;
  bool isLoading = true;
  String titleText = "Flashcards";
  String msg = "";

  // DEBUG VARS
  String cards = "";

  @override
  void initState() {
    print("init");
    super.initState();
    flashcard = widget.flashcard;
    Flashcard.getContents(this);
  }



  @override
  Widget build(BuildContext context) {
    // FRONTEND WHEN LOADING OR NOTE IS EMPTY
    if(isLoading || noteContent.isEmpty){
      if(cardContent.isEmpty){msg = "This note is empty.";}
      return Scaffold(
        appBar: UiBuilder.appBarBuilder(this,titleText,accessNote: true),
        drawer: UiBuilder.drawerBuilder(this),
        body: Center(child: message())
      );
    }

    print("build_end");
    // FRONTEND
    if(flashcard??widget.flashcard){
      titleText = "Flashcards";
      return flashCards();
    } else {
      titleText = "Fill in the Blanks";
      return blanksQuiz();
    }
  }





  // PAGE BODY WHEN LOADING OR DISPLAYING ERROR MESSAGE
  Widget message(){
    if (msg.isEmpty){
    print("message");
      return const CircularProgressIndicator();
    }else{
      return Text(msg);
    }
  }







  // ========== MODES ===========

  // FLASHCARD FRONTEND - updated by FRONTEND
  Widget flashCards(){
    return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: UiBuilder.appBarBuilder(this,titleText,accessNote: true),
        drawer: UiBuilder.drawerBuilder(this),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  quizTypeToggleButton(),
                  SizedBox(width: 15),
                  settingsButton(),
                ],
              ),
              Spacer(),
              flashCardWidget(),
              Spacer(),
              Divider(color: AppColors.borders),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  wrongFlashCardButton(),
                  SizedBox(width: 50),
                  correctFlashCardButton(),
                ],
              ),
            ]
          ),
        ),
      );
  }


  // QUIZ FRONTEND
  Widget blanksQuiz(){
    return Scaffold(
        appBar: UiBuilder.appBarBuilder(this,titleText),
        drawer: UiBuilder.drawerBuilder(this),
        body: Center(
        child:Column(
              spacing: 10,
            children: [
              quizTypeToggleButton(),
              settingsButton(),
              // Text("\n$cards"), // DEBUG
              Flashcard.blankInfo(this,cardContent[0].topic,cardContent[0].information),
              // Text("\n[DEBUG] answer: ${blankedInfo[1]}, shuffle: ${widget.usersettings.shuffle}, filter: ${widget.usersettings.filterWords}, scoring: ${widget.usersettings.flashScoring}\n"), // DEBUG
              checkAnswerButton(),
            ],
          
        )
      )
    );
  }











  // ========== WIDGETS ==========

  // TOGGLE BUTTON - updated by FRONTEND
  Widget quizTypeToggleButton(){
    bool isFC = flashcard ?? widget.flashcard;
    return ToggleButtons(
      isSelected: [isFC, !isFC],
      onPressed: (int index) {
        setState(() {
          if(index == 0) {flashcard = true;}
          else {flashcard = false;}
        });
      },
      borderRadius: BorderRadius.circular(25),
      color: isFC ? AppColors.flashcards : AppColors.fibs,
      fillColor: isFC ? AppColors.flashcards : AppColors.fibs,
      selectedColor: AppColors.tops,
      constraints: BoxConstraints(minHeight: 40, minWidth: 75),
      children: [
        Icon(Icons.style_outlined, size: 25),
        Icon(Icons.edit_note_rounded, size: 25),
      ]
    );
  }

  // NOTE SETTINGS
  Widget settingsButton(){
    return PopupMenuButton(
      onSelected: (value) {
          Flashcard.resetScores(this);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry>[
        const PopupMenuItem(
          value: 0,
          child: ListTile(
            title: Text('Reset Progress Tracking'),
          ),
        ),
      ],
    );
  }


  // The Flashcard itself - updated by FRONTEND
  Widget flashCardWidget(){
    return Card(
      color: AppColors.tops,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() {
          if(!showtopic){
            cardText = cardContent[0].topic;
            showtopic = true;
          } else {
            cardText = cardContent[0].information;
            showtopic = false;
          }
        }),
        child: Container(
          width: 720,
          height: 390,
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              Spacer(),
              Text(
                cardText,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: AppColors.textMain),
              ),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Click to ", style: TextStyle(fontSize: 15, color: AppColors.textMain)),
                  Text("flip", style: TextStyle(fontSize: 15,fontWeight: FontWeight.bold, color: AppColors.forwardBlue)),
                  Text(" the card", style: TextStyle(fontSize: 15, color: AppColors.textMain))
                ]
              ),
            ],
          ),
        ),
      ),
    );
    /* return ElevatedButton(
      onPressed: () => setState(() {
        if(!showtopic){
          cardText = cardContent[0].topic;
          showtopic = true;
        } else {
          cardText = cardContent[0].information;
          showtopic = false;
        }
      }), 
      child: Text(cardText)
    ); */
  }


  // Button for getting a flashcard wrong
  Widget wrongFlashCardButton(){
    if(widget.userSettings.flashScoring){
      return duoToneButton(
        text: "Incorrect",
        icon: Icons.close_rounded,
        bg: AppColors.wrongRed,
        accents: AppColors.wrongRedAccent,
        fg: AppColors.tops,
        onPressed: () => Flashcard.nextContent(this,-1));
    }else{
      return duoToneButton(
        text: "Previous",
        icon: Icons.arrow_back_rounded,
        bg: AppColors.tops,
        accents: AppColors.backwardGrange,
        fg: AppColors.backwardGrange,
        onPressed: () => Flashcard.nextContent(this,0));
    }
  }

  // Button for getting a flashcard correct - updated by FRONTEND
  Widget correctFlashCardButton(){
    if(widget.userSettings.flashScoring){
      return duoToneButton(
        text: "Correct",
        icon: Icons.check_rounded,
        bg: AppColors.flashcards,
        accents: AppColors.correctGreenAccent,
        fg: AppColors.tops,
        onPressed: () => Flashcard.nextContent(this,1));
    }else{
      return duoToneButton(
        text: "Next",
        icon: Icons.arrow_forward_rounded,
        bg: AppColors.tops,
        accents: AppColors.forwardBlue,
        fg: AppColors.forwardBlue,
        onPressed: () => Flashcard.nextContent(this,0));
    }
  }

  // Button to check answer in blank
  Widget checkAnswerButton(){
    return ElevatedButton(
      onPressed: () => Flashcard.checkBlank(this), 
      child: Text("Check Answer")
    );
  }

  // FRONTEND: Button-style
  Widget duoToneButton({
    required String text,
    required IconData icon,
    required Color bg,
    required Color fg,
    required Color accents,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: accents
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 2,
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 30),
            SizedBox(width: 5),
            Text(text,style: TextStyle(fontSize: 20,fontWeight: FontWeight.w900)),
          ],
        ),
      )
    );
  }

  @override
  void dispose() {
    blankController.dispose();
    super.dispose();
  }
}