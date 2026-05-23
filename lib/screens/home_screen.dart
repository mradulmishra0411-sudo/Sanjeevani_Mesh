import 'package:flutter/material.dart';
import '../services/mesh_service.dart';
import '../theme/tactical_theme.dart';
import 'sos_screen.dart';
import 'chat_screen.dart';
import 'map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final MeshService _mesh = MeshService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initMesh();
  }

  Future<void> _initMesh() async {
    await _mesh.init(deviceName: _generateDeviceName());
    await _mesh.start();
    await _mesh.loadCachedMessages();

    // Start periodic SOS timer if user has activated it
    // Timer will be managed from the SOS screen
  }

  String _generateDeviceName() {
    final adjectives = ['Nova', 'Apex', 'Falcon', 'Titan', 'Phantom', 'Saber'];
    final animals = ['Bear', 'Wolf', 'Hawk', 'Fox', 'Lynx', 'Owl'];
    final rng = DateTime.now().microsecondsSinceEpoch;
    return '${adjectives[rng % adjectives.length]}-${animals[(rng ~/ 100) % animals.length]}-${rng % 100}';
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _mesh,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              children: [
                const Text('SANJEEVANI MESH'),
                Text(
                  '${_mesh.peerCount} node${_mesh.peerCount == 1 ? '' : 's'} connected',
                  style: TacticalTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              // Connection status indicator
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _mesh.isAdvertising
                        ? TacticalTheme.success
                        : TacticalTheme.textDim,
                    boxShadow: _mesh.isAdvertising
                        ? [
                            BoxShadow(
                              color: TacticalTheme.success.withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: TacticalTheme.primary,
              labelColor: TacticalTheme.textPrimary,
              unselectedLabelColor: TacticalTheme.textDim,
              tabs: const [
                Tab(icon: Icon(Icons.warning_rounded), text: 'SOS'),
                Tab(icon: Icon(Icons.chat_bubble_outline), text: 'Chat'),
                Tab(icon: Icon(Icons.map_outlined), text: 'Nodes'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: const [
              SOSScreen(),
              ChatScreen(),
              MapScreen(),
            ],
          ),
        );
      },
    );
  }
}
