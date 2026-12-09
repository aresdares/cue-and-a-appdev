import "package:appdev_project/pages/dashboard_page.dart";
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

import 'note_editor_page.dart';
import 'flashcard_page.dart';

class NotebookPage extends StatefulWidget {
  const new({super.key, required this.userSettings, required this.notebook});
  final UserSettings userSettings;
  final Notebook notebook; 
  @override
  State<NotebookPage> createState() => _NotebookPageState();
}

class _NotebookPageState extends State<NotebookPage> {
  late Notebook notebook;
  String? get userID => FirebaseAuth.instance.currentUser?.uid;
  List<Note> noteList=[];
  DashboardUtil dashboardUtil=DashboardUtil();
  TextEditingController search=TextEditingController();
  final List<String> sortingBy =['A-Z', 'Z-A', 'Date Created','Date Modified'];
  int sortingByIndex=0;
  
  void searchFor() async{
    String toBeSearched=search.text.trim().toLowerCase();//Stores lowercase version of whatever was searched for case insensitivity
    noteList.clear();
    List<Note> loadedNotes = [];
    QuerySnapshot<Map<String, dynamic>> noteSnapshot= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').where('notebookId', isEqualTo: notebook.id).get();
    for (var doc in noteSnapshot.docs){
      final data=doc.data();
      final nameForCompare = (data['title'] ?? '').toString().toLowerCase();
      if(toBeSearched.isEmpty||nameForCompare.contains(toBeSearched)){
        loadedNotes.add(
          Note(id: doc.id,notebookId: data['notebookId'], title: data['title'], dateCreated: (data['dateCreated']as Timestamp).toDate(), dateModified: (data['dateModified']as Timestamp).toDate())
        );
      }
    }
    setState(() {
      noteList=loadedNotes;
    });
  }

  @override
  void initState() {
    super.initState();
    notebook=widget.notebook;
    refreshDashboard();
  }

//For generating the notes you see on dashboard
  void refreshDashboard() async{
    if (!mounted) return;
    await Future.wait([
      generateNoteList()]);
    sortBy();
  }

  Future<void> generateNoteList() async{
    noteList.clear();
    List<Note> loadedNotes = [];
    QuerySnapshot<Map<String, dynamic>> querySnapshot= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').where('notebookId', isEqualTo: notebook.id).get();
    for (var doc in querySnapshot.docs){
      final data=doc.data();
      loadedNotes.add(
        Note(id: doc.id, notebookId: data['notebookId'], title: data['title'], dateCreated: (data['dateCreated']as Timestamp).toDate(), dateModified: (data['dateModified']as Timestamp).toDate())
      );
    }
    setState(() {
      noteList=loadedNotes;
    });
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
    });
    switch (sortingByIndex) {
      case 0: // A-Z
        noteList.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case 1: // Z-A
        noteList.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
        break;
      case 2: // Newest (most recently created first)
        noteList.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
        break;
      case 3: // Newest (most recently modified first)
        noteList.sort((a, b) => b.dateModified.compareTo(a.dateModified));
        break;  
    }
    setState(() {
      noteList;
    });
  }

  //updated by FRONTEND
  Widget makerWidget(BuildContext context, UserSettings userSettings, Notebook notebook){
    DashboardUtil dbUtil=DashboardUtil();
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(right: 24),
            child: InkWell(
              onTap: () async {
                await dbUtil.createNote("Untitled",notebookId: notebook.id);
                refreshDashboard();
              },
              child: CustomPaint(
                painter: NewPainter(main: AppColors.borders),
                child: Container(
                  height: 170,
                  width: 150,
                  decoration: BoxDecoration(
                    color: AppColors.newFill,
                    borderRadius: BorderRadius.circular(15)
                  ),
                  child: Icon(Icons.add_rounded, size: 50, color: AppColors.borders),
                )
              )
            )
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

  //updated by FRONTEND
  Widget noteWidget(Note note, BuildContext context, UserSettings userSettings){
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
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
                    searchFor();
                  },
                  child: Container(
                    height: 170,
                    decoration: BoxDecoration(
                      color: AppColors.tops,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textMain.withAlpha(50),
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
                          searchFor(); //FRONTEND: test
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
                          searchFor(); //FRONTEND: test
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
        ]
      )
    );
  }
  /*
    Column(
      spacing: 5,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 2,
          children: [
            ElevatedButton(
              onPressed: () async{
                await Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (context) => NoteEditorPage(noteId: note.id, userSettings: userSettings)
                  )
                );
                searchFor();
              }, 
              child: Text("Note")
            ),
            noteOptionsMenu(note)
          ],
        ),
        Text(note.title),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (context) => FlashcardPage(userSettings: widget.userSettings,noteId: note.id,flashcard: true)
                  )
                );
                searchFor();
              }, 
              child: Text("Icon for fc")
            ),
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (context) => FlashcardPage(userSettings: widget.userSettings,noteId: note.id,flashcard: false)
                  )
                );
                searchFor();
              },  
              child: Text("Icon for quiz")
            )
          ],
        )
      ],
    );
   */

  //updated by FRONTEND
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: UiBuilder.appBarBuilder(
        this,
        notebook.name, 
        disableMenu: true,
        enableSearch: true, 
        inSearch: search, onSearch: searchFor,
        forSort: incrementSort,sortBy: sortingBy.elementAt(sortingByIndex%sortingBy.length),sortIndex: sortingByIndex,
      ),
      drawer: UiBuilder.drawerBuilder(this),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 40),//Expirement with padding to make them fit
          child:Wrap(
            direction: Axis.horizontal,
            spacing: (MediaQuery.sizeOf(context).width < 600)?20:22,//Experiment with to fit
            runSpacing: (MediaQuery.sizeOf(context).width < 600)?10:30,//Experiment with to fit
            alignment: WrapAlignment.start,
            children: [
              makerWidget(context,widget.userSettings,widget.notebook),
              for (Note item in noteList)
                IntrinsicWidth(
                  child: noteWidget(item,context,widget.userSettings)
                ),
            ],
          )
        ),
      )
    );
  }
}

//updated by FRONTEND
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
                    //  changed
                    "Note Details",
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
                  "${note.notebookId }",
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
      List<Widget> moveMenuItems=[
        MenuItemButton(
          onPressed: () {
              dbUtil.updateNote(note.id, note.title, null);
              final parentState = context.findAncestorStateOfType<_NotebookPageState>();
              parentState?.refreshDashboard();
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
              final parentState = context.findAncestorStateOfType<_NotebookPageState>();
              parentState?.refreshDashboard();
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
              final parentState = context.findAncestorStateOfType<_NotebookPageState>();
              parentState!.refreshDashboard();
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
              final parentState = context.findAncestorStateOfType<_NotebookPageState>();
              parentState?.refreshDashboard();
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