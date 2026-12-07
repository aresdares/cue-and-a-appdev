import 'package:firebase_auth/firebase_auth.dart';

//Instantiate after calling await FireBase.initializeApp()
class Authentication {
  final FirebaseAuth _auth;
  Authentication({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({required String email, required String password}) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException{
      rethrow;
    }
  }

  Future<UserCredential> signUp({required String email, required String password}) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException {
      rethrow;
    }
  }

  Future<void> signOut() async {
    print("in auth");
    await _auth.signOut();
    print("logged out");
  }

  Future<void> resetPassword(String email) async {
    try {
      return await _auth.sendPasswordResetEmail(
        email: email.trim()
      );
    } on FirebaseAuthException{
      rethrow;
    }
  }

  Future<void> changeEmail(String newEmail) async {
    try {
      if(_auth.currentUser!=null){
        await _auth.currentUser!.verifyBeforeUpdateEmail(newEmail);
      }
    } on FirebaseAuthException{
      rethrow;
    }
  }

  Future<void> changePassword(String newPassword) async {
    try {
      if(_auth.currentUser!=null){
        return await _auth.currentUser!.updatePassword(newPassword);
      }
    } on FirebaseAuthException{
      rethrow;
    }
  }

  Future<bool> reauthUser(String password) async{
    if (_auth.currentUser!=null && _auth.currentUser?.email !=null){
      AuthCredential creds= EmailAuthProvider.credential(email: _auth.currentUser!.email!, password: password);
      try{
        await _auth.currentUser!.reauthenticateWithCredential(creds);
        return true;
      }
      on FirebaseAuthException catch(e){
        if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return false;
        }
        rethrow;
      }
    }
    return false;
  }
}



