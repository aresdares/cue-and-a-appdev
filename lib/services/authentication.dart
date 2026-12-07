import 'package:firebase_auth/firebase_auth.dart';

//Instantiate after calling await FireBase.initializeApp() so it functions properly

class Authentication {
  final FirebaseAuth _auth;
  Authentication({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

//Basic auth methods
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

//For forget password
  Future<void> resetPassword(String email) async {
    try {
      return await _auth.sendPasswordResetEmail(
        email: email.trim()
      );
    } on FirebaseAuthException{
      rethrow;
    }
  }

//Only ever used during the changing of account info so it doesnt matter that it does nothing when empty user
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

//Turned it into a bool to check if the user entered the right info so it doesnt go to change email/password w/o checkin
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



