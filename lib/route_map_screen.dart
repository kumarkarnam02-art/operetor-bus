import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;

class StaticMapScreen extends StatefulWidget {
  const StaticMapScreen({super.key});

  @override
  State<StaticMapScreen> createState() => _StaticMapScreenState();
}

class _StaticMapScreenState extends State<StaticMapScreen> {
  bool _isLoading = true;
  ui.Image? _mapImage;
  List<Map<String, dynamic>> _trafficAlerts = [];
  List<Map<String, dynamic>> _routeOptions = [];
  List<Map<String, dynamic>> _stations = [];
  int _selectedRouteIndex = 0;
  bool _showTraffic = true;
  bool _showStations = true;

  // Route coordinates (San Francisco to Oakland)
  final List<Map<String, double>> _routePoints = [
    {'lat': 37.7749, 'lng': -122.4194}, // SF
    {'lat': 37.7849, 'lng': -122.4094},
    {'lat': 37.7949, 'lng': -122.3994},
    {'lat': 37.8049, 'lng': -122.3894},
    {'lat': 37.8149, 'lng': -122.3794}, // Oakland
  ];

  final List<Map<String, double>> _altRoutePoints = [
    {'lat': 37.7749, 'lng': -122.4194},
    {'lat': 37.7649, 'lng': -122.4294},
    {'lat': 37.7549, 'lng': -122.4394},
    {'lat': 37.7449, 'lng': -122.4494},
    {'lat': 37.8149, 'lng': -122.3794},
  ];

  @override
  void initState() {
    super.initState();
    _initializeData();
    _loadMapImage();
  }

  void _initializeData() {
    // Traffic alerts
    _trafficAlerts = [
      {
        'id': '1',
        'type': 'accident',
        'title': 'Accident Ahead',
        'description': 'Multi-vehicle accident on I-80',
        'severity': 'high',
        'lat': 37.7849,
        'lng': -122.4094,
        'distance': '2.1 km',
      },
      {
        'id': '2',
        'type': 'construction',
        'title': 'Road Construction',
        'description': 'Lane closure for maintenance',
        'severity': 'medium',
        'lat': 37.8049,
        'lng': -122.3894,
        'distance': '4.5 km',
      },
      {
        'id': '3',
        'type': 'congestion',
        'title': 'Heavy Traffic',
        'description': 'Slow moving traffic ahead',
        'severity': 'low',
        'lat': 37.7949,
        'lng': -122.3994,
        'distance': '3.2 km',
      },
    ];

    // Charging stations
    _stations = [
      {
        'id': '1',
        'name': 'SuperCharge Hub',
        'type': 'fast',
        'lat': 37.7799,
        'lng': -122.4194,
        'available': 4,
        'total': 8,
        'power': '150kW',
        'distance': '1.2 km',
      },
      {
        'id': '2',
        'name': 'Green EV Station',
        'type': 'standard',
        'lat': 37.7999,
        'lng': -122.3694,
        'available': 6,
        'total': 12,
        'power': '75kW',
        'distance': '3.8 km',
      },
      {
        'id': '3',
        'name': 'EcoPower Center',
        'type': 'ultra',
        'lat': 37.8199,
        'lng': -122.3594,
        'available': 2,
        'total': 6,
        'power': '250kW',
        'distance': '5.1 km',
      },
    ];

    // Route options
    _routeOptions = [
      {
        'id': '1',
        'name': 'Fastest Route',
        'duration': '25 min',
        'distance': '12.3 km',
        'traffic': 'Light',
        'color': Colors.green,
        'selected': true,
      },
      {
        'id': '2',
        'name': 'Alternative Route',
        'duration': '32 min',
        'distance': '14.1 km',
        'traffic': 'Medium',
        'color': Colors.orange,
        'selected': false,
      },
      {
        'id': '3',
        'name': 'Scenic Route',
        'duration': '45 min',
        'distance': '18.7 km',
        'traffic': 'Clear',
        'color': Colors.blue,
        'selected': false,
      },
    ];
  }

  Future<void> _loadMapImage() async {
    try {
      // Load a static map image from assets
      final ByteData data = await rootBundle.load('assets/map_background.png');
      final bytes = data.buffer.asUint8List();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      
      setState(() {
        _mapImage = frame.image;
        _isLoading = false;
      });
    } catch (e) {
      // If no image asset, create a colored background
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Convert lat/lng to pixel coordinates (simple approximation)
  Offset _latLngToPixel(Map<String, double> point, Size size) {
    final lat = point['lat']!;
    final lng = point['lng']!;
    
    // Simple scaling for demo (San Francisco area)
    final x = ((lng + 122.5) / 0.2) * size.width;
    final y = ((38 - lat) / 0.2) * size.height;
    
    return Offset(x, y);
  }

  Widget _buildMapCanvas() {
    return CustomPaint(
      size: Size.infinite,
      painter: _MapPainter(
        mapImage: _mapImage,
        routePoints: _selectedRouteIndex == 0 ? _routePoints : _altRoutePoints,
        trafficAlerts: _showTraffic ? _trafficAlerts : [],
        stations: _showStations ? _stations : [],
        currentPosition: {'lat': 37.7749, 'lng': -122.4194},
      ),
    );
  }

  void _selectRoute(int index) {
    setState(() {
      _selectedRouteIndex = index;
      for (var i = 0; i < _routeOptions.length; i++) {
        _routeOptions[i]['selected'] = i == index;
      }
    });
  }

  Widget _buildTrafficAlertCard(Map<String, dynamic> alert) {
    Color color;
    switch (alert['severity']) {
      case 'high':
        color = Colors.red;
        break;
      case 'medium':
        color = Colors.orange;
        break;
      default:
        color = Colors.yellow;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            _getAlertIcon(alert['type']),
            color: color,
          ),
        ),
        title: Text(
          alert['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${alert['description']} • ${alert['distance']}'),
        trailing: Text(
          alert['severity'].toString().toUpperCase(),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildStationCard(Map<String, dynamic> station) {
    Color color;
    IconData icon;
    
    switch (station['type']) {
      case 'ultra':
        color = Colors.purple;
        icon = Icons.bolt;
        break;
      case 'fast':
        color = Colors.orange;
        icon = Icons.ev_station;
        break;
      default:
        color = Colors.blue;
        icon = Icons.charging_station;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          station['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${station['power']} • ${station['distance']}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${station['available']}/${station['total']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'Ports',
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getAlertIcon(String type) {
    switch (type) {
      case 'accident':
        return Icons.car_crash;
      case 'construction':
        return Icons.construction;
      case 'congestion':
        return Icons.traffic;
      default:
        return Icons.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                  color: Colors.blue[900],
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Route 42 - Downtown Express',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'San Francisco → Oakland',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                // Map Container
                Expanded(
                  flex: 2,
                  child: Container(
                    color: Colors.grey[200],
                    child: Stack(
                      children: [
                        // Map Background
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            image: _mapImage != null
                                ? DecorationImage(
                                    image: MemoryImage(
                                      Uint8List.fromList([]), // Would be actual image bytes
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _buildMapCanvas(),
                        ),

                        // Current location indicator
                        Positioned(
                          left: 20,
                          top: 100,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.green, width: 3),
                            ),
                            child: const Icon(Icons.directions_bus, color: Colors.green),
                          ),
                        ),

                        // Controls overlay
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Column(
                            children: [
                              FloatingActionButton.small(
                                heroTag: 'traffic',
                                onPressed: () {
                                  setState(() {
                                    _showTraffic = !_showTraffic;
                                  });
                                },
                                backgroundColor: Colors.white,
                                child: Icon(
                                  _showTraffic ? Icons.traffic : Icons.traffic_outlined,
                                  color: _showTraffic ? Colors.blue : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              FloatingActionButton.small(
                                heroTag: 'stations',
                                onPressed: () {
                                  setState(() {
                                    _showStations = !_showStations;
                                  });
                                },
                                backgroundColor: Colors.white,
                                child: Icon(
                                  _showStations ? Icons.ev_station : Icons.ev_station_outlined,
                                  color: _showStations ? Colors.green : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              FloatingActionButton.small(
                                heroTag: 'zoom_in',
                                onPressed: () {},
                                backgroundColor: Colors.white,
                                child: const Icon(Icons.add, color: Colors.black),
                              ),
                              const SizedBox(height: 8),
                              FloatingActionButton.small(
                                heroTag: 'zoom_out',
                                onPressed: () {},
                                backgroundColor: Colors.white,
                                child: const Icon(Icons.remove, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Route Options
                Container(
                  height: 100,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Route Options',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _routeOptions.length,
                          itemBuilder: (context, index) {
                            final route = _routeOptions[index];
                            final isSelected = route['selected'] == true;
                            
                            return GestureDetector(
                              onTap: () => _selectRoute(index),
                              child: Container(
                                width: 180,
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? route['color'].withOpacity(0.2)
                                      : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? route['color'] : Colors.grey[300]!,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                                          color: route['color'],
                                          size: 16,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          route['name'],
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: route['color'],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${route['duration']} • ${route['distance']}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      'Traffic: ${route['traffic']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Panel
                Expanded(
                  child: DefaultTabController(
                    length: 2,
                    child: Column(
                      children: [
                        Container(
                          color: Colors.white,
                          child: TabBar(
                            labelColor: Colors.blue,
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: Colors.blue,
                            tabs: const [
                              Tab(text: 'Traffic Alerts'),
                              Tab(text: 'Charging Stations'),
                            ],
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Traffic Alerts Tab
                              ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _trafficAlerts.length,
                                itemBuilder: (context, index) {
                                  return _buildTrafficAlertCard(_trafficAlerts[index]);
                                },
                              ),

                              // Charging Stations Tab
                              ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _stations.length,
                                itemBuilder: (context, index) {
                                  return _buildStationCard(_stations[index]);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// Custom painter for drawing the map
class _MapPainter extends CustomPainter {
  final ui.Image? mapImage;
  final List<Map<String, double>> routePoints;
  final List<Map<String, dynamic>> trafficAlerts;
  final List<Map<String, dynamic>> stations;
  final Map<String, double> currentPosition;

  _MapPainter({
    this.mapImage,
    required this.routePoints,
    required this.trafficAlerts,
    required this.stations,
    required this.currentPosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw map background (or color)
    if (mapImage != null) {
      canvas.drawImageRect(
        mapImage!,
        Rect.fromLTRB(0, 0, mapImage!.width.toDouble(), mapImage!.height.toDouble()),
        Rect.fromLTRB(0, 0, size.width, size.height),
        Paint(),
      );
    } else {
      // Fallback: Draw gradient background
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.blue[50]!, Colors.green[50]!],
      );
      canvas.drawRect(
        Rect.fromLTRB(0, 0, size.width, size.height),
        Paint()..shader = gradient.createShader(
          Rect.fromLTRB(0, 0, size.width, size.height),
        ),
      );
    }

    // Draw route line
    if (routePoints.length > 1) {
      final paint = Paint()
        ..color = Colors.blue
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final path = Path();
      
      for (int i = 0; i < routePoints.length; i++) {
        final point = routePoints[i];
        final offset = _latLngToPixel(point, size);
        
        if (i == 0) {
          path.moveTo(offset.dx, offset.dy);
        } else {
          path.lineTo(offset.dx, offset.dy);
        }
      }
      
      canvas.drawPath(path, paint);
    }

    // Draw traffic alert markers
    for (final alert in trafficAlerts) {
      final offset = _latLngToPixel({'lat': alert['lat'], 'lng': alert['lng']}, size);
      Color color;
      switch (alert['severity']) {
        case 'high':
          color = Colors.red;
          break;
        case 'medium':
          color = Colors.orange;
          break;
        default:
          color = Colors.yellow;
      }

      canvas.drawCircle(
        offset,
        8,
        Paint()..color = color,
      );
    }

    // Draw charging station markers
    for (final station in stations) {
      final offset = _latLngToPixel({'lat': station['lat'], 'lng': station['lng']}, size);
      Color color;
      switch (station['type']) {
        case 'ultra':
          color = Colors.purple;
          break;
        case 'fast':
          color = Colors.orange;
          break;
        default:
          color = Colors.blue;
      }

      canvas.drawCircle(
        offset,
        6,
        Paint()..color = color,
      );
    }
  }

  Offset _latLngToPixel(Map<String, double> point, Size size) {
    final lat = point['lat']!;
    final lng = point['lng']!;
    
    // Simple scaling for demo (San Francisco area)
    final x = ((lng + 122.5) / 0.2) * size.width;
    final y = ((38 - lat) / 0.2) * size.height;
    
    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}