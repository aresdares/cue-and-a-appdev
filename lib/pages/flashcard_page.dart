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
  new({
    super.key,
    required this.userSettings,
    required this.noteId,
    required this.flashcard,
  });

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
  final FocusNode blankFocus = FocusNode();
  String cardText = "";
  bool showtopic = false;
  bool isLoading = true;
  String titleText = "Flashcards";
  String msg = "";
  Color flash = Colors.transparent;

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
    if (isLoading || noteContent.isEmpty) {
      print("Error");
      if (cardContent.isEmpty) {
        msg = "This note is empty.";
      }
      return Scaffold(
        appBar: UiBuilder.appBarBuilder(this, titleText, accessNote: true),
        drawer: UiBuilder.drawerBuilder(this),
        body: Center(child: message()),
      );
    }

    print("build_end");
    // FRONTEND
    if (flashcard ?? widget.flashcard) {
      titleText = "Flashcards";
      return flashCards();
    } else {
      titleText = "Fill in the Blanks";
      return blanksQuiz();
    }
  }

  // PAGE BODY WHEN LOADING OR DISPLAYING ERROR MESSAGE
  Widget message() {
    if (msg.isEmpty) {
      print("message");
      return const CircularProgressIndicator();
    } else {
      return Container(
        width: 300,
        height: 200,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.forwardBlue.withAlpha(75),
            width: 3,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_off_outlined,
              color: AppColors.forwardBlue,
              size: 80,
            ),
            Text(
              msg,
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
  }

  // ========== MODES ===========

  // FLASHCARD FRONTEND - updated by FRONTEND
  Widget flashCards() {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: UiBuilder.appBarBuilder(
        this,
        titleText,
        accessNote: true,
        hideStudyAccess: true,
      ),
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
            flipperWidget(),
            Spacer(),
            Divider(color: AppColors.borders),
            SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: (MediaQuery.sizeOf(context).width < 600) ? 20 : 50,
              children: [wrongFlashCardButton(), correctFlashCardButton()],
            ),
          ],
        ),
      ),
    );
  }

  // QUIZ FRONTEND - updated by FRONTEND
  Widget blanksQuiz() {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: UiBuilder.appBarBuilder(
        this,
        titleText,
        accessNote: true,
        hideStudyAccess: true,
      ),
      drawer: UiBuilder.drawerBuilder(this),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 15,
              children: [quizTypeToggleButton(), settingsButton()],
            ),
            Spacer(),
            fibsWidget(),
            Spacer(),
            Divider(color: AppColors.borders),
            SizedBox(height: (MediaQuery.sizeOf(context).width < 600) ? 5 : 15),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [fibsInput(), SizedBox(width: 12), checkAnswerButton()],
            ),
            // Text("\n$cards"), // DEBUG
            // Text("\n[DEBUG] answer: ${blankedInfo[1]}, shuffle: ${widget.usersettings.shuffle}, filter: ${widget.usersettings.filterWords}, scoring: ${widget.usersettings.flashScoring}\n"), // DEBUG
          ],
        ),
      ),
    );
  }

  // ========== WIDGETS ==========

  // TOGGLE BUTTON - updated by FRONTEND
  Widget quizTypeToggleButton() {
    bool isFC = flashcard ?? widget.flashcard;
    return ToggleButtons(
      isSelected: [isFC, !isFC],
      onPressed: (int index) {
        setState(() {
          if (index == 0) {
            flashcard = true;
          } else {
            flashcard = false;
          }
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
      ],
    );
  }

  // NOTE SETTINGS
  Widget settingsButton() {
    return PopupMenuButton(
      onSelected: (value) {
        Flashcard.resetScores(this);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry>[
        const PopupMenuItem(
          value: 0,
          child: ListTile(title: Text('Reset Progress Tracking')),
        ),
      ],
    );
  }

  // The Flashcard itself - updated by FRONTEND
  Widget flashCardWidget(key, str) {
    return Container(
      key: key,
      child: Card(
        color: AppColors.tops,
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width:  (MediaQuery.sizeOf(context).width < 600)?600:720,
          height: (MediaQuery.sizeOf(context).width < 600)?300:390,
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                showtopic ? "TOPIC" : "CONTENT",
                style: TextStyle(
                  color: showtopic ? AppColors.flashcards : AppColors.borders,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Expanded(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            str,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textMain,
                              fontSize: 35,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Click to ",
                    style: TextStyle(fontSize: 15, color: AppColors.textMain),
                  ),
                  Text(
                    "flip",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.forwardBlue,
                    ),
                  ),
                  Text(
                    " the card",
                    style: TextStyle(fontSize: 15, color: AppColors.textMain),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget front() {
    return flashCardWidget(ValueKey(false), cardContent[0].information);
  }

  Widget back() {
    return flashCardWidget(ValueKey(true), cardContent[0].topic);
  }

  //The flip animation for flashcard widget
  Widget flipperWidget() {
    return GestureDetector(
      onTap: switcht,
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: 250),
        transitionBuilder: flipTransition,
        layoutBuilder: (widget, list) => Stack(children: [widget!, ...list]),
        switchInCurve: Curves.easeInOutCirc,
        switchOutCurve: Curves.easeInOutCirc.flipped,
        child: showtopic ? back() : front(),
      ),
    );
  }

  void switcht() {
    setState(() {
      showtopic = !showtopic;
    });
  }

  Widget flipTransition(Widget widget, Animation<double> animation) {
    final rotateAnim = Tween(begin: pi, end: 0.0).animate(animation);
    return AnimatedBuilder(
      animation: rotateAnim,
      child: widget,
      builder: (context, widget) {
        final isUnder = (ValueKey(showtopic) != widget!.key);
        var tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
        tilt *= isUnder ? -1.0 : 1.0;
        final value = isUnder
            ? min(rotateAnim.value, pi / 2)
            : rotateAnim.value;
        return Transform(
          transform: Matrix4.rotationY(value)..setEntry(3, 0, tilt),
          alignment: Alignment.center,
          child: widget,
        );
      },
    );
  }

  double answerMeasure(String text, TextStyle style) {
    final tPaint = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    return tPaint.width;
  }

  //FRONTEND: The "Card" of FIBS (experimental)
  Widget fibsWidget() {
    String topic = cardContent[0].topic;
    String textBefore = blankedInfo[0].replaceFirst("$topic\n", "");
    String properAnswer = blankedInfo[1];
    String textAfter = blankedInfo[2];

    TextStyle bodyStyle = TextStyle(
      color: AppColors.textMain,
      fontSize: 28,
      fontWeight: FontWeight.bold,
      height: 1.4,
    );
    TextStyle blankStyle = TextStyle(color: AppColors.fibs, fontSize: 28);

    final double answerWidth = (answerMeasure(properAnswer, blankStyle) + 50)
        .clamp(60, 560);

    return Container(
      padding: EdgeInsets.only(left: 30),
      decoration: BoxDecoration(
        color: AppColors.fibs,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.tops,
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: AnimatedContainer(
          decoration: BoxDecoration(
            color:flash,
            borderRadius: BorderRadius.circular(20),
          ),
          curve: Curves.easeInOut,
          duration: const Duration(milliseconds: 400),
          width: (MediaQuery.sizeOf(context).width < 600)?600:720,
          height: (MediaQuery.sizeOf(context).height-MediaQuery.viewInsetsOf(context).bottom < 600)?200:((MediaQuery.sizeOf(context).width < 600)?300:390),
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //NOTE: THIS PART IS EXPERIMENTAL! In case it breaks: Flashcard.blankInfo(this,cardContent[0].topic,cardContent[0].information),
              Text(
                topic,
                style: TextStyle(
                  color: AppColors.fibs,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 15),
              Expanded(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text.rich(
                            TextSpan(
                              style: bodyStyle,
                              children: [
                                if (textBefore.isNotEmpty)
                                  TextSpan(text: textBefore),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Container(
                                    width: answerWidth,
                                    height: 45,
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 3,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.tops,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.fibs,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        blankController.text,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.fibs,
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (textAfter.isNotEmpty)
                                  TextSpan(text: textAfter),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //FRONTEND: FIB's answer bar
  Widget fibsInput() {
    return Container(
      width: (MediaQuery.sizeOf(context).width < 600) ? 240 : 280,
      padding: EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: AppColors.fibs,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(right: 10),
            child: Text(
              "A",
              style: TextStyle(
                color: AppColors.tops,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.tops,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.fibs, width: 3),
              ),
              child: TextField(
                controller: blankController,
                focusNode: blankFocus,
                autofocus: true,
                onChanged: (value) {
                  setState(() {});
                },
                onSubmitted: (value) => Flashcard.checkBlank(this),
                decoration: InputDecoration(
                  hintText: "Answer",
                  hintStyle: TextStyle(
                    color: AppColors.textMain.withAlpha(85),
                    fontWeight: FontWeight.bold,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Button for getting a flashcard wrong - updated by FRONTEND
  Widget wrongFlashCardButton() {
    if (widget.userSettings.flashScoring) {
      return duoToneButton(
        text: "Incorrect",
        icon: Icons.close_rounded,
        bg: AppColors.wrongRed,
        accents: AppColors.wrongRedAccent,
        fg: AppColors.tops,
        onPressed: () => Flashcard.nextContent(this, -1),
      );
    } else {
      return duoToneButton(
        text: "Previous",
        icon: Icons.arrow_back_rounded,
        bg: AppColors.tops,
        accents: AppColors.backwardGrange,
        fg: AppColors.backwardGrange,
        onPressed: () => Flashcard.prevContent(this),
      );
    }
  }

  // Button for getting a flashcard correct - updated by FRONTEND
  Widget correctFlashCardButton() {
    if (widget.userSettings.flashScoring) {
      return duoToneButton(
        text: "Correct",
        icon: Icons.check_rounded,
        bg: AppColors.flashcards,
        accents: AppColors.correctGreenAccent,
        fg: AppColors.tops,
        onPressed: () => Flashcard.nextContent(this, 1),
      );
    } else {
      return duoToneButton(
        text: "Next",
        icon: Icons.arrow_forward_rounded,
        bg: AppColors.tops,
        accents: AppColors.forwardBlue,
        fg: AppColors.forwardBlue,
        onPressed: () => Flashcard.nextContent(this, 0),
      );
    }
  }

  // Button to check answer in blank - updated by FRONTEND
  Widget checkAnswerButton() {
    return Container(
      padding: EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: AppColors.fibs,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.bg,
          foregroundColor: AppColors.fibs,
          elevation: 2,
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: () => Flashcard.checkBlank(this),
        child: Icon(Icons.keyboard_return_rounded, size: 30),
      ),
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
        color: accents,
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 2,
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 30),
            SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    blankController.dispose();
    super.dispose();
  }

  void setTitle(str) {
    setState(() {
      noteTitle = str;
    });
  }
}
