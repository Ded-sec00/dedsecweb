import 'package:flutter/material.dart';
import '../app_settings.dart';
import '../commands.dart';
import '../termux_bridge.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'settings_screen.dart';
import 'logs_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppSettings settings;
  const HomeScreen({Key? key, required this.settings}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late List<Widget> _children;

  @override
  void initState() {
    super.initState();
    _children = [
      DashboardTab(settings: widget.settings),
      SettingsScreen(settings: widget.settings),
      LogsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _children,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
          NavigationDestination(
            icon: Icon(Icons.terminal),
            label: 'Logs',
          ),
        ],
      ),
    );
  }
}

class DashboardTab extends StatefulWidget {
  final AppSettings settings;
  const DashboardTab({Key? key, required this.settings}) : super(key: key);

  @override
  _DashboardTabState createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  late WebViewController _webViewController;
  bool _dbRunning = false;
  bool _phpRunning = false;

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString('<h3 style="font-family:sans-serif; text-align:center; margin-top:50px;">Web Server Disabled or Loading...</h3>');
    // Start polling or just listen to state. We simulate for this boilerplate.
  }

  void _runTermuxSetup() async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Starting Setup in Termux (check logs)...')));
    await TermuxBridge.runCommand(Commands.setup(widget.settings));
  }

  void _startAll() async {
    await TermuxBridge.runCommand(Commands.startAll(widget.settings));
    setState(() {
      _dbRunning = true;
      _phpRunning = true;
    });
    _webViewController.loadRequest(Uri.parse('http://127.0.0.1:\${widget.settings.port}/'));
  }

  void _stopAll() async {
    await TermuxBridge.runCommand(Commands.stopAll(widget.settings));
    setState(() {
      _dbRunning = false;
      _phpRunning = false;
    });
    _webViewController.loadHtmlString('<h3 style="font-family:sans-serif; text-align:center; margin-top:50px;">Web Server Stopped</h3>');
  }

  void _openUrl(String path) async {
    final url = Uri.parse('http://127.0.0.1:\${widget.settings.port}/\$path');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open \$url')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildStatusCard(),
          _buildControlsCard(),
          Expanded(
            child: Card(
              margin: EdgeInsets.all(8.0),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                   WebViewWidget(controller: _webViewController),
                   Positioned(
                     bottom: 8,
                     right: 8,
                     child: FloatingActionButton.small(
                       child: Icon(Icons.refresh),
                       onPressed: () => _webViewController.reload(),
                     ),
                   )
                ]
              )
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      margin: EdgeInsets.all(8.0),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('MariaDB: \${_dbRunning ? "ON" : "OFF"}', style: TextStyle(fontWeight: FontWeight.bold, color: _dbRunning ? Colors.green : Colors.red)),
                Text('PHP Server: \${_phpRunning ? "ON" : "OFF"}', style: TextStyle(fontWeight: FontWeight.bold, color: _phpRunning ? Colors.green : Colors.red)),
              ],
            ),
            SizedBox(height: 8),
            Text('Port: \${widget.settings.port}  |  WebRoot: \${widget.settings.docRoot.split('/').last}'),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsCard() {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 8.0),
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: Icon(Icons.build),
                  label: Text('Setup'),
                  onPressed: _runTermuxSetup,
                ),
                ElevatedButton.icon(
                  icon: Icon(Icons.play_arrow),
                  label: Text('Start All'),
                  onPressed: _startAll,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green.withOpacity(0.2)),
                ),
                ElevatedButton.icon(
                  icon: Icon(Icons.stop),
                  label: Text('Stop All'),
                  onPressed: _stopAll,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red.withOpacity(0.2)),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(child: Text('Open Site'), onPressed: () => _openUrl('')),
                TextButton(child: Text('Open phpMyAdmin'), onPressed: () => _openUrl(widget.settings.pmaFolder)),
              ],
            )
          ],
        ),
      ),
    );
  }
}
