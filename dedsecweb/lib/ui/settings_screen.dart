import 'package:flutter/material.dart';
import '../app_settings.dart';

class SettingsScreen extends StatefulWidget {
  final AppSettings settings;
  const SettingsScreen({Key? key, required this.settings}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _docRootController;
  late TextEditingController _portController;
  late TextEditingController _pmaFolderController;

  @override
  void initState() {
    super.initState();
    _docRootController = TextEditingController(text: widget.settings.docRoot);
    _portController = TextEditingController(text: widget.settings.port.toString());
    _pmaFolderController = TextEditingController(text: widget.settings.pmaFolder);
  }

  void _save() {
    widget.settings.setDocRoot(_docRootController.text);
    widget.settings.setPort(int.tryParse(_portController.text) ?? 8001);
    widget.settings.setPmaFolder(_pmaFolderController.text);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Settings Saved!')));
  }

  void _reset() async {
    await widget.settings.resetToDefaults();
    setState(() {
      _docRootController.text = widget.settings.docRoot;
      _portController.text = widget.settings.port.toString();
      _pmaFolderController.text = widget.settings.pmaFolder;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Settings Reset to Defaults')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          TextField(
            controller: _docRootController,
            decoration: InputDecoration(
              labelText: 'Document Root Path',
              helperText: 'Must be within /data/data/com.termux/files/home/',
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _portController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'PHP Server Port',
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: _pmaFolderController,
            decoration: InputDecoration(
              labelText: 'phpMyAdmin Subfolder Name',
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 24),
          DropdownButtonFormField<String>(
            value: widget.settings.themeMode,
            decoration: InputDecoration(labelText: 'Theme Mode', border: OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'system', child: Text('System')),
              DropdownMenuItem(value: 'light', child: Text('Light')),
              DropdownMenuItem(value: 'dark', child: Text('Dark')),
            ],
            onChanged: (val) {
              if (val != null) widget.settings.setTheme(val);
            },
          ),
          SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton(onPressed: _reset, child: Text('Reset Defaults')),
              ElevatedButton(onPressed: _save, child: Text('Save Settings')),
            ],
          )
        ],
      ),
    );
  }
}
