// lib/ev_bus_driver_dashboard.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'route_map_screen.dart';





class EVBusDriverDashboard extends StatefulWidget {
  const EVBusDriverDashboard({super.key});

  @override
  State<EVBusDriverDashboard> createState() => _EVBusDriverDashboardState();
}

class _EVBusDriverDashboardState extends State<EVBusDriverDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _simulationTimer;
  int _currentIndex = 0;
  double _batteryLevel = 32.0;
  final bool _isCharging = false;
  final String _currentRoute = 'Route 42 - Downtown Express';
  int _passengerCount = 24;
  final int _maxCapacity = 35;
  final List<EmergencyAlert> _emergencyAlerts = [];
  final List<ChargingStation> _nearbyStations = [];
  final List<EVSystemAlert> _systemAlerts = [];
  int _notificationCount = 3;
  final int _scheduledTrips = 5;
  String? _selectedSeat;
  String? _generatedOTP;
  bool _showSeatSelection = false;
  List<String> _availableSeats = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadMockData();
    // Only start simulation if not in test mode
    if (!const bool.fromEnvironment('dart.vm.product')) {
      _startSimulation();
    }
  }

  void _loadMockData() {
    // Mock available seats
    _availableSeats = ['A1', 'A2', 'A3', 'A4', 'B1', 'B2', 'B3', 'B4', 'C1', 'C2', 'C3', 'C4'];

    // Mock nearby charging stations
    _nearbyStations.addAll([
      ChargingStation(
        name: 'SuperCharge Hub',
        distance: 2.5,
        availablePorts: 4,
        totalPorts: 8,
        powerLevel: '150kW',
        estimatedWaitTime: 15,
        costPerKwh: 0.35,
        stationType: StationType.fast,
      ),
      ChargingStation(
        name: 'Green EV Station',
        distance: 5.1,
        availablePorts: 6,
        totalPorts: 12,
        powerLevel: '75kW',
        estimatedWaitTime: 5,
        costPerKwh: 0.28,
        stationType: StationType.standard,
      ),
      ChargingStation(
        name: 'EcoPower Center',
        distance: 7.8,
        availablePorts: 2,
        totalPorts: 6,
        powerLevel: '250kW',
        estimatedWaitTime: 25,
        costPerKwh: 0.42,
        stationType: StationType.ultraFast,
      ),
    ]);

    // Mock emergency alerts
    _emergencyAlerts.addAll([
      EmergencyAlert(
        type: 'Low Battery',
        message: 'Battery below 35%. Plan charging soon.',
        severity: AlertSeverity.warning,
        time: DateTime.now().subtract(const Duration(minutes: 30)),
        acknowledged: false,
      ),
      EmergencyAlert(
        type: 'Tire Pressure',
        message: 'Right rear tire pressure low (28 psi)',
        severity: AlertSeverity.warning,
        time: DateTime.now().subtract(const Duration(hours: 2)),
        acknowledged: true,
      ),
      EmergencyAlert(
        type: 'Charging Complete',
        message: 'Vehicle fully charged at Station #4',
        severity: AlertSeverity.info,
        time: DateTime.now().subtract(const Duration(days: 1)),
        acknowledged: true,
      ),
    ]);

    // Mock system alerts
    _systemAlerts.addAll([
      EVSystemAlert(
        title: 'Battery Health',
        value: '92%',
        status: 'Good',
        icon: Icons.battery_full,
        color: Colors.green,
      ),
      EVSystemAlert(
        title: 'Motor Temp',
        value: '68°C',
        status: 'Normal',
        icon: Icons.thermostat,
        color: Colors.green,
      ),
      EVSystemAlert(
        title: 'Regen Braking',
        value: '15%',
        status: 'Active',
        icon: Icons.settings_backup_restore,
        color: Colors.blue,
      ),
      EVSystemAlert(
        title: 'Energy Efficiency',
        value: '2.1 mi/kWh',
        status: 'Good',
        icon: Icons.bolt,
        color: Colors.green,
      ),
    ]);
  }

  void _startSimulation() {
    // Simulate real-time updates
    _simulationTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        setState(() {
          _batteryLevel -= 1.5;
          if (_batteryLevel < 20 && !_emergencyAlerts.any((a) => a.type == 'Critical Battery')) {
            _emergencyAlerts.insert(0, EmergencyAlert(
              type: 'Critical Battery',
              message: 'Battery critically low! Find charging station immediately.',
              severity: AlertSeverity.critical,
              time: DateTime.now(),
              acknowledged: false,
            ));
            _notificationCount++;
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _simulationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.electric_car, color: Colors.white),
            SizedBox(width: 10),
            Text(
              'BONUS BUS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          _buildNotificationBadge(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh Data',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  // Navigate to profile
                  break;
                case 'settings':
                  // Navigate to settings
                  break;
                case 'logs':
                  // Navigate to logs
                  break;
                case 'logout':
                  _logout();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'profile', child: Text('Driver Profile')),
              const PopupMenuItem(value: 'settings', child: Text('Vehicle Settings')),
              const PopupMenuItem(value: 'logs', child: Text('Trip Logs')),
              const PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Container(
            color: Colors.blue[800],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 5,
                  children: [
                    _buildStatusChip('ONLINE', Colors.green),
                    _buildStatusChip(_currentRoute, Colors.orange),
                    _buildStatusChip('SHIFT: 07:00-15:00', Colors.purple),
                  ],
                ),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: _passengerCount / _maxCapacity,
                  backgroundColor: Colors.blue[700],
                  color: Colors.white,
                  minHeight: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Dashboard Tab
          RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome & Quick Actions
                  _buildWelcomeSection(),
                  const SizedBox(height: 20),

                  // Battery & Charging Status
                  _buildBatteryChargingSection(),
                  const SizedBox(height: 20),

                  // Nearby Charging Stations
                  _buildNearbyChargingStations(),
                  const SizedBox(height: 20),

                  // Emergency Alerts
                  _buildEmergencyAlertsSection(),
                  const SizedBox(height: 20),

                  // EV System Status
                  _buildEVSystemStatus(),
                  const SizedBox(height: 20),

                  // Passenger & Route Info
                  _buildPassengerRouteSection(),
                  const SizedBox(height: 20),

                  // Trip Statistics
                  _buildTripStatistics(),
                  const SizedBox(height: 20),

                  // Quick Actions Grid
                  _buildQuickActionsGrid(),
                ],
              ),
            ),
          ),
          // Route/Map Tab
          StaticMapScreen (),
          // Charging Tab
          _buildChargingTab(),
          // Documents Tab
          _buildDocumentsTab(),
          // Maintenance Tab
          _buildMaintenanceTab(),
          // Settings Tab
          _buildSettingsTab(),
        ],
      ),
      floatingActionButton: _buildMainFAB(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildNotificationBadge() {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: _showNotifications,
        ),
        if (_notificationCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                _notificationCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue[800]!,
            Colors.blue[600]!,
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: const Icon(
              Icons.person,
              size: 35,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome Back, Driver Johnson',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Bus ID: EVB-2024-007 | Vehicle: Tesla eBus Pro',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildQuickInfo('Next Trip', '08:30 AM'),
                    const SizedBox(width: 20),
                    _buildQuickInfo('Today\'s Distance', '142 km'),
                    const SizedBox(width: 20),
                    _buildQuickInfo('Earnings', '\$287'),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildQuickInfo('Scheduled Trips', _scheduledTrips.toString()),
                    const SizedBox(width: 20),
                    _buildQuickInfo('Completed Today', '3'),
                    const SizedBox(width: 20),
                    _buildQuickInfo('Remaining', (_scheduledTrips - 3).toString()),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildBatteryChargingSection() {
    final estimatedTimeToCharge = _calculateChargeTime();
    final estimatedRange = _batteryLevel * 3; // 3km per 1% battery

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'BATTERY & CHARGING',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  Icon(
                    _isCharging ? Icons.bolt : Icons.battery_alert,
                    color: _getBatteryColor(_batteryLevel),
                    size: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _isCharging ? 'CHARGING' : 'DRIVING',
                    style: TextStyle(
                      color: _getBatteryColor(_batteryLevel),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Battery Gauge
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: _batteryLevel / 100,
                  strokeWidth: 12,
                  backgroundColor: Colors.grey[200],
                  color: _getBatteryColor(_batteryLevel),
                ),
              ),
              Column(
                children: [
                  Text(
                    '${_batteryLevel.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${(_batteryLevel * 3).toStringAsFixed(0)} km range',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Charge Time Estimation
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue[100]!),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, color: Colors.blue[800]),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Time to Full Charge',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '~ ${estimatedTimeToCharge.inHours}h ${estimatedTimeToCharge.inMinutes.remainder(60)}m at 150kW',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _findChargingStations,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  ),
                  child: const Text('FIND STATION'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Battery Health Metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBatteryMetric('Cycles', '1,243', Icons.repeat),
              _buildBatteryMetric('Health', '92%', Icons.health_and_safety),
              _buildBatteryMetric('Temp', '28°C', Icons.thermostat),
              _buildBatteryMetric('Voltage', '400V', Icons.bolt),
            ],
          ),
        ],
      ),
    );
  }

  Duration _calculateChargeTime() {
    final remainingPercent = 100 - _batteryLevel;
    // Assuming 150kW charger, 500kWh battery
    final hours = (remainingPercent * 5) / 100; // Simplified calculation
    return Duration(minutes: (hours * 60).toInt());
  }

  Widget _buildBatteryMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.blue[800], size: 20),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildNearbyChargingStations() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'NEARBY CHARGING STATIONS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton(
                onPressed: _viewAllStations,
                child: const Row(
                  children: [
                    Text('VIEW MAP'),
                    SizedBox(width: 5),
                    Icon(Icons.map, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          ..._nearbyStations.map((station) => _buildStationCard(station)),
        ],
      ),
    );
  }

  Widget _buildStationCard(ChargingStation station) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getStationColor(station.stationType),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.ev_station,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      station.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStationColor(station.stationType).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        station.stationType.name.toUpperCase(),
                        style: TextStyle(
                          color: _getStationColor(station.stationType),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 5),
                    Text(
                      '${station.distance} km',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(width: 15),
                    Icon(Icons.bolt, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 5),
                    Text(
                      station.powerLevel,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStationInfo('Ports', '${station.availablePorts}/${station.totalPorts}'),
                    _buildStationInfo('Wait Time', '${station.estimatedWaitTime} min'),
                    _buildStationInfo('Cost', '\$${station.costPerKwh}/kWh'),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.navigation, color: Colors.blue[800]),
            onPressed: () => _navigateToStation(station),
          ),
        ],
      ),
    );
  }

  Color _getStationColor(StationType type) {
    switch (type) {
      case StationType.ultraFast:
        return Colors.purple;
      case StationType.fast:
        return Colors.orange;
      case StationType.standard:
        return Colors.blue;
    }
  }

  Widget _buildStationInfo(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildEmergencyAlertsSection() {
    final unreadAlerts = _emergencyAlerts.where((a) => !a.acknowledged).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'EMERGENCY ALERTS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Badge(
                label: Text(unreadAlerts.length.toString()),
                backgroundColor: Colors.red,
                child: IconButton(
                  icon: const Icon(Icons.warning),
                  onPressed: _viewAllAlerts,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          if (unreadAlerts.isNotEmpty)
            ...unreadAlerts.take(2).map((alert) => _buildAlertCard(alert)),
          if (unreadAlerts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 40),
                    SizedBox(height: 10),
                    Text(
                      'All Systems Normal',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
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

  Widget _buildAlertCard(EmergencyAlert alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _getAlertColor(alert.severity).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _getAlertColor(alert.severity)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getAlertColor(alert.severity),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getAlertIcon(alert.severity),
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      alert.type,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getAlertColor(alert.severity),
                      ),
                    ),
                    Text(
                      _formatTime(alert.time),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  alert.message,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          if (!alert.acknowledged)
            IconButton(
              icon: const Icon(Icons.check, size: 18),
              onPressed: () => _acknowledgeAlert(alert),
              tooltip: 'Acknowledge',
            ),
        ],
      ),
    );
  }

  Color _getAlertColor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return Colors.red;
      case AlertSeverity.warning:
        return Colors.orange;
      case AlertSeverity.info:
        return Colors.blue;
    }
  }

  IconData _getAlertIcon(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return Icons.error;
      case AlertSeverity.warning:
        return Icons.warning;
      case AlertSeverity.info:
        return Icons.info;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return DateFormat('MMM d').format(time);
    }
  }

  Widget _buildEVSystemStatus() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EV SYSTEM STATUS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _systemAlerts.map((alert) => _buildSystemStatusCard(alert)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemStatusCard(EVSystemAlert alert) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: alert.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: alert.color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(alert.icon, color: alert.color, size: 24),
          const SizedBox(height: 8),
          Text(
            alert.value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            alert.title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            alert.status,
            style: TextStyle(
              fontSize: 10,
              color: alert.color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerRouteSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PASSENGER & ROUTE INFO',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      value: _passengerCount / _maxCapacity,
                      strokeWidth: 10,
                      backgroundColor: Colors.grey[200],
                      color: _passengerCount > _maxCapacity * 0.8 ? Colors.orange : Colors.green,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$_passengerCount/$_maxCapacity',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Passengers'),
                  ],
                ),
              ),
              const SizedBox(width: 30),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRouteInfo('Next Stop', 'Central Station', Icons.location_on),
                    _buildRouteInfo('Arrival', '08:45 AM', Icons.access_time),
                    _buildRouteInfo('Distance', '5.2 km', Icons.directions),
                    _buildRouteInfo('Traffic', 'Light', Icons.traffic),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteInfo(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blue[800]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTripStatistics() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TRIP STATISTICS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Today\'s Distance', '142 km', Icons.directions),
              _buildStatItem('Energy Used', '85 kWh', Icons.bolt),
              _buildStatItem('Avg Efficiency', '2.1 mi/kWh', Icons.trending_up),
              _buildStatItem('CO2 Saved', '24 kg', Icons.eco),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.green, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQuickActionsGrid() {
    final actions = [
      QuickAction('Start Trip', Icons.play_arrow, Colors.green, _startTrip),
      QuickAction('Passenger Onboarding', Icons.person_add, Colors.teal, _showPassengerOnboarding),
      QuickAction('Charging', Icons.ev_station, Colors.blue, _showChargingOptions),
      QuickAction('Navigation', Icons.navigation, Colors.purple, _startNavigation),
      QuickAction('Maintenance', Icons.build, Colors.orange, _showMaintenance),
      QuickAction('Reports', Icons.assessment, Colors.indigo, _showReports),
      QuickAction('Emergency', Icons.sos, Colors.red, _showEmergencyOptions),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'QUICK ACTIONS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 0.9,
            children: actions.map((action) => _buildQuickActionButton(action)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(QuickAction action) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: action.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: action.color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(action.icon, color: action.color, size: 28),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: TextStyle(
                color: action.color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  

  Widget _buildMainFAB() {
    return FloatingActionButton.extended(
      onPressed: _startTrip,
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.play_arrow),
      label: const Text('START TRIP'),
      elevation: 4,
      heroTag: 'main_fab',
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue[800],
        unselectedItemColor: Colors.grey[600],
        selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.route),
            label: 'Route',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.ev_station),
            label: 'Charging',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Documents',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: 'Maintenance',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBatteryColor(double level) {
    if (level > 50) return Colors.green;
    if (level > 20) return Colors.orange;
    return Colors.red;
  }

  // Action Methods
  Future<void> _refreshData() async {
    setState(() {
      _batteryLevel += 0.5; // Simulate refresh
    });
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: _emergencyAlerts.length,
                  itemBuilder: (context, index) {
                    final alert = _emergencyAlerts[index];
                    return ListTile(
                      leading: Icon(_getAlertIcon(alert.severity), color: _getAlertColor(alert.severity)),
                      title: Text(alert.type),
                      subtitle: Text(alert.message),
                      trailing: Text(_formatTime(alert.time)),
                      onTap: () => _acknowledgeAlert(alert),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _findChargingStations() {
    // Show charging stations dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Find Charging Stations'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              ..._nearbyStations.map((station) => ListTile(
                    leading: Icon(Icons.ev_station, color: _getStationColor(station.stationType)),
                    title: Text(station.name),
                    subtitle: Text('${station.distance} km • ${station.powerLevel} • ${station.estimatedWaitTime} min wait'),
                    trailing: IconButton(
                      icon: const Icon(Icons.navigation),
                      onPressed: () => _navigateToStation(station),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _viewAllStations() {
    // Navigate to stations map
  }

  void _navigateToStation(ChargingStation station) {
    // Open navigation to station
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Navigate to ${station.name}'),
        content: Text('Open navigation app to guide you to the station?\n\n'
            'Distance: ${station.distance} km\n'
            'Estimated travel time: ${(station.distance * 2).toInt()} minutes'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Open navigation
            },
            child: const Text('NAVIGATE'),
          ),
        ],
      ),
    );
  }

  void _viewAllAlerts() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('All Alerts'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _emergencyAlerts.length,
            itemBuilder: (context, index) {
              final alert = _emergencyAlerts[index];
              return Card(
                child: ListTile(
                  leading: Icon(_getAlertIcon(alert.severity), color: _getAlertColor(alert.severity)),
                  title: Text(alert.type),
                  subtitle: Text(alert.message),
                  trailing: Text(_formatTime(alert.time)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _acknowledgeAlert(EmergencyAlert alert) {
    setState(() {
      alert.acknowledged = true;
      _notificationCount = _emergencyAlerts.where((a) => !a.acknowledged).length;
    });
  }

  void _startTrip() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start New Trip'),
        content: const Text('Begin trip on Route 42 - Downtown Express?\n\n'
            'Next stop: Central Station\n'
            'Estimated arrival: 08:45 AM'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Start trip logic
            },
            child: const Text('START TRIP'),
          ),
        ],
      ),
    );
  }

  void _showChargingOptions() {
    // Show charging options
  }

  void _startNavigation() {
    DefaultTabController.of(context).animateTo(1); // Switch to Route/Map tab
  }

  void _showMaintenance() {
    // Show maintenance options
  }

  void _showReports() {
    // Show reports
  }

  void _showEmergencyOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.warning, color: Colors.red),
              title: const Text('Emergency Stop'),
              onTap: () {
                Navigator.pop(context);
                // Emergency stop
              },
            ),
            ListTile(
              leading: const Icon(Icons.sos, color: Colors.red),
              title: const Text('SOS Emergency'),
              onTap: () {
                Navigator.pop(context);
                // SOS
              },
            ),
            ListTile(
              leading: const Icon(Icons.medical_services, color: Colors.red),
              title: const Text('Medical Emergency'),
              onTap: () {
                Navigator.pop(context);
                // Medical emergency
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPassengerOnboarding() {
    setState(() {
      _showSeatSelection = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Passenger Onboarding'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select a seat for the passenger:'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableSeats.map((seat) {
                  final isSelected = _selectedSeat == seat;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedSeat = seat;
                      });
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.grey[300]!,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          seat,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_selectedSeat != null) ...[
                const SizedBox(height: 16),
                Text('Selected Seat: $_selectedSeat'),
                const SizedBox(height: 8),
                if (_generatedOTP != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'OTP Generated',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _generatedOTP!,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Share this OTP with the passenger',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedSeat = null;
                  _generatedOTP = null;
                  _showSeatSelection = false;
                });
                Navigator.pop(context);
              },
              child: const Text('CANCEL'),
            ),
            if (_selectedSeat != null && _generatedOTP == null)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _generatedOTP = _generateOTP();
                  });
                },
                child: const Text('GENERATE OTP'),
              ),
            if (_generatedOTP != null)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedSeat = null;
                    _generatedOTP = null;
                    _showSeatSelection = false;
                    _passengerCount++;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Passenger onboarded successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Text('CONFIRM'),
              ),
          ],
        ),
      ),
    );
  }

  String _generateOTP() {
    // Generate a 6-digit OTP
    final random = DateTime.now().millisecondsSinceEpoch % 1000000;
    return random.toString().padLeft(6, '0');
  }

  Widget _buildChargingTab() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CHARGING MANAGEMENT',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            _buildNearbyChargingStations(),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CHARGING HISTORY',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildChargingHistoryItem('Station #4 - SuperCharge', '2 hours ago', '85 kWh', '\$42.50'),
                  _buildChargingHistoryItem('Station #12 - Green EV', 'Yesterday', '92 kWh', '\$36.80'),
                  _buildChargingHistoryItem('Station #7 - EcoPower', '2 days ago', '78 kWh', '\$46.80'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChargingHistoryItem(String station, String time, String energy, String cost) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                energy,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                cost,
                style: TextStyle(
                  color: Colors.green[600],
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'VEHICLE SETTINGS',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSettingItem('Battery Management', 'Auto charging optimization', Icons.battery_full, true),
                const Divider(),
                _buildSettingItem('Navigation', 'Real-time traffic updates', Icons.navigation, true),
                const Divider(),
                _buildSettingItem('Alerts', 'Emergency notifications', Icons.notifications, true),
                const Divider(),
                _buildSettingItem('Data Sharing', 'Anonymous usage statistics', Icons.share, false),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DRIVER PROFILE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                const ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text('Driver Johnson'),
                  subtitle: Text('ID: EVB-2024-007'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.directions_bus),
                  title: const Text('Vehicle'),
                  subtitle: const Text('Tesla eBus Pro'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Shift Schedule'),
                  subtitle: const Text('07:00 - 15:00 (Mon-Fri)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BUS & DRIVER DOCUMENTS',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),

          // Bus Documents Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BUS DOCUMENTS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                _buildDocumentItem('Vehicle Registration', 'Valid until Dec 2025', Icons.directions_bus, Colors.blue),
                _buildDocumentItem('Insurance Certificate', 'Valid until Jun 2025', Icons.security, Colors.green),
                _buildDocumentItem('Safety Inspection', 'Valid until Mar 2025', Icons.check_circle, Colors.orange),
                _buildDocumentItem('Emission Certificate', 'Valid until Sep 2025', Icons.eco, Colors.teal),
                _buildDocumentItem('Maintenance Records', 'Last updated: 2 weeks ago', Icons.build, Colors.purple),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Driver Documents Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DRIVER DOCUMENTS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                _buildDocumentItem('Driver License', 'Valid until Aug 2026', Icons.badge, Colors.blue),
                _buildDocumentItem('Medical Certificate', 'Valid until Jan 2025', Icons.medical_services, Colors.green),
                _buildDocumentItem('Training Records', 'Last updated: 3 months ago', Icons.school, Colors.orange),
                _buildDocumentItem('Background Check', 'Valid until Dec 2025', Icons.verified_user, Colors.teal),
                _buildDocumentItem('ID Card', 'Valid until Aug 2026', Icons.credit_card, Colors.purple),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Document Actions
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DOCUMENT ACTIONS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _uploadDocument,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Upload Document'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _requestRenewal,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Request Renewal'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[800],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _contactSupport,
                    icon: const Icon(Icons.support_agent),
                    label: const Text('Contact Support'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[800],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(String title, String subtitle, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.visibility),
            onPressed: () => _viewDocument(title),
            tooltip: 'View Document',
          ),
        ],
      ),
    );
  }

  void _viewDocument(String documentTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('View $documentTitle'),
        content: const Text('Document viewer functionality would be implemented here.\n\n'
            'This would typically open a PDF viewer or image viewer to display the document.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  void _uploadDocument() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload Document'),
        content: const Text('Document upload functionality would be implemented here.\n\n'
            'This would typically open a file picker to select and upload documents.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Document uploaded successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('UPLOAD'),
          ),
        ],
      ),
    );
  }

  void _requestRenewal() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Document Renewal'),
        content: const Text('Document renewal request functionality would be implemented here.\n\n'
            'This would submit a renewal request for expiring documents.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Renewal request submitted successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('SUBMIT REQUEST'),
          ),
        ],
      ),
    );
  }

  void _contactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text('Support contact functionality would be implemented here.\n\n'
            'This would typically open a support chat, email, or phone call.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support request sent successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('SEND MESSAGE'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(String title, String subtitle, IconData icon, bool value) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      secondary: Icon(icon, color: Colors.blue),
      value: value,
      onChanged: (bool newValue) {
        // Handle setting change
      },
    );
  }

  Widget _buildMaintenanceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MAINTENANCE MANAGEMENT',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MAINTENANCE SCHEDULE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                _buildMaintenanceItem('Oil Change', 'Due in 500 km', Icons.oil_barrel, Colors.orange),
                _buildMaintenanceItem('Tire Rotation', 'Due in 2,000 km', Icons.tire_repair, Colors.blue),
                _buildMaintenanceItem('Brake Inspection', 'Due in 1,500 km', Icons.settings, Colors.red),
                _buildMaintenanceItem('Battery Check', 'Due in 3 months', Icons.battery_full, Colors.green),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MAINTENANCE HISTORY',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                _buildMaintenanceHistoryItem('Oil Change', '2 weeks ago', 'Completed'),
                _buildMaintenanceHistoryItem('Brake Pads', '1 month ago', 'Completed'),
                _buildMaintenanceHistoryItem('Air Filter', '2 months ago', 'Completed'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MAINTENANCE ACTIONS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _scheduleMaintenance,
                    icon: const Icon(Icons.schedule),
                    label: const Text('Schedule Maintenance'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _reportIssue,
                    icon: const Icon(Icons.report_problem),
                    label: const Text('Report Issue'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[800],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceItem(String title, String subtitle, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaintenanceHistoryItem(String title, String time, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green[100],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: Colors.green[800],
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _scheduleMaintenance() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule Maintenance'),
        content: const Text('Maintenance scheduling functionality would be implemented here.\n\n'
            'This would allow scheduling maintenance appointments.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Maintenance scheduled successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('SCHEDULE'),
          ),
        ],
      ),
    );
  }

  void _reportIssue() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Issue'),
        content: const Text('Issue reporting functionality would be implemented here.\n\n'
            'This would allow reporting maintenance issues.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Issue reported successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('REPORT'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    // Navigate back to login screen
    Navigator.pushReplacementNamed(context, '/login');
  }
}

// Data Models
enum StationType { ultraFast, fast, standard }

class ChargingStation {
  final String name;
  final double distance;
  final int availablePorts;
  final int totalPorts;
  final String powerLevel;
  final int estimatedWaitTime;
  final double costPerKwh;
  final StationType stationType;

  ChargingStation({
    required this.name,
    required this.distance,
    required this.availablePorts,
    required this.totalPorts,
    required this.powerLevel,
    required this.estimatedWaitTime,
    required this.costPerKwh,
    required this.stationType,
  });
}

enum AlertSeverity { critical, warning, info }

class EmergencyAlert {
  final String type;
  final String message;
  final AlertSeverity severity;
  final DateTime time;
  bool acknowledged;

  EmergencyAlert({
    required this.type,
    required this.message,
    required this.severity,
    required this.time,
    required this.acknowledged,
  });
}

class EVSystemAlert {
  final String title;
  final String value;
  final String status;
  final IconData icon;
  final Color color;

  EVSystemAlert({
    required this.title,
    required this.value,
    required this.status,
    required this.icon,
    required this.color,
  });
}

class QuickAction {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  QuickAction(this.label, this.icon, this.color, this.onTap);
}
