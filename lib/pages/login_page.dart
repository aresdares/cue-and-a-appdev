import 'package:appdev_project/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import '../services/ui_builder.dart';
import '../services/authentication.dart';
import '../themes/colors.dart';
import 'dart:async';

class LogApp extends StatelessWidget {
  new({super.key, required this.userSettings});

  final UserSettings userSettings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cue and A Login',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.forwardBlue)
        //primarySwatch: Colors.blue,
        ),
      // StreamBuilder listens to login/logout events in real time
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            userSettings.setUser(FirebaseAuth.instance.currentUser!);
            return Dashboard(userSettings: userSettings,);
          }
          return DummyLogin(userSettings: userSettings);
        },
      ),
    );
  }
}
class DummyLogin extends StatefulWidget {
  new({super.key, required this.userSettings});

  final UserSettings userSettings;

  @override
  State<DummyLogin> createState() => _DummyLoginState();
}

class _DummyLoginState extends State<DummyLogin> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  Authentication auth=Authentication();
  bool _isLogin = true;
  String errorMessage="";
  bool hidePass = true;
  Timer? errDuration;
  
  void _clearErr() {
    errDuration?.cancel();
  if (errorMessage.isNotEmpty) {
    setState(() {
      errorMessage = "";
    });
  }
  }
  
  void _showErr(String msg) {
    errDuration?.cancel();
    setState(() {
      errorMessage = msg;
    });
    errDuration = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          errorMessage = "";
        });
      }
    });
  }
  
  Future<void> _submit() async{
    try {
      final email=_emailController.text.trim();
      final password=_passwordController.text.trim();
      if (_isLogin){
        await auth.signIn(email: email, password: password);
      }
      else{
        await auth.signUp(email: email, password: password);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _showErr(e.message ?? "Authentication failed.");
      }); 
    }
  }
  
  @override
  void dispose() {
    errDuration?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: UiBuilder.appBarBuilder(this,"Login", disableMenu: true, disableBack: true),
      drawer: UiBuilder.drawerBuilder(this),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Center(
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset('lib/images/Logo.png',
                  width: 150, height: 150),
                  SizedBox(height: 15),
                  Text(
                    _isLogin ? "Sign in to Cue&A" : "Create an account",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMain, fontSize: 26, fontWeight: FontWeight.w900)
                  ),
                  SizedBox(height: 30),
                  loginInput(controller: _emailController, label: "Email", icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => _clearErr()),
                  SizedBox(height: 15),
                  loginInput(controller: _passwordController, label: "Password", icon: Icons.lock_outline_rounded, hidePass: hidePass,
                  suffixIcon: IconButton(
                    onPressed: () => setState(() {
                      hidePass = !hidePass;
                    }),
                    icon: Icon(hidePass
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                    color: AppColors.borders, size: 20)
                  ),
                  onChanged: (_) => _clearErr()),
                  if (errorMessage.isNotEmpty)...[
                    SizedBox(height: 15),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.backwardRed, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    width: 200,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.textMain,
                        foregroundColor: AppColors.tops,
                        shadowColor: AppColors.textMain.withAlpha(90),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)
                        )
                      ),
                      child: Text(_isLogin ? 'Login' : 'Create Account',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                    ),
                  ),
                  SizedBox(height: 30),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        SnackBar snackBar;
                        if (_emailController.text.trim().isEmpty){
                          snackBar=SnackBar(content: Text("Please input a valid email"));
                        }
                        else{
                          auth.resetPassword(_emailController.text.trim());
                          snackBar=SnackBar(content: Text("Password reset link sent to ${_emailController.text.trim()}"));
                        }
                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      },
                      child: Text('Forgot Password?',
                      style: TextStyle(color: AppColors.forwardBlue, fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() => _isLogin = !_isLogin),
                      child: Text(_isLogin
                          ? 'Need an account? Sign Up'
                          : 'Already have an account? Login',
                          style: TextStyle(color: AppColors.forwardBlue, fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              )
            )
          )
        )
      )
    );
  }
}

Widget loginInput({required TextEditingController controller, required String label, required IconData icon, bool hidePass = false, TextInputType? keyboardType, Widget? suffixIcon, ValueChanged<String>? onChanged}) {
  return Container(
    height: 50,
    decoration: BoxDecoration(
      color: AppColors.tops,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borders.withAlpha(90)),
      boxShadow: [
        BoxShadow(
          color: AppColors.textMain.withAlpha(20),
          blurRadius: 3,
          offset: Offset(0, 3)
        )
      ]
    ),
    child: TextField(
      controller: controller,
      obscureText: hidePass,
      keyboardType: keyboardType,
      style: TextStyle(color: AppColors.textMain, fontSize: 15),
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(color: AppColors.borders, fontSize: 15),
        prefixIcon: Icon(icon, color: AppColors.textMain, size: 20),
        suffixIcon: suffixIcon,
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: 15)
      ),
    )
  );
}
