import "package:appdev_project/main.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "../databases/database.dart";
import "../services/ui_builder.dart";

class DashboardUtil {
  String? get userID => FirebaseAuth.instance.currentUser?.uid;

  Future<String> createNotebook(String name, String color) async{
    Notebook notebook=Notebook(id: "", name: name, color: color, dateCreated: DateTime.now(), dateModified: DateTime.now());
    
    DocumentReference referenceObj= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notebooks').add(notebook.toMap());

    return referenceObj.id;
  }

  Future<String> createNote(String title, {String? notebookId,}) async{
    Note note=Note(id: "", title: title, notebookId: notebookId, dateCreated: DateTime.now(), dateModified: DateTime.now());
    
    DocumentReference referenceObj= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').add(note.toMap());

    return referenceObj.id;
  }

  Future<String> createContent(String topic, String information, String noteId, int position) async{
    ContentItem content=ContentItem(id: "", noteId: noteId, topic: topic, information: information, position: position);
    
    DocumentReference referenceObj= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').doc(noteId).collection('contents').add(content.toMap());

    return referenceObj.id;
  }

  Future<Notebook> getNotebook(String id) async{
    DocumentSnapshot<Map<String,dynamic>> map= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notebooks').doc(id).get();

    return Notebook.fromMap(map.data() as Map<String,dynamic>, id);
  }

  Future<Note> getNote(String id) async{
    DocumentSnapshot<Map<String,dynamic>> map= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').doc(id).get();

    return Note.fromMap(map.data() as Map<String,dynamic>, id);
  }
  
  Future<void> updateNote(String noteId, String title, String? notebookId) async{
    await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').doc(noteId).update({
      'notebookId':notebookId,
      'title':title,
      'dateModified':DateTime.now()
    });
  }

  Future<void> copyNotebook(Notebook notebook) async{
    String newNotebookId= await createNotebook("Copy of ${notebook.name}", notebook.color);
    QuerySnapshot<Map<String, dynamic>> notes= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').where('notebookId', isEqualTo: notebook.id).get();
    for (var note in notes.docs){
      final data=note.data();
      await copyNote(
        Note(id: note.id,notebookId: newNotebookId, title: data['title'], dateCreated: DateTime.now(), dateModified: DateTime.now())
      );
    }
  }

  Future<void> copyNote(Note note) async{
    String newNoteId=await createNote(note.title, notebookId: note.notebookId);
    QuerySnapshot<Map<String, dynamic>> contents= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').doc(note.id).collection('contents').where('noteId', isEqualTo: note.id).get();
    for (var content in contents.docs){
      final data=content.data();
      await createContent(data['topic'], data['information'], newNoteId,data['position']);
    }
  }

  Future<void> updateNotebook(String id, String name, String color) async{
    await FirebaseFirestore.instance.collection('users').doc(userID).collection('notebooks').doc(id).update({
      'name':name,
      'color':color,
      'dateModified':DateTime.now()
    });

  }

  Future<void> deleteNotebook(String id) async{
    QuerySnapshot<Map<String, dynamic>> notes= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').where('notebookId', isEqualTo: id).get();
    await Future.wait(
      notes.docs.map((note)=>deleteNote(note.id))
    );
    
    await FirebaseFirestore.instance.collection('users').doc(userID).collection('notebooks').doc(id).delete();
  }

  Future<void> deleteNote(String id) async{
    QuerySnapshot<Map<String, dynamic>> contents= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').doc(id).collection('contents').get();
    await Future.wait(
      contents.docs.map((content)=> FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').doc(id).collection('contents').doc(content.id).delete())
    );

    await FirebaseFirestore.instance.collection('users').doc(userID).collection('notes').doc(id).delete();
  }
  Future<List<Notebook>> getNotebookList() async{
    List<Notebook> nBookList=[];
    QuerySnapshot<Map<String, dynamic>> nBooks= await FirebaseFirestore.instance.collection('users').doc(userID).collection('notebooks').get();
    for (var doc in nBooks.docs){
      final data=doc.data();
      nBookList.add(
       Notebook(id: doc.id, name: data['name'], color: data['color'], dateCreated: (data['dateCreated']as Timestamp).toDate(), dateModified: (data['dateModified']as Timestamp).toDate())
      );
    }
    return nBookList;
  }
}

