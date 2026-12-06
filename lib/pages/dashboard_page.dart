import "package:appdev_project/pages/note_editor_page.dart";
import "package:appdev_project/pages/notebook_page.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import '../main.dart';
import "../databases/database.dart";
import '../services/ui_builder.dart';
import '../services/dashboard.dart';
import 'flashcard_page.dart';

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
  
  Widget noteWidget(Note note, BuildContext context, UserSettings userSettings){
    return Column(
      spacing: 5,
      children: [
        if(note.notebookId!=null)
          Text("From ${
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
        )
        ,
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
                if(keepSearched)
                  searchFor();
                else
                  refreshDashboard();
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
                if(keepSearched)
                  searchFor();
                else
                  refreshDashboard();
              },
              child: Text("FC")
            ),
            ElevatedButton(
              onPressed: () async {
                await Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (context) => FlashcardPage(userSettings: widget.userSettings,noteId: note.id,flashcard: false)
                  )
                );
                if(keepSearched)
                  searchFor();
                else
                  refreshDashboard();
              }, 
              child: Text("Quiz")
            )
          ],
        )
      ],
    );
  }

  //Generates the widget for the notebooks
  Widget notebookWidget (Notebook notebook, UserSettings userSettings){
      return Column(
        spacing: 5,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: switch (notebook.color) { //Adjustable for Frontend
                    "red" => Colors.red,
                    "blue" => Colors.blue,
                    "green" => Colors.green,
                    "yellow" => Colors.yellow,
                    _ => Colors.black,
                  }
                ),
                onPressed: () async{
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotebookPage(userSettings: userSettings,notebook: notebook),
                    ),
                  );
                  if(keepSearched)
                    searchFor();
                  else
                    refreshDashboard();
                }, 
                child: Text("Notebook")
              ),
              notebookOptions(notebook)
            ],
          ), 
          Text(notebook.name),
        ],
      );
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: UiBuilder.appBarBuilder(
        this,
        "Dashboard",
        disableBack: true, 
        enableSearch: true, inSearch: search,
        onSearch: searchFor,
        forSort: incrementSort,sortBy: sortingBy.elementAt(sortingByIndex%sortingBy.length),sortIndex: sortingByIndex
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
                    makerWidget(widget.userSettings),
                    for (Notebook item in notebookList)
                    IntrinsicWidth(
                      child: notebookWidget(item,widget.userSettings,)
                    ),
                    for (Note item in noteList) 
                    IntrinsicWidth(
                      child: noteWidget(item,context,widget.userSettings)
                    )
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

//This is the New button with the add icon
Widget makerWidget(UserSettings userSettings){
  return Column(
    spacing: 5,
    children: [
      PopupMenuButton(
        child: Container(
          height: 100,
          width: 80,
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey,
              width: 1
            )
          ),
          child: Icon(
            Icons.add,
            size: 50,
          ),
        ),
        itemBuilder: (BuildContext context)=><PopupMenuEntry>[
          PopupMenuItem(
            onTap: () {
              makeANotebook(context, userSettings);
            },
            child: Text("New Notebook")
          ),
          PopupMenuItem(
            onTap: (){
              makeANote(context);
            },
            child: Text("New Note")
          ),
        ]
      ),
      Text("New..."),
    ],
  );
}

//used popupEditNotebook as a template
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
          return AlertDialog(
            title: Row(
              children: [
                IconButton(
                  onPressed: ()=>Navigator.pop(thisIsEditContext), 
                  icon: Icon(Icons.exit_to_app)
                ),
                Text("New Notebook")
              ],
            ),
            content: SizedBox(
              width: 400,
              height: 160,
              child: Column(
                spacing: 20,
                children: [
                  Row(
                    children: [
                      Text("Name: "),
                      SizedBox(
                        width: 200,
                        child: TextField(
                          controller: nameVal,  
                        ),
                      )
                    ],
                  ),
                  Row(
                    children: [
                      Text("Color: "),
                      //Radio Buttons to set ColorNotebook cuz the example in FlutterDocs did the same thing
                      RadioGroup<ColorNotebook>(
                        groupValue: color,
                        onChanged: (value){
                          setState((){
                            color=value??ColorNotebook.black;
                          });
                        }, 
                        child: Row(
                          children: [
                            Radio<ColorNotebook>(value: ColorNotebook.black),
                            Radio<ColorNotebook>(value: ColorNotebook.red),
                            Radio<ColorNotebook>(value: ColorNotebook.blue),
                            Radio<ColorNotebook>(value: ColorNotebook.green),
                            Radio<ColorNotebook>(value: ColorNotebook.yellow),
                          ],
                        )
                      )
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () async{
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
                        //For Frontend to edit
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey,
                              width: 1
                            )
                          ),
                          child: Icon(
                            Icons.add,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )
          );
        }
      );
    }
  ); 
}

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
          return AlertDialog(
            title: Row(
              children: [
                IconButton(
                  onPressed: ()=>Navigator.pop(thisIsEditContext), 
                  icon: Icon(Icons.exit_to_app)
                ),
                Text("New Note")
              ],
            ),
            content: SizedBox(
              width: 400,
              height: 200,
              child: Column(
                spacing: 20,
                children: [
                  Row(
                    children: [
                      Text("Name: "),
                      SizedBox(
                        width: 200,
                        child: TextField(
                          controller: nameVal,  
                        ),
                      )
                    ],
                  ),
                  Row(
                    children: [
                      Text("Notebook: "),
                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: NBsnaps,
                        builder: (context, snapshot){
                          List<DropdownMenuItem<String>> moveMenuItems=[
                            DropdownMenuItem(
                              value: "Untagged",
                              child: Text("Untagged"),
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
                              return DropdownMenuItem(
                                value: notebook.id,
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
                            }));
                          }
                          return DropdownButton<String>(
                            value: selectedNotebook,
                            items: moveMenuItems,
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedNotebook = newValue;
                              });
                            },
                          );
                        }
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () async{
                          await forDbUtil.createNote(nameVal.text.trim().isEmpty ? "Untitled" : nameVal.text.trim(), notebookId:(selectedNotebook=="Untagged")?null:selectedNotebook);
                          if (!thisIsEditContext.mounted) return;
                          final parentState = context.findAncestorStateOfType<_DashboardState>();
                          parentState?.generateNoteList();
                          Navigator.pop(thisIsEditContext);
                        }, 
                        //For Frontend to edit
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey,
                              width: 1
                            )
                          ),
                          child: Icon(
                            Icons.add,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )
          );
        }
      );
    }
  ); 
}




Widget notebookOptions(Notebook notebook) {
  DashboardUtil dbUtil=DashboardUtil();
  return PopupMenuButton(
    icon: const Icon(Icons.more_vert),
    itemBuilder: (BuildContext context)=><PopupMenuEntry>[
      PopupMenuItem(
        onTap: () =>popupEditNotebook(context,notebook),
        child: Text("Edit")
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
        child: Text("Copy")
      ),
      PopupMenuItem(
        onTap: () =>popupDetailsNotebook(context, notebook),
        child: Text("Details")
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
        child: Text("Delete")
      ),
    ]
  );
}

enum ColorNotebook{black, red, blue, green, yellow}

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
          return AlertDialog(
            title: Text("Edit Notebook Details"),
            content: SizedBox(
              width: 400,
              height: 160,
              child: Column(
                spacing: 20,
                children: [
                  Row(
                    children: [
                      Text("Name: "),
                      SizedBox(
                        width: 200,
                        child: TextField(
                          controller: nameVal,  
                        ),
                      )
                    ],
                  ),
                  Row(
                    children: [
                      Text("Color: "),
                      //Radio Buttons to set ColorNotebook cuz the example in FlutterDocs did the same thing
                      RadioGroup<ColorNotebook>(
                        groupValue: color,
                        onChanged: (value){
                          setState((){
                            color=value??ColorNotebook.black;
                          });
                        }, 
                        child: Row(
                          children: [
                            Radio<ColorNotebook>(value: ColorNotebook.black),
                            Radio<ColorNotebook>(value: ColorNotebook.red),
                            Radio<ColorNotebook>(value: ColorNotebook.blue),
                            Radio<ColorNotebook>(value: ColorNotebook.green),
                            Radio<ColorNotebook>(value: ColorNotebook.yellow),
                          ],
                        )
                      )
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () async{
                          await forDbUtil.updateNotebook(notebook.id, nameVal.text.trim(), color.name);
                          if (!thisIsEditContext.mounted) return;
                          final parentState = context.findAncestorStateOfType<_DashboardState>();
                          if(parentState?.keepSearched??false)
                            parentState?.searchFor();
                          else
                            parentState?.refreshDashboard();
                          Navigator.pop(thisIsEditContext);
                        }, 
                        child: Text("Apply Changes")
                      ),
                      TextButton(
                        onPressed: ()=>Navigator.pop(thisIsEditContext), 
                        child: Text("Cancel")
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
  ); 
}

void popupDetailsNotebook(BuildContext context, Notebook notebook){
  showDialog(
    context: context, 
    builder: (BuildContext thisIsDetailContext){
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
        )
      );
    }
  );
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
              final parentState = context.findAncestorStateOfType<_DashboardState>();
              if(parentState?.keepSearched??false)
                parentState?.searchFor();
              else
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
              final parentState = context.findAncestorStateOfType<_DashboardState>();
              if(parentState?.keepSearched??false)
                parentState?.searchFor();
              else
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
              final parentState = context.findAncestorStateOfType<_DashboardState>();
              if(parentState?.keepSearched??false)
                parentState?.searchFor();
              else
                parentState?.refreshDashboard();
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
              final parentState = context.findAncestorStateOfType<_DashboardState>();
              if(parentState?.keepSearched??false)
                parentState?.searchFor();
              else
                parentState?.refreshDashboard();
            },
            child: Text("Delete")
          ),
        ],
      );
    }
  );
}
