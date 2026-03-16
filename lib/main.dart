import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart';
import 'screens/admin_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // Hàm lấy vai trò người dùng từ Firebase Database
  Future<String?> _getUserRole(String uid) async {
    try {
      DatabaseReference userRef =
          FirebaseDatabase.instance.ref().child('users').child(uid);
      DataSnapshot snapshot = await userRef.get();
      if (snapshot.exists) {
        return snapshot.child('role').value as String?;
      }
      return null;
    } catch (e) {
      print('Error fetching user role: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Shop',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Text('Error: ${snapshot.error}')),
            );
          }
          if (snapshot.hasData) {
            // Người dùng đã đăng nhập
            User user = snapshot.data!;
            return FutureBuilder<String?>(
              future: _getUserRole(user.uid),
              builder: (context, roleSnapshot) {
                if (roleSnapshot.connectionState == ConnectionState.waiting) {
                  return Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (roleSnapshot.hasError) {
                  return Scaffold(
                    body: Center(child: Text('Error: ${roleSnapshot.error}')),
                  );
                }
                String? userRole = roleSnapshot.data;
                print('User role: $userRole');
                if (userRole == 'admin') {
                  return AdminScreen();
                } else {
                  return HomeScreen();
                }
              },
            );
          }
          // Người dùng chưa đăng nhập
          return WelcomeScreen();
        },
      ),
    );
  }
}