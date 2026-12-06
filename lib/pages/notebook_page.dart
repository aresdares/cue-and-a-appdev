import "package:appdev_project/pages/dashboard_page.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import '../main.dart';
import "../databases/database.dart";
import '../services/ui_builder.dart';
import '../services/dashboard.dart';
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

  Widget makerWidget(BuildContext context, UserSettings userSettings, Notebook notebook){
    DashboardUtil dbUtil=DashboardUtil();
    return Column(
      spacing: 5,
      children: [
        IconButton.outlined(
          onPressed: () async{
            await dbUtil.createNote("Untitled",notebookId: notebook.id);
            refreshDashboard();
          },
          icon: Icon(
            Icons.add,
            size: 50
          ),
          style: IconButton.styleFrom(
            fixedSize:  Size(80, 100),
            side: BorderSide(color: Colors.grey, width: 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
        ),
        Text("New..."),
      ],
    );
  }

  Widget noteWidget(Note note, BuildContext context, UserSettings userSettings){
    return Column(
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: UiBuilder.appBarBuilder(
        this,
        notebook.name, 
        enableSearch: true, 
        inSearch: search, onSearch: searchFor,
        forSort: incrementSort,sortBy: sortingBy.elementAt(sortingByIndex%sortingBy.length),sortIndex: sortingByIndex,
      ),
      drawer: UiBuilder.drawerBuilder(this),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 30),//Expirement with padding to make them fit
          child:Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 20,
            children: [
              SizedBox(
                child: Wrap(
                  direction: Axis.horizontal,
                  spacing: 24,//Experiment with to fit
                  runSpacing: 24,//Experiment with to fit
                  alignment: WrapAlignment.start,
                  children: [
                    makerWidget(context,widget.userSettings,widget.notebook),
                    for (Note item in noteList)
                    IntrinsicWidth(
                      child: noteWidget(item,context,widget.userSettings)
                    ),
                    /*
                    for (Note item in noteList) 
                    IntrinsicWidth(
                      child: noteWidget(item)
                    )*/
                  ],
                )
              )
            ],
          ),
        ),
      )
    );
  }
}


void popupDetailsNote(BuildContext context, Note note){
  showDialog(
    context: context, 
    builder: (BuildContext thisIsNoteContext){
      return AlertDialog(
        title: Text("Notebook Details"),
        content: SizedBox(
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
        )
      );
    }
  );
}

Widget noteOptionsMenu(Note note){
  DashboardUtil dbUtil=DashboardUtil();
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
            child: Text("Untagged"),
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
          return MenuItemButton(
            onPressed: () {
              dbUtil.updateNote(note.id, note.title, notebook.id);
              final parentState = context.findAncestorStateOfType<_NotebookPageState>();
              parentState?.refreshDashboard();
            },
            child: Text(
              nBName,
              style: TextStyle(
                color:switch(nBData['color']){
                  "red" => Colors.red,
                  "blue" => Colors.blue,
                  "green" => Colors.green,
                  "yellow" => Colors.yellow,
                  _ => Colors.black,
                }
              ),
            ),
          );
        }).toList());
      }

      return MenuAnchor(
        builder: (BuildContext context, MenuController controller, Widget? child) {
          return IconButton(
            onPressed: () {
              controller.isOpen ? controller.close() : controller.open();
            },
            icon: const Icon(Icons.more_vert),
          );
        },
        menuChildren: <Widget>[
          // SubMenu Config See Above how moveMenuItems gets created
          SubmenuButton(
            menuChildren: moveMenuItems,
            child: const Text('Move'),
          ),
          MenuItemButton(
            onPressed: () async {
              await dbUtil.copyNote(note);
              final parentState = context.findAncestorStateOfType<_NotebookPageState>();
              parentState!.refreshDashboard();
            },
            child: Text("Copy")
          ),
          MenuItemButton(
            onPressed: () =>popupDetailsNote(context, note),
            child: Text("Details")
          ),
          MenuItemButton(
            onPressed: () async {
              await dbUtil.deleteNote(note.id);
              if (!context.mounted) return;
              final parentState = context.findAncestorStateOfType<_NotebookPageState>();
              parentState?.refreshDashboard();
            },
            child: Text("Delete")
          ),
        ],
      );
    }
  );
}