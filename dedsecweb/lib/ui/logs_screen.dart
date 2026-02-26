import 'package:flutter/material.dart';
import '../termux_bridge.dart';

class LogsScreen extends StatefulWidget {
  @override
  _LogsScreenState createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  String _logs = "Loading logs...";

  @override
  void initState() {
    super.initState();
    _refreshLogs();
  }

  void _refreshLogs() async {
    final logs = await TermuxBridge.readLog();
    setState(() {
      _logs = logs;
    });
  }

  void _clearLogs() async {
    await TermuxBridge.clearLog();
    _refreshLogs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Termux Execution Logs'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _refreshLogs),
          IconButton(icon: Icon(Icons.delete), onPressed: _clearLogs),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black87,
        padding: EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Text(
            _logs,
            style: TextStyle(fontFamily: 'monospace', color: Colors.greenAccent),
          ),
        ),
      ),
    );
  }
}
