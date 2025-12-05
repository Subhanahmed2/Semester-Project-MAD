import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'timetable_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserModel? currentUser;
  bool isLoading = true;
  int _currentIndex = 0;

  // Example motivational quotes
  final List<String> quotes = [
    "Study hard, dream big!",
    "Success is built on consistency.",
    "One step at a time leads to success.",
    "Learning never exhausts the mind.",
    "Today’s effort, tomorrow’s achievement."
  ];
  String currentQuote = "";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('userId');

    if (userId != null) {
      UserModel? user = await ApiService.getProfile(userId);
      setState(() {
        currentUser = user;
        currentQuote = (quotes..shuffle()).first;
        isLoading = false;
      });
    } else {
      setState(() {
        currentQuote = (quotes..shuffle()).first;
        isLoading = false;
      });
    }
  }

  void logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => LoginScreen()));
  }

  Widget _infoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.all(16),
        width: MediaQuery.of(context).size.width / 2.3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: Colors.blue[900]),
            SizedBox(height: 8),
            Text(title,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 16, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _upcomingClassCard(String subject, String time) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(Icons.schedule, color: Colors.blue[900]),
        title: Text(subject, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(time),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          title: Text("Study Time"),
          backgroundColor: Colors.blue[900],
        ),
        body: Center(child: CircularProgressIndicator(color: Colors.blue[900])),
      );
    }

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: Text("Study Time"),
        backgroundColor: Colors.blue[900],
        actions: [
          IconButton(icon: Icon(Icons.logout), onPressed: logout),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Text
            Text(
              "Welcome, ${currentUser?.name ?? 'User'}!",
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900]),
            ),
            SizedBox(height: 10),

            // Quote Section
            Container(
              margin: EdgeInsets.symmetric(vertical: 20),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "\"$currentQuote\"",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    color: Colors.blue[900]),
              ),
            ),

            // Quick Stats Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoCard("Semester", currentUser?.semester ?? "-", Icons.school),
                _infoCard("SAP ID", currentUser?.sapId ?? "-", Icons.badge),
              ],
            ),

            SizedBox(height: 20),

            // Upcoming Classes / Reminders (example static for now)
            Text(
              "Upcoming Classes Today",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900]),
            ),
            SizedBox(height: 10),
            _upcomingClassCard("Mathematics", "Today 10:00 AM - 11:00 AM"),
            _upcomingClassCard("Physics", "Today 1:00 PM - 2:00 PM"),
            _upcomingClassCard("Computer Science", "Today 3:00 PM - 4:00 PM"),
            SizedBox(height: 50),
          ],
        ),
      ),

      // Footer Navigation
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.blue[900],
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.blue[200],
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
            // Home: do nothing
              break;
            case 1:
              if (currentUser != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ProfileScreen(userId: currentUser!.id)),
                );
              }
              break;
            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TimetableScreen()),
              );
              break;
            case 3:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen(userId: '',)),
              );
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: "Timetable"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}
