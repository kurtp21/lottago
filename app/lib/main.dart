import 'package:flutter/material.dart';
import 'api.dart';
import 'device.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(const LottaGoApp());

class LottaGoApp extends StatelessWidget {
  const LottaGoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'LottaGo',
        theme: ThemeData(
            colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    // Pages are rebuilt on tab switch, so Recent reloads after a save.
    final pages = [const NearbyPage(), const SavePage(), const RecentPage()];
    return Scaffold(
      appBar: AppBar(title: const Text('LottaGo')),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.local_parking), label: 'Nearby'),
          NavigationDestination(icon: Icon(Icons.pin_drop), label: 'Save spot'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Recent'),
        ],
      ),
    );
  }
}

// ---------- Nearby ----------
class NearbyData {
  final Position pos;
  final List<Lot> lots;
  NearbyData(this.pos, this.lots);
}

class NearbyPage extends StatefulWidget {
  const NearbyPage({super.key});
  @override
  State<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends State<NearbyPage> {
  int _radius = 500;
  late Future<NearbyData> _data;
  final _map = MapController();
  final _sheet = DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<NearbyData> _load() async {
    final pos = await currentPosition();
    final lots = await searchLots(pos.latitude, pos.longitude, _radius);
    return NearbyData(pos, lots);
  }

  double get _zoom => switch (_radius) { 500 => 16.0, 2000 => 14.0, _ => 13.0 };

  Widget _pin(IconData icon, Color color) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
          boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
        ),
        child: Icon(icon, color: color, size: 18),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      // Map + sheet fill the whole page
      Positioned.fill(
        child: FutureBuilder<NearbyData>(
          future: _data,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(
                  child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load lots.\n${snap.error}',
                    textAlign: TextAlign.center),
              ));
            }
            final d = snap.data!;
            final me = LatLng(d.pos.latitude, d.pos.longitude);
            return Stack(children: [
              FlutterMap(
                key: ValueKey(_radius),
                mapController: _map,
                options: MapOptions(initialCenter: me, initialZoom: _zoom),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.lottago',
                  ),
                  MarkerLayer(markers: [
                    for (final l in d.lots)
                      Marker(
                        point: LatLng(l.lat, l.lon),
                        width: 30,
                        height: 30,
                        child: _pin(Icons.local_parking, Colors.indigo),
                      ),
                    Marker(
                      point: me,
                      width: 30,
                      height: 30,
                      child: _pin(Icons.person_pin_circle, Colors.red),
                    ),
                  ]),
                  const RichAttributionWidget(
                    alignment: AttributionAlignment.bottomLeft,
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              DraggableScrollableSheet(
                controller: _sheet,
                initialChildSize: 0.32,
                minChildSize: 0.12,
                maxChildSize: 0.85,
                snap: true,
                builder: (context, scroll) => Material(
                  elevation: 12,
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  child: ListView.builder(
                    controller: scroll,
                    padding: EdgeInsets.zero,
                    itemCount: d.lots.isEmpty ? 2 : d.lots.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return Column(children: [
                          const SizedBox(height: 8),
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${d.lots.length} lots nearby',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ),
                        ]);
                      }
                      if (d.lots.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No lots in this range.')),
                        );
                      }
                      final l = d.lots[i - 1];
                      return ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.local_parking),
                        ),
                        title: Text(l.name ?? 'Parking lot'),
                        subtitle: Text('${l.distanceM.round()} m away'),
                        onTap: () {
                          _map.move(LatLng(l.lat, l.lon), 17);
                          _sheet.animateTo(0.2,
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOut);
                        },
                      );
                    },
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
      // Floating radius picker
      Positioned(
        top: 12,
        left: 12,
        right: 12,
        child: Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 500, label: Text('500 m')),
                ButtonSegment(value: 2000, label: Text('2 km')),
                ButtonSegment(value: 5000, label: Text('5 km')),
              ],
              selected: {_radius},
              onSelectionChanged: (s) => setState(() {
                _radius = s.first;
                _data = _load();
              }),
            ),
          ),
        ),
      ),
    ]);
  }
}
// ---------- Save spot ----------
class SavePage extends StatefulWidget {
  const SavePage({super.key});
  @override
  State<SavePage> createState() => _SavePageState();
}

class _SavePageState extends State<SavePage> {
  String _msg = 'Tap the button when you park.';
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final pos = await currentPosition();
      await saveSpot(SavedSpot(pos.latitude, pos.longitude, DateTime.now()));
      _msg = 'Saved at ${pos.latitude.toStringAsFixed(5)}, '
          '${pos.longitude.toStringAsFixed(5)}';
    } catch (e) {
      _msg = 'Could not save: $e';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          FilledButton.icon(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.pin_drop),
            label: const Text('I parked here'),
          ),
          const SizedBox(height: 16),
          Text(_msg, textAlign: TextAlign.center),
        ]),
      );
}

// ---------- Recent ----------
class RecentPage extends StatelessWidget {
  const RecentPage({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder<List<SavedSpot>>(
        future: loadSpots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final spots = snap.data!;
          if (spots.isEmpty) {
            return const Center(child: Text('No saved spots yet.'));
          }
          return ListView(
            children: [
              for (final s in spots)
                ListTile(
                  leading: const Icon(Icons.history),
                  title: Text('${s.lat.toStringAsFixed(5)}, '
                      '${s.lon.toStringAsFixed(5)}'),
                  subtitle: Text(s.savedAt.toLocal().toString().substring(0, 16)),
                ),
            ],
          );
        },
      );
}