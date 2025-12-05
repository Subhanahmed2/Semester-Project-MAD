import 'package:flutter/material.dart';
import '../models/timetable_model.dart';
import '../services/api_service.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({Key? key}) : super(key: key);

  @override
  _TimetableScreenState createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  List<TimetableModel> timetable = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTimetable();
  }

  void fetchTimetable() async {
    setState(() => isLoading = true);
    timetable = await ApiService.getTimetable();
    setState(() => isLoading = false);
  }

  void showAddOrUpdateDialog({TimetableModel? existing}) {
    final subjectController = TextEditingController(text: existing?.subject ?? '');
    final dayController = TextEditingController(text: existing?.day ?? '');
    final startController = TextEditingController(text: existing?.startTime ?? '');
    final endController = TextEditingController(text: existing?.endTime ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(existing == null ? "Add Timetable Entry" : "Update Entry"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: subjectController, decoration: InputDecoration(labelText: "Subject")),
              TextField(controller: dayController, decoration: InputDecoration(labelText: "Day")),
              TextField(controller: startController, decoration: InputDecoration(labelText: "Start Time")),
              TextField(controller: endController, decoration: InputDecoration(labelText: "End Time")),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newEntry = TimetableModel(
                id: existing?.id ?? '', // use existing id for update
                subject: subjectController.text.trim(),
                day: dayController.text.trim(),
                startTime: startController.text.trim(),
                endTime: endController.text.trim(),
              );

              if (existing == null) {
                await ApiService.addTimetable(newEntry);
              } else {
                await ApiService.updateTimetable(newEntry);
              }

              Navigator.pop(context);
              fetchTimetable();
            },
            child: Text(existing == null ? "Add" : "Update"),
          ),
        ],
      ),
    );
  }

  void deleteEntry(String id) async {
    bool confirmed = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete Entry"),
        content: Text("Are you sure you want to delete this entry?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text("Delete")),
        ],
      ),
    );

    if (confirmed) {
      await ApiService.deleteTimetable(id);
      fetchTimetable();
    }
  }

  Widget _timetableCard(TimetableModel entry) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Icon(Icons.schedule, color: Colors.blue[900]),
        title: Text(entry.subject, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("${entry.day} | ${entry.startTime} - ${entry.endTime}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.green),
              onPressed: () => showAddOrUpdateDialog(existing: entry),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => deleteEntry(entry.id),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Timetable"),
        backgroundColor: Colors.blue[900],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.blue[900]))
          : timetable.isEmpty
          ? Center(child: Text("No timetable entries yet.", style: TextStyle(fontSize: 18)))
          : SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: timetable.map((e) => _timetableCard(e)).toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue[900],
        child: Icon(Icons.add),
        onPressed: () => showAddOrUpdateDialog(),
      ),
    );
  }
}
