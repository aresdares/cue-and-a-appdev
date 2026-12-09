import 'dart:ui';

import "package:appdev_project/pages/note_editor_page.dart";
import "package:appdev_project/pages/notebook_page.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import '../main.dart';
import "../databases/database.dart";
import '../services/ui_builder.dart';
import '../services/dashboard.dart';
import '../themes/colors.dart';

import 'note_editor_page.dart';
import 'flashcard_page.dart';

class Dashboard extends StatefulWidget {
  const new({super.key,required this.userSettings});
  final UserSettings userSettings;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String? get userID => FirebaseAuth.instance.currentUser?.uid;
  TextEditingController search=TextEditingController();
  bool keepSearched = false;
  final List<String> sortingBy =['A-Z', 'Z-A', 'Date Created','Date Modified'];
  int sortingByIndex=0;
  List<Note> noteList=[];
  List<Notebook> notebookList=[];
  DashboardUtil dashboardUtil=DashboardUtil();

  void searchFor() async{
    String toBeSearched=search.text.trim().toLowerCase();//Stores lowercase version of whatever was searched for case insensitivity
    noteList.clear();
    notebookList.clear();
    List<Note> loadedNotes = [];
    QuerySnapshot<Map<String, dynamic>> noteSnapshot= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').get();
    for (var doc in noteSnapshot.docs){
      final data=doc.data();
      final nameForCompare = (data['title'] ?? '').toString().toLowerCase();
      if(toBeSearched.isEmpty||nameForCompare.contains(toBeSearched)){
        loadedNotes.add(
          Note(id: doc.id,notebookId: data['notebookId'], title: data['title'], dateCreated: (data['dateCreated']as Timestamp).toDate(), dateModified: (data['dateModified']as Timestamp).toDate())
        );
      }
    }
    QuerySnapshot<Map<String, dynamic>> querySnapshot= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notebooks').get();
    List<Notebook> loadedNotebooks=[];
    for (var doc in querySnapshot.docs){
      final data=doc.data();
      final nameForCompare = (data['name'] ?? '').toString().toLowerCase();
      if(toBeSearched.isEmpty||nameForCompare.contains(toBeSearched)){
        loadedNotebooks.add(
        Notebook(id: doc.id, name: data['name'], color: data['color'], dateCreated: (data['dateCreated']as Timestamp).toDate(), dateModified: (data['dateModified']as Timestamp).toDate())
        );
      }
    }
    setState(() {
      noteList=loadedNotes;
      notebookList=loadedNotebooks;
      keepSearched=true;
    });
    sortBy();
  }

  void incrementSort() {//Increment index then sort
    setState(() {
      sortingByIndex = (sortingByIndex + 1) % sortingBy.length;
    });
    sortBy();
  }

  void sortBy() {
    setState(() {
      sortingByIndex;
      switch (sortingByIndex) {
        case 0: // A-Z
          noteList.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
          notebookList.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
          break;
        case 1: // Z-A
          noteList.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
          notebookList.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
          break;
        case 2: // Newest (most recently created first)
          noteList.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
          notebookList.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
          break;
        case 3: // Newest (most recently modified first)
          noteList.sort((a, b) => b.dateModified.compareTo(a.dateModified));
          notebookList.sort((a, b) => b.dateModified.compareTo(a.dateModified));
          break;  
      }
    });
  }

  @override
  void initState() {
    super.initState();
    refreshDashboard();
  }

  void refreshDashboard() async{
    if (!mounted) return;
    await Future.wait([
      generateNotebookList(),
      generateNoteList()]);
    sortBy();
  }

//For generating the notes you see on dashboard
  Future<void> generateNoteList() async{
    noteList.clear();
    List<Note> loadedNotes = [];
    QuerySnapshot<Map<String, dynamic>> querySnapshot= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').where('notebookId', isNull: true).get();
    for (var doc in querySnapshot.docs){
      final data=doc.data();
      loadedNotes.add(
        Note(id: doc.id,notebookId: data['notebookId'], title: data['title'], dateCreated: (data['dateCreated']as Timestamp).toDate(), dateModified: (data['dateModified']as Timestamp).toDate())
      );
    }
    setState(() {
      noteList=loadedNotes;
    });
  }

  //For generating the notebooks you see on dashboard
  Future<void> generateNotebookList() async{
    notebookList.clear();
    QuerySnapshot<Map<String, dynamic>> querySnapshot= await FirebaseFirestore.instance.collection('users').doc(widget.userSettings.uid).collection('notebooks').get();
    List<Notebook> loadedNotebooks=[];
    for (var doc in querySnapshot.docs){
      final data=doc.data();
      loadedNotebooks.add(
       Notebook(id: doc.id, name: data['name'], color: data['color'], dateCreated: (data['dateCreated']as Timestamp).toDate(), dateModified: (data['dateModified']as Timestamp).toDate())
      );
    }
    setState(() {
      notebookList=loadedNotebooks;
    });
  }
  
  //updated by FRONTEND
  Widget noteWidget(Note note, BuildContext context, UserSettings userSettings){
    final matchedNotebook = note.notebookId != null ? notebookList.where((nb) => nb.id == note.notebookId).firstOrNull : null;
    final Color? nbColor = matchedNotebook != null ? AppColors.getPalette(matchedNotebook.color).main : null;
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        //spacing: 5,
        children: [
          if(matchedNotebook!=null)
          Padding(
            padding: EdgeInsets.only(bottom: 5),
            child: Text(
              "From ${matchedNotebook.name}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: nbColor,
                fontSize: 15,
                fontWeight: FontWeight.bold
              )
            )
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            //spacing: 2,
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () async {
                    await Navigator.push(
                      context, 
                      MaterialPageRoute(
                        builder: (context) => NoteEditorPage(noteId: note.id, userSettings: userSettings)
                      )
                    );
                    if (keepSearched)
                      searchFor();
                    else
                      refreshDashboard();
                  },
                  child: Container(
                    height: 170,
                    decoration: BoxDecoration(
                      color: AppColors.tops,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textMain.withAlpha(50), //FRONTEND: try with no alpha
                          blurRadius: 8,
                          offset: Offset(0, 4)
                        )
                      ]
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 24,
                child: noteOptionsMenu(note)
              ),
            ],
          ),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.only(right: 25),
            child: Column(
              children: [
                /*Text("From ${
                    notebookList.firstWhere(
                      (notebook) => notebook.id == note.notebookId,).name}",
                  style: TextStyle(
                    color: switch (notebookList.firstWhere((notebook) => notebook.id == note.notebookId,).color) { //Adjustable for Frontend
                      "red" => Colors.red,
                      "blue" => Colors.blue,
                      "green" => Colors.green,
                      "yellow" => Colors.yellow,
                      _ => Colors.black,
                    }
                  ),
                ),*/
                Text(
                  note.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMain,
                    fontSize: 15,
                    fontWeight: FontWeight.w900
                  )
                ),
                SizedBox(height: 5),
                //FRONTEND: FC and FIB
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        color: AppColors.flashcards,
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textMain.withAlpha(50),
                            blurRadius: 3,
                            offset: Offset(0, 4)
                          )
                        ]
                      ),
                      child: InkWell(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (context) => FlashcardPage(userSettings: widget.userSettings, noteId: note.id, flashcard: true),
                            ),
                          );
                        }, //empty for now
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.tops, //no alpha
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: AppColors.flashcards, width: 2)
                          ),
                          child: Icon(Icons.style_outlined, size: 23, color: AppColors.flashcards)
                        ),
                      ),
                    ),
                    
                    SizedBox(width: 5),
                    Container(
                      padding: EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        color: AppColors.fibs,
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textMain.withAlpha(50),
                            blurRadius: 3,
                            offset: Offset(0, 4)
                          )
                        ]
                      ),
                      child: InkWell(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (context) => FlashcardPage(userSettings: widget.userSettings, noteId: note.id, flashcard: false),
                            ),
                          );
                        }, //empty for now
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.tops, //no alpha
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: AppColors.fibs, width: 2)
                          ),
                          child: Icon(Icons.edit_note_rounded, size: 23, color: AppColors.fibs)
                        ),
                      ),
                    ),
                  ]
                ),
              ]
            )
          ),
        ],
      ),
    );
  }

  //updated by FRONTEND
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: UiBuilder.appBarBuilder(
        this,
        "Dashboard",
        disableMenu: true,
        disableBack: true, 
        enableSearch: true, inSearch: search,
        onSearch: searchFor,
        forSort: incrementSort,sortBy: sortingBy.elementAt(sortingByIndex%sortingBy.length),sortIndex: sortingByIndex
      ),
      drawer: UiBuilder.drawerBuilder(this),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: (MediaQuery.sizeOf(context).width < 600)?30:40, vertical: (MediaQuery.sizeOf(context).width < 600)?15:30),//Expirement with padding to make them fit
          child:Column(
            spacing: (MediaQuery.sizeOf(context).width < 600)?5:10,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if(keepSearched)
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text("From Search Results:",
                    style: TextStyle(color: AppColors.textMain, fontSize: 15, fontWeight: FontWeight.bold)),
                    SizedBox(width: 200,
                      child: ElevatedButton(
                        onPressed: (){
                          setState(() {
                            keepSearched=false;
                            refreshDashboard();
                          });
                        }, 
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.textMain,
                          foregroundColor: AppColors.tops,
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh_rounded, size: 20),
                            SizedBox(width: 10),
                            Text("Reset Search",
                            style: TextStyle(fontSize: 15))
                          ],
                        )
                      )
                    )
                  ],
                ),
              Wrap(
                direction: Axis.horizontal,
                spacing: (MediaQuery.sizeOf(context).width < 600)?32:22,//Experiment with to fit
                runSpacing: (MediaQuery.sizeOf(context).width < 600)?10:30,//Experiment with to fit
                alignment: WrapAlignment.start,
                children: [
                  makerWidget(widget.userSettings),
                  for (Notebook item in notebookList)
                  IntrinsicWidth(
                    child: NotebookWidget(notebook: item,userSettings: widget.userSettings,)
                  ),
                  for (Note item in noteList) 
                  IntrinsicWidth(
                    child: noteWidget(item,context,widget.userSettings)
                  )
                ],
              )
            ],
          )
        ),
      )
    );
  }
}

//This is the New button with the add icon - updated by FRONTEND
Widget makerWidget(UserSettings userSettings){
  return SizedBox(
    width: 150,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(right: 24),
          child: PopupMenuButton(
            tooltip: '',
            color: AppColors.tops,
            elevation: 3,
            offset: Offset(50, 100),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(color: AppColors.borders.withAlpha(90))
            ),
            itemBuilder: (BuildContext context)=><PopupMenuEntry>[
              PopupMenuItem(
                onTap: () {
                  makeANotebook(context, userSettings);
                },
                child: Row(
                  children: [
                    Icon(Icons.my_library_books_rounded, color: AppColors.textMain, size: 20),
                    SizedBox(width: 10),
                    Text(
                      "New Notebook",
                      style: TextStyle(
                        color: AppColors.textMain,
                        fontSize: 15,
                      )
                    )
                  ]
                )
              ),
              PopupMenuItem(
                onTap: (){
                  makeANote(context);
                },
                child: Row(
                  children: [
                    Icon(Icons.description_rounded, color: AppColors.textMain, size: 20),
                    SizedBox(width: 10),
                    Text(
                      "New Note",
                      style: TextStyle(
                        color: AppColors.textMain,
                        fontSize: 15,
                      )
                    )
                  ]
                )
              ),
            ],
            child: CustomPaint(
              painter: NewPainter(main: AppColors.borders),
              child: Container(
                height: 170,
                width: 150,
                decoration: BoxDecoration(
                  color: AppColors.newFill,
                  borderRadius: BorderRadius.circular(15)
                ),
                child: Icon(Icons.add_rounded, color: AppColors.borders, size: 50)
              )
            )
          ),
        ),
        SizedBox(height: 10),
        Text(
          "New...",
          style: TextStyle(
            color: AppColors.borders,
            fontSize: 15,
            fontWeight: FontWeight.w900
          )
        )
      ]
    )
  );
} 

//template for color picking (FRONTEND)
Widget popUpNotebook(BuildContext context,{required ColorNotebook chosenColor, required ValueChanged<ColorNotebook> select}) {
  return Row(
    children: ColorNotebook.values.map((c) {
      final Color colorPalette = AppColors.getPalette(c.name).main;
      final bool isSelected = chosenColor == c;

      return Padding(
        padding: EdgeInsets.only(right: (MediaQuery.sizeOf(context).width < 600)?0:10),
        child: GestureDetector(
          onTap: () => select(c),
          child: Container(
            width: (MediaQuery.sizeOf(context).width < 600)?35:40,
            height: (MediaQuery.sizeOf(context).width < 600)?35:40,
            padding: EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.forwardBlue : Colors.transparent,
                width: 3
              )
            ),
            child: Container(
              decoration: BoxDecoration(
                color: colorPalette,
                shape: BoxShape.circle,
              )
            )
          )
        )
      );
    }).toList(),
  );
}

//used popupEditNotebook as a template - updated by FRONTEND
void makeANotebook(BuildContext context, UserSettings userSettings){
  //For name changing
  final nameVal = TextEditingController();
  //For DB access
  DashboardUtil forDbUtil=DashboardUtil();
  ColorNotebook color=ColorNotebook.black;

  showDialog(
    //Differentiated context and thisIsEditContext cuz a lot of things didnt work when I didnt differentiate them
    context: context, 
    builder: (BuildContext thisIsEditContext){
      return StatefulBuilder(
        builder: (thisIsEditContext, setState){
          return Dialog(
            backgroundColor: AppColors.tops,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15)
            ),
            child: Container(
              width: 400,
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.only(left: 7),
                        decoration: BoxDecoration(
                          color: AppColors.backwardGrange,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textMain.withAlpha(50),
                              blurRadius: 3,
                              offset: Offset(0, 4)
                            )
                          ]
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap:()=>Navigator.pop(thisIsEditContext),
                          child: Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              color: AppColors.tops,
                              borderRadius: BorderRadius.circular(10)
                            ),
                            child: Icon(Icons.arrow_back_rounded,
                            color: AppColors.backwardGrange,
                            size: 25)
                          )
                        ),
                      ),
                      SizedBox(width: 15),
                      Text(
                        "New Notebook",
                        style: TextStyle(color: AppColors.textMain, fontSize: 25, fontWeight: FontWeight.w900)
                      )
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          "Name:",
                          style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                        )
                      ),
                      Expanded(
                        child: TextField(
                          controller: nameVal,
                          style: TextStyle(color: AppColors.textMain, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: "Untitled Notebook",
                            hintStyle: TextStyle(color: AppColors.backwardGrange.withAlpha(90)),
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
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          "Color:",
                          style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                        )
                      ),
                      Expanded(
                        child: popUpNotebook(context,chosenColor: color, select: (val) => setState(() => color = val))
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          String newNBRef=await forDbUtil.createNotebook(nameVal.text.trim().isEmpty ? "Untitled" : nameVal.text.trim(), color.name);
                          Notebook newNB=await forDbUtil.getNotebook(newNBRef);
                          if (!thisIsEditContext.mounted) return;
                          final parentState = context.findAncestorStateOfType<_DashboardState>();
                          parentState?.generateNotebookList();
                          Navigator.pop(thisIsEditContext);
                          await Navigator.push (
                            context,
                            MaterialPageRoute(
                              builder: (context) => NotebookPage(userSettings: userSettings,notebook: newNB),
                            ),
                          );
                          parentState?.refreshDashboard();
                        },
                        child: CustomPaint(
                          foregroundPainter: NewPainter(
                            main: AppColors.borderSkyBlue,
                            strokeWidth: 2,
                            dashWidth: 5,
                            gap: 5,
                            radius: 10,
                          ),
                          child: Container(
                            width: (MediaQuery.sizeOf(context).width < 600)?40:50,
                            height: (MediaQuery.sizeOf(context).width < 600)?40:50,
                            decoration: BoxDecoration(
                              color: AppColors.addLightBlue,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textMain.withAlpha(50),
                                  blurRadius: 3,
                                  offset: Offset(0, 4)
                                )
                              ]
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: AppColors.borderSkyBlue,
                              size: (MediaQuery.sizeOf(context).width < 600)?25:30,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                ]
              ),
            )
          );
        }
      );
    }
  ); 
}

//updated by FRONTEND
void makeANote(BuildContext context){
  //For name changing
  final nameVal = TextEditingController();
  //For Selecting Notebook
  String? selectedNotebook = "Untagged";
  //For DB access
  DashboardUtil forDbUtil=DashboardUtil();
  //Reduces Flickers
  Stream<QuerySnapshot<Map<String,dynamic>>> NBsnaps=FirebaseFirestore.instance.collection('users').doc(forDbUtil.userID).collection('notebooks').snapshots();

  showDialog(
    //Differentiated context and thisIsEditContext cuz a lot of things didnt work when I didnt differentiate them
    context: context, 
    builder: (BuildContext thisIsEditContext){
      return StatefulBuilder(
        builder: (thisIsEditContext, setState){
          return Dialog(
            backgroundColor: AppColors.tops,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Container(
              width: 500,
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.only(left: 7),
                        decoration: BoxDecoration(
                          color: AppColors.backwardGrange,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textMain.withAlpha(50),
                              blurRadius: 3,
                              offset: Offset(0, 4)
                            )
                          ]
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap:()=>Navigator.pop(thisIsEditContext),
                          child: Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              color: AppColors.tops,
                              borderRadius: BorderRadius.circular(10)
                            ),
                            child: Icon(Icons.arrow_back_rounded,
                            color: AppColors.backwardGrange,
                            size: 25)
                          )
                        )
                      ),
                      SizedBox(width: 15),
                      Text(
                        "New Note",
                        style: TextStyle(color: AppColors.textMain, fontSize: 25, fontWeight: FontWeight.w900)
                      )
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          "Name:",
                          style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                        )
                      ),
                      Expanded(
                        child: TextField(
                          controller: nameVal,
                          style: TextStyle(color: AppColors.textMain, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: "Untitled Notebook",
                            hintStyle: TextStyle(color: AppColors.backwardGrange.withAlpha(90)),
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
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 92,
                        child: Text(
                          "Notebook:",
                          style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                        )
                      ),
                      Expanded(
                        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                          stream: NBsnaps,
                          builder: (context, snapshot){
                            List<DropdownMenuItem<String>> moveMenuItems=[
                              DropdownMenuItem(
                                value: "Untagged",
                                child: Text("Untagged",
                                style: TextStyle(color: AppColors.textMain, fontSize: (MediaQuery.sizeOf(context).width < 600)?15:16)),
                              )
                            ];

                            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                              moveMenuItems.add(
                                const DropdownMenuItem(
                                  value: "no-notebook",
                                  enabled: false,
                                  child: Text('No Notebooks available'),
                                )
                              );
                            } else {
                              moveMenuItems.addAll( snapshot.data!.docs.map((notebook) {
                                final nBData = notebook.data();
                                final nBName = nBData['name'];
                                final nBColor = AppColors.getPalette((nBData['color'] ?? 'black').toString()).main;
                                return DropdownMenuItem(
                                  value: notebook.id,
                                  child: Row(
                                    children: [
                                      Icon(Icons.my_library_books_rounded, color: nBColor, size: 20),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          nBName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: nBColor, fontSize: 16),
                                        ),
                                      )
                                    ]
                                  )
                                );
                              }));
                            }
                            return Container(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.newFill,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.borders.withAlpha(90)
                                )
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedNotebook,
                                  isExpanded: true,
                                  menuMaxHeight: 200,
                                  borderRadius: BorderRadius.circular(15),
                                  dropdownColor: AppColors.tops,
                                  items: moveMenuItems,
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      selectedNotebook = newValue;
                                    });
                                  },
                                )
                              )
                            );
                          }
                        )
                      ),
                      SizedBox(width: 20),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          await forDbUtil.createNote(nameVal.text.trim().isEmpty ? "Untitled" : nameVal.text.trim(), notebookId:(selectedNotebook=="Untagged")?null:selectedNotebook);
                          if (!thisIsEditContext.mounted) return;
                          final parentState = context.findAncestorStateOfType<_DashboardState>();
                          parentState?.generateNoteList();
                          Navigator.pop(thisIsEditContext);
                        },
                        child: CustomPaint(
                          foregroundPainter: NewPainter(
                            main: AppColors.borderSkyBlue,
                            strokeWidth: 2,
                            dashWidth: 5,
                            gap: 5,
                            radius: 10,
                          ),
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: AppColors.addLightBlue,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textMain.withAlpha(50),
                                  blurRadius: 3,
                                  offset: Offset(0, 4)
                                )
                              ]
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: AppColors.borderSkyBlue,
                              size: 30,
                            ),
                          ),
                        ),
                      )
                    ]
                  ),
                ],
              ),
            ),
          );
        }
      );
    }
  ); 
}


//Generates the widget for the notebooks - updated by FRONTEND
class NotebookWidget extends StatelessWidget {
  const NotebookWidget({
    super.key,
    required this.notebook,
    required this.userSettings,
  });

  final Notebook notebook;
  final UserSettings userSettings;

  @override
  Widget build(BuildContext context) {
    final ColorPalette palette = AppColors.getPalette(notebook.color);

    return SizedBox(
      width: 150,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NotebookPage(userSettings: userSettings,notebook: notebook),
                      ),
                    );
                    final parentState = context.findAncestorStateOfType<_DashboardState>();
                    //Feels like a bandaid solution but it works
                      if(parentState?.keepSearched??false)
                        parentState?.searchFor();
                      else
                        parentState?.refreshDashboard();
                    }, 
                    child: Container(
                      height: 170,
                      decoration: BoxDecoration(
                        color: palette.main,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textMain.withAlpha(50),
                            blurRadius: 8,
                            offset: Offset(0, 4)
                          )
                        ]
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: nbCovers(notebook.color, palette)
                      ),
                    )
                )
              ),
              SizedBox(
                width: 24,
                child: notebookOptions(notebook)
              )
            ],
          ), 
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.only(right: 25),
            child: Text(
              notebook.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.main,
                fontSize: 15,
                fontWeight: FontWeight.w900
              )
            )
          )
        ],
      )
    );
  }
}
//FRONTEND: Cover designs of notebooks (based on colors)
Widget nbCovers(String color, ColorPalette palette) {
  Widget specifics;
  switch(color.toLowerCase()) {
    case 'red':
      specifics = Positioned(left: 30, right: 16, top: 22, height: 55,
      child: Container(
        decoration: BoxDecoration(
          color: palette.accent,
          borderRadius: BorderRadius.circular(5)
        )
      ));
      break;

    case 'blue':
      specifics = Positioned(left: 30, right: 15, bottom: 15,
      child: Column(
        children: [
          Container(
            height: 9,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(5)
            )
          ),
          SizedBox(height: 6),
          Container(
            height: 9,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(5)
            )
          ),
          SizedBox(height: 6),
          Container(
            height: 9,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(5)
            )
          ),
        ]
      ));
      break;
    
    case 'yellow':
      specifics = Positioned(right: 18, top: 0, bottom: 0, width: 25,
      child: Container(color: palette.accent));
      break;
    
    case 'green':
      specifics = Positioned(right: 0, top: 72, width: 56, height: 30,
      child: Container(
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: palette.accent,
          borderRadius: BorderRadius.horizontal(left: Radius.circular(10))
        ),
        child: Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: palette.main,
            shape: BoxShape.circle
          )
        )
      ));
      break;

    case 'black':
    default:
      specifics = Positioned(left: 14, right: 0, top: 24, height: 45,
      child: Container(color: palette.accent));
      break;
  }
  return Stack(
    children: [
      Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            color: palette.accent,
            borderRadius: BorderRadius.circular(10)
          )
        )
      ),
      Positioned(left: 14, top: 0, right: 0, bottom: 0,
      child: Container(
        decoration: BoxDecoration(
          color: palette.main,
          borderRadius: BorderRadius.circular(10)
        )
      )),
      specifics
    ]
  );
}

class NewPainter extends CustomPainter {
  final Color main;
  final double strokeWidth;
  final double dashWidth;
  final double gap;
  final double radius;
  
  NewPainter({
    required this.main,
    this.strokeWidth = 5.0, 
    this.dashWidth = 7.0,
    this.gap = 5.0,
    this.radius = 15.0,
  });

  @override
  void paint(Canvas c, Size s) {
    final paint = Paint();
    paint.color = main;
    paint.strokeWidth = strokeWidth;
    paint.style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, s.width, s.height),
      Radius.circular(radius)
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        c.drawPath(metric.extractPath(distance, next), paint);  
        distance += dashWidth + gap;
      }
    }
  }
   @override
    bool shouldRepaint(covariant NewPainter oldDelegate) {
      return oldDelegate.main != main ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.radius != radius;
    }
}
Widget notebookOptions(Notebook notebook) {
  DashboardUtil dbUtil=DashboardUtil();
  void refreshParent() {
    
  }
  return PopupMenuButton(
    tooltip: "Settings",
    color: AppColors.tops,
      elevation: 3,
      offset: Offset(0, 35),
      style: ButtonStyle(overlayColor: WidgetStateProperty.all(Colors.transparent)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: AppColors.borders.withAlpha(90))
      ),
    icon: const Icon(Icons.more_vert, color: AppColors.borders),
    itemBuilder: (BuildContext context)=><PopupMenuEntry>[
      PopupMenuItem(
        onTap: () =>popupEditNotebook(context,notebook),
        child: Row(
          children: [
            Icon(Icons.create_rounded, color: AppColors.textMain, size: 20),
            SizedBox(width: 10),
            Text(
              "Edit",
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 15,
              )
            )
          ]
        )
      ),
      PopupMenuItem(
        onTap: () async {
          await dbUtil.copyNotebook(notebook);
          final parentState = context.findAncestorStateOfType<_DashboardState>();
          if(parentState?.keepSearched??false)
            parentState?.searchFor();
          else
            parentState?.refreshDashboard();
        },
        child: Row(
          children: [
            Icon(Icons.file_copy, color: AppColors.textMain, size: 20),
            SizedBox(width: 10),
            Text(
              "Copy",
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 15,
              )
            )
          ]
        )
      ),
      PopupMenuItem(
        onTap: () =>popupDetailsNotebook(context, notebook),
        child: Row(
          children: [
            Icon(Icons.sticky_note_2_rounded, color: AppColors.textMain, size: 20),
            SizedBox(width: 10),
            Text(
              "Details",
              style: TextStyle(
                color: AppColors.textMain,
                fontSize: 15,
              )
            )
          ]
        )
      ),
      PopupMenuItem(
        onTap: () async {
          await dbUtil.deleteNotebook(notebook.id);
          if (!context.mounted) return;
          final parentState = context.findAncestorStateOfType<_DashboardState>();
          if(parentState?.keepSearched??false)
            parentState?.searchFor();
          else
            parentState?.refreshDashboard();
        },
        child: Row(
          children: [
            Icon(Icons.delete, color: AppColors.backwardRed, size: 20),
            SizedBox(width: 10),
            Text(
              "Delete",
              style: TextStyle(
                color: AppColors.backwardRed,
                fontSize: 15,
              )
            )
          ]
        )
      ),
    ]
  );
}

enum ColorNotebook{black, red, blue, green, yellow}

//updated by FRONTEND
void popupEditNotebook(BuildContext context, Notebook notebook){
  //For name changing
  final nameVal = TextEditingController(text: notebook.name);

  //For the methods I made
  DashboardUtil forDbUtil=DashboardUtil();

  //For color changing, Turns the notebook's color into a member from the enum I made above
  ColorNotebook color=switch (notebook.color) {
    "black" => ColorNotebook.black,
    "red" => ColorNotebook.red,
    "blue" => ColorNotebook.blue,
    "green" => ColorNotebook.green,
    "yellow" => ColorNotebook.yellow,
    _=> ColorNotebook.black
  };

  showDialog(
    //Differentiated context and thisIsEditContext cuz a lot of things didnt work when I didnt differentiate them
    context: context, 
    builder: (BuildContext thisIsEditContext){
      return StatefulBuilder(
        builder: (thisIsEditContext, setState){
          return Dialog(
            backgroundColor: AppColors.tops,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15)
            ),
            child: Container(
              width: 400,
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.only(left: 7),
                        decoration: BoxDecoration(
                          color: AppColors.backwardGrange,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textMain.withAlpha(50),
                              blurRadius: 3,
                              offset: Offset(0, 4)
                            )
                          ]
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap:()=>Navigator.pop(thisIsEditContext),
                          child: Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              color: AppColors.tops,
                              borderRadius: BorderRadius.circular(10)
                            ),
                            child: Icon(Icons.arrow_back_rounded,
                            color: AppColors.backwardGrange,
                            size: 25)
                          )
                        ),
                      ),
                      SizedBox(width: 15),
                      Text(
                        "Edit Notebook",
                        style: TextStyle(color: AppColors.textMain, fontSize: 25, fontWeight: FontWeight.w900)
                      )
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          "Name:",
                          style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                        )
                      ),
                      Expanded(
                        child: TextField(
                          controller: nameVal,
                          style: TextStyle(color: AppColors.textMain, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: "Untitled Notebook",
                            hintStyle: TextStyle(color: AppColors.backwardGrange.withAlpha(90)),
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
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          "Color:",
                          style: TextStyle(color: AppColors.textMain, fontSize: 18, fontWeight: FontWeight.bold)
                        )),
                        Expanded(
                          child: popUpNotebook(context,chosenColor: color, select: (val) => setState(() => color = val))
                        ),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async{
                          await forDbUtil.updateNotebook(notebook.id, nameVal.text.trim(), color.name);
                          if (!thisIsEditContext.mounted) return;
                          final parentState = context.findAncestorStateOfType<_DashboardState>();
                          if(parentState?.keepSearched??false)
                            parentState?.searchFor();
                          else
                            parentState?.refreshDashboard();
                          Navigator.pop(thisIsEditContext);
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.addLightBlue,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.borderSkyBlue,
                              width: 2
                              ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.textMain.withAlpha(50),
                                blurRadius: 3,
                                offset: Offset(0, 4)
                              )
                            ]
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 30,
                            color: AppColors.borderSkyBlue
                          )
                        )
                      ),
                    ],
                  ),
                ],
              ),
            )
          );
        }
      );
    }
  ); 
}

Widget detailStamp({required String label, required Widget pairWidget}) {
  return Padding(
    padding: EdgeInsets.only(bottom: 15),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: TextStyle(color: AppColors.textMain, fontSize: 15, fontWeight: FontWeight.bold)
          )
        ),
        Expanded(child: pairWidget)
      ]
    ),
  );
}

void popupDetailsNotebook(BuildContext context, Notebook notebook){
  final Color nbColor = AppColors.getPalette(notebook.color).main;

  showDialog(
    context: context, 
    builder: (BuildContext thisIsDetailContext){
      return Dialog(
        backgroundColor: AppColors.tops,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)
        ),
        child: Container(
          width: 400,
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.only(left: 7),
                    decoration: BoxDecoration(
                      color: AppColors.backwardGrange,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textMain.withAlpha(50),
                          blurRadius: 3,
                          offset: Offset(0, 4)
                        )
                      ]
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap:()=>Navigator.pop(thisIsDetailContext),
                      child: Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          color: AppColors.tops,
                          borderRadius: BorderRadius.circular(10)
                        ),
                        child: Icon(Icons.arrow_back_rounded,
                        color: AppColors.backwardGrange,
                        size: 25)
                      )
                    ),
                  ),
                  SizedBox(width: 15),
                  Text(
                    "Notebook Details",
                    style: TextStyle(color: AppColors.textMain, fontSize: 25, fontWeight: FontWeight.w900)
                  )
                ],
              ),
              SizedBox(height: 20),
              detailStamp(
                label: "Name:",
                pairWidget: Text(
                  notebook.name,
                  style: TextStyle(color: AppColors.textMain, fontSize: 16)
                )
              ),
              detailStamp(
                label: "Color:",
                pairWidget: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: nbColor,
                        shape: BoxShape.circle
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      notebook.color[0].toUpperCase() + notebook.color.substring(1),
                      style: TextStyle(color: nbColor, fontSize: 16)
                    )
                  ],
                )
              ),
              detailStamp(
                label: "Date Created:",
                pairWidget: Text(
                  "${notebook.dateCreated}",
                  style: TextStyle(color: AppColors.textMain, fontSize: 16)
                )
              ),
              detailStamp(
                label: "Last Modified:",
                pairWidget: Text(
                  "${notebook.dateModified}",
                  style: TextStyle(color: AppColors.textMain, fontSize: 16)
                )
              ),
            ]
          ),
          
        ),
        
        /*content: SizedBox(
          width: 400,
          height: 200,
          child: Column(
            spacing: 20,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Name: ${notebook.name}"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Color: ${notebook.color }"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Date Created: ${notebook.dateCreated }"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Last Modified: ${notebook.dateModified }"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: ()=>Navigator.pop(thisIsDetailContext), 
                    child: Text("Close")
                  )
                ],
              )
            ],
          ),
        )*/
      );
    }
  );
}


void popupDetailsNote(BuildContext context, Note note){
  showDialog(
    context: context, 
    builder: (BuildContext thisIsNoteContext){
      return Dialog(
        backgroundColor: AppColors.tops,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)
        ),
        child: Container(
          width: 400,
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.only(left: 7),
                      decoration: BoxDecoration(
                        color: AppColors.backwardGrange,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.textMain.withAlpha(50),
                            blurRadius: 3,
                            offset: Offset(0, 4)
                          )
                        ]
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                          onTap:()=>Navigator.pop(thisIsNoteContext),
                          child: Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              color: AppColors.tops,
                              borderRadius: BorderRadius.circular(10)
                            ),
                            child: Icon(Icons.arrow_back_rounded,
                            color: AppColors.backwardGrange,
                            size: 25)
                          )
                      )
                  ),
                  SizedBox(width: 15),
                  Text(
                    //  changed to Note since it said Notebook earlier
                    "Note Details",
                    //  changed to Note since it said Notebook earlier
                    style: TextStyle(color: AppColors.textMain, fontSize: 25, fontWeight: FontWeight.w900)
                  )
                ]
              ),
              SizedBox(height: 20),
              detailStamp(
                label: "Title:",
                pairWidget: Text(
                  note.title,
                  style: TextStyle(color: AppColors.textMain, fontSize: 16)
                )
              ),
              detailStamp(
                label: "Notebook ID:",
                pairWidget: Text(
                  (note.notebookId) == null ? "No Notebook" : "${note.notebookId}",
                  style: TextStyle(color: AppColors.textMain, fontSize: 16)
                )
              ),
              detailStamp(
                label: "Date Created:",
                pairWidget: Text(
                  "${note.dateCreated }",
                  style: TextStyle(color: AppColors.textMain, fontSize: 16)
                )
              ),
              detailStamp(
                label: "Last Modified:",
                pairWidget: Text(
                  "${note.dateModified }",
                  style: TextStyle(color: AppColors.textMain, fontSize: 16)
                )
              ),
                ],
              )
        )
        /*content: SizedBox(
          width: 400,
          height: 200,
          child: Column(
            spacing: 20,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Title: ${note.title}"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("NotebookId: ${note.notebookId }"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Date Created: ${note.dateCreated }"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text("Last Modified: ${note.dateModified }"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: ()=>Navigator.pop(thisIsNoteContext), 
                    child: Text("Close")
                  )
                ],
              )
            ],
          ),
        )*/
      );
    }
  );
}

//updated by FRONTEND
Widget noteOptionsMenu(Note note){
  DashboardUtil dbUtil=DashboardUtil();
  final noteMenu = MenuStyle(
    backgroundColor: WidgetStatePropertyAll(AppColors.tops),
    surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    elevation: WidgetStatePropertyAll(3),
    maximumSize: WidgetStatePropertyAll(Size(double.infinity, 200)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: BorderSide(color: AppColors.borders.withAlpha(90))
    ))
  );
  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('users').doc(dbUtil.userID).collection('notebooks').snapshots(), 
    builder: (context, snapshot){
      void refreshParent() {
        final parentState = context.findAncestorStateOfType<_DashboardState>();
        if(parentState?.keepSearched??false)
          parentState?.searchFor();
        else
          parentState?.refreshDashboard();
      }
      
      List<Widget> moveMenuItems=[
        MenuItemButton(
          onPressed: () {
              dbUtil.updateNote(note.id, note.title, null);
              refreshParent();
            },
            child: Text("Untagged",
            style: TextStyle(color: AppColors.textMain, fontSize: 16)),
        )
      ];

      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
        moveMenuItems.add(
          const MenuItemButton(
            onPressed: null,
            child: Text('No Notebooks available'),
          )
        );
      } else {
        moveMenuItems.addAll( snapshot.data!.docs.map((notebook) {
          final nBData = notebook.data();
          final nBName = nBData['name'];
          final nBColor = AppColors.getPalette((nBData['color'] ?? 'black').toString()).main;
          return MenuItemButton(
            leadingIcon: Icon(Icons.my_library_books_rounded, color: nBColor, size: 20),
            onPressed: () {
              dbUtil.updateNote(note.id, note.title, notebook.id);
              refreshParent();
            },
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 150),
              child: Text(
                nBName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: nBColor, fontSize: 16),
              )
            ),
          );
        }).toList());
      }

      return MenuAnchor(
        style: noteMenu,
        builder: (BuildContext context, MenuController controller, Widget? child) {
          return IconButton(
            tooltip: 'Settings',
            style: ButtonStyle(overlayColor: WidgetStateProperty.all(Colors.transparent)),
            onPressed: () {
              controller.isOpen ? controller.close() : controller.open();
            },
            icon: const Icon(Icons.more_vert, color: AppColors.borders),
          );
        },
        menuChildren: <Widget>[
          // SubMenu Config See Above how moveMenuItems gets created
          SubmenuButton(
            menuChildren: moveMenuItems,
            menuStyle: noteMenu,
            leadingIcon: Icon(Icons.layers_rounded, color: AppColors.textMain, size: 20),
            child: const Text('Move',
            style: TextStyle(color: AppColors.textMain, fontSize: 15)),
          ),
          MenuItemButton(
            onPressed: () async {
              await dbUtil.copyNote(note);
              refreshParent();
            },
            leadingIcon: Icon(Icons.file_copy, color: AppColors.textMain, size: 20),
            child: Text("Copy",
            style: TextStyle(color: AppColors.textMain, fontSize: 15))
          ),
          MenuItemButton(
            onPressed: () =>popupDetailsNote(context, note),
            leadingIcon: Icon(Icons.sticky_note_2_rounded, color: AppColors.textMain, size: 20),
            child: Text("Details",
            style: TextStyle(color: AppColors.textMain, fontSize: 15))
          ),
          MenuItemButton(
            onPressed: () async {
              await dbUtil.deleteNote(note.id);
              if (!context.mounted) return;
              refreshParent();
            },
            leadingIcon: Icon(Icons.delete, color: AppColors.backwardRed, size: 20),
            child: Text("Delete",
            style: TextStyle(color: AppColors.backwardRed, fontSize: 15))
          ),
        ],
      );
    }
  );
}
