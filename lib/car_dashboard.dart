// lib/car_driver_dashboard.dart
import 'package:flutter/material.dart';
import 'dart:math';



class CarDriverDashboard extends StatefulWidget {
  const CarDriverDashboard({super.key});

  @override
  State<CarDriverDashboard> createState() => _CarDriverDashboardState();
}

class _CarDriverDashboardState extends State<CarDriverDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;
  double _batteryLevel = 78.0;
  bool _isCharging = false;
  bool _isOnline = true;
  String _carModel = 'Tesla Model 3 Performance';
  String _licensePlate = 'EV-2024-M3P';
  int _passengerCount = 3;
  int _totalTrips = 142;
  double _rating = 4.8;
  List<ChargingStation> _nearbyStations = [];
  List<Trip> _upcomingTrips = [];
  List<Document> _documents = [];
  List<NotificationItem> _notifications = [];
  CarStatus _carStatus = CarStatus();
  DriverInfo _driverInfo = DriverInfo();
  int _notificationCount = 3;
  TrafficCondition _trafficCondition = TrafficCondition();
  String? _generatedOtp;
   int get _range => (_batteryLevel * 5.2).toInt();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeData();
    _startSimulation();
  }

  void _initializeData() {
    // Driver Information
    _driverInfo = DriverInfo(
      name: 'Michael Chen',
      driverId: 'DRV-7842',
      phoneNumber: '+1 (555) 123-4567',
      email: 'michael.chen@evfleet.com',
      address: '1234 EV Street, San Francisco, CA',
      licenseNumber: 'D123456789',
      licenseExpiry: DateTime.now().add(const Duration(days: 180)),
      rating: 4.8,
      totalTrips: 142,
      totalEarnings: 4520.75,
      memberSince: DateTime(2023, 1, 15),
      profileImageUrl: '',
    );

    // Car Status
    _carStatus = CarStatus(
      batteryHealth: 92,
      tirePressure: 34,
      brakeHealth: 88,
      motorTemp: 65,
      interiorTemp: 22,
      exteriorTemp: 28,
      odometer: 15680,
      nextService: 2000,
      lastService: DateTime.now().subtract(const Duration(days: 30)),
    );

    // Traffic Conditions
    _trafficCondition = TrafficCondition(
      route: 'Downtown → Tech Park',
      currentSpeed: 65,
      averageSpeed: 58,
      trafficLevel: 'Medium',
      delay: 12,
      accidents: 1,
      constructions: 2,
      weather: 'Sunny',
      temperature: 28,
    );

    // Nearby Charging Stations
    _nearbyStations = [
      ChargingStation(
        name: 'SuperCharge Ultra',
        distance: 2.4,
        availablePorts: 3,
        totalPorts: 8,
        powerLevel: '250kW',
        estimatedWaitTime: 5,
        costPerKwh: 0.42,
        timeToReach: 8,
        chargeTimeToFull: 35,
        stationType: StationType.ultraFast,
        address: '123 Tech Park Road',
        rating: 4.7,
      ),
      ChargingStation(
        name: 'GreenPower Hub',
        distance: 5.1,
        availablePorts: 6,
        totalPorts: 10,
        powerLevel: '150kW',
        estimatedWaitTime: 0,
        costPerKwh: 0.38,
        timeToReach: 12,
        chargeTimeToFull: 50,
        stationType: StationType.fast,
        address: '456 Innovation Drive',
        rating: 4.5,
      ),
      ChargingStation(
        name: 'EcoCharge Point',
        distance: 8.2,
        availablePorts: 12,
        totalPorts: 20,
        powerLevel: '75kW',
        estimatedWaitTime: 0,
        costPerKwh: 0.32,
        timeToReach: 18,
        chargeTimeToFull: 75,
        stationType: StationType.standard,
        address: '789 Green Avenue',
        rating: 4.3,
      ),
    ];

    // Upcoming Trips
    _upcomingTrips = [
      Trip(
        id: 'TRP-001',
        passengerName: 'Sarah Johnson',
        passengerPhone: '+1 (555) 987-6543',
        pickupLocation: 'Downtown Office Tower',
        dropoffLocation: 'International Airport',
        pickupTime: DateTime.now().add(const Duration(hours: 2)),
        distance: 42.5,
        estimatedFare: 68.75,
        status: 'Scheduled',
        passengerCount: 2,
        specialRequests: 'Extra luggage',
      ),
      Trip(
        id: 'TRP-002',
        passengerName: 'Robert Wilson',
        passengerPhone: '+1 (555) 456-7890',
        pickupLocation: 'Tech Park Campus',
        dropoffLocation: 'Central Station',
        pickupTime: DateTime.now().add(const Duration(hours: 4)),
        distance: 28.3,
        estimatedFare: 45.50,
        status: 'Confirmed',
        passengerCount: 1,
        specialRequests: 'Quiet ride preferred',
      ),
      Trip(
        id: 'TRP-003',
        passengerName: 'Lisa Martinez',
        passengerPhone: '+1 (555) 234-5678',
        pickupLocation: 'University Campus',
        dropoffLocation: 'Shopping Mall',
        pickupTime: DateTime.now().add(const Duration(days: 1)),
        distance: 15.7,
        estimatedFare: 25.25,
        status: 'Pending',
        passengerCount: 3,
        specialRequests: 'Wheelchair accessible',
      ),
    ];

    // Documents
    _documents = [
      Document(
        type: 'Driver License',
        number: 'D123456789',
        expiryDate: DateTime.now().add(const Duration(days: 180)),
        status: 'Valid',
        icon: Icons.card_membership,
        color: Colors.blue,
      ),
      Document(
        type: 'Vehicle Registration',
        number: 'REG-2024-EV001',
        expiryDate: DateTime.now().add(const Duration(days: 365)),
        status: 'Valid',
        icon: Icons.description,
        color: Colors.green,
      ),
      Document(
        type: 'Insurance',
        number: 'INS-789456123',
        expiryDate: DateTime.now().add(const Duration(days: 90)),
        status: 'Expiring Soon',
        icon: Icons.security,
        color: Colors.orange,
      ),
      Document(
        type: 'Vehicle Permit',
        number: 'PER-2024-001',
        expiryDate: DateTime.now().add(const Duration(days: 730)),
        status: 'Valid',
        icon: Icons.verified,
        color: Colors.purple,
      ),
    ];

    // Notifications
    _notifications = [
      NotificationItem(
        id: '1',
        title: 'New Trip Request',
        message: 'Sarah Johnson requested a ride to Airport',
        time: DateTime.now().subtract(const Duration(minutes: 15)),
        type: 'trip',
        read: false,
      ),
      NotificationItem(
        id: '2',
        title: 'Charging Complete',
        message: 'Your vehicle is fully charged at SuperCharge Ultra',
        time: DateTime.now().subtract(const Duration(hours: 2)),
        type: 'charging',
        read: false,
      ),
      NotificationItem(
        id: '3',
        title: 'Payment Received',
        message: '\$42.50 received for trip TRP-042',
        time: DateTime.now().subtract(const Duration(days: 1)),
        type: 'payment',
        read: true,
      ),
      NotificationItem(
        id: '4',
        title: 'Maintenance Reminder',
        message: 'Next service due in 500 km',
        time: DateTime.now().subtract(const Duration(days: 2)),
        type: 'maintenance',
        read: true,
      ),
    ];
  }

  void _startSimulation() {
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        setState(() {
          // Simulate battery drain
          if (!_isCharging) {
            _batteryLevel = max(0, _batteryLevel - 0.5);
          }
          
          // Update traffic conditions
          _trafficCondition = TrafficCondition(
            route: _trafficCondition.route,
            currentSpeed: _trafficCondition.currentSpeed + Random().nextInt(10) - 5,
            averageSpeed: _trafficCondition.averageSpeed,
            trafficLevel: _trafficCondition.trafficLevel,
            delay: max(0, _trafficCondition.delay + Random().nextInt(5) - 2),
            accidents: _trafficCondition.accidents,
            constructions: _trafficCondition.constructions,
            weather: _trafficCondition.weather,
            temperature: _trafficCondition.temperature,
          );
        });
        _startSimulation();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
              'EV CAR DRIVER',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          _buildNotificationBadge(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh',
          ),
          PopupMenuButton<String>(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'profile', child: Text('My Profile')),
              const PopupMenuItem(value: 'earnings', child: Text('Earnings')),
              const PopupMenuItem(value: 'support', child: Text('Support')),
              const PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            color: Colors.blue[700],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildStatusChip(
                  _isOnline ? 'ONLINE' : 'OFFLINE',
                  _isOnline ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 10),
                _buildStatusChip(_carModel, Colors.orange),
                const SizedBox(width: 10),
                _buildStatusChip('Rating: $_rating', Colors.yellow),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardTab();
      case 1:
        return _buildTripsTab();
      case 2:
        return _buildChargingTab();
      case 3:
        return _buildProfileTab();
      default:
        return _buildDashboardTab();
    }
  }

  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver & Car Info
          _buildDriverCarInfo(),
          const SizedBox(height: 20),

          // Battery & Charging Status
          _buildBatteryStatus(),
          const SizedBox(height: 20),

          // Car Status
          _buildCarStatus(),
          const SizedBox(height: 20),

          // Current Trip & Passengers
          _buildCurrentTrip(),
          const SizedBox(height: 20),

          // Traffic Conditions
          _buildTrafficConditions(),
          const SizedBox(height: 20),

          // Quick Actions
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildTripsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Upcoming Trips',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ),
              Chip(
                label: Text('$_totalTrips trips'),
                backgroundColor: Colors.blue[100],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _upcomingTrips.length,
            itemBuilder: (context, index) {
              return _buildTripCard(_upcomingTrips[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChargingTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Nearby Charging Stations',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.map),
                onPressed: _showChargingMap,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _nearbyStations.length,
            itemBuilder: (context, index) {
              return _buildChargingStationCard(_nearbyStations[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile Header
          _buildProfileHeader(),
          const SizedBox(height: 20),

          // Documents
          _buildDocumentsSection(),
          const SizedBox(height: 20),

          // Statistics
          _buildStatistics(),
          const SizedBox(height: 20),

          // Settings
          _buildSettings(),
        ],
      ),
    );
  }

  Widget _buildDriverCarInfo() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    Text(
                      _driverInfo.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${_driverInfo.driverId}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isOnline,
                onChanged: (value) {
                  setState(() {
                    _isOnline = value;
                  });
                },
                activeColor: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Divider(color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Vehicle', _carModel, Icons.electric_car),
              _buildInfoItem('License', _licensePlate, Icons.confirmation_number),
              _buildInfoItem('Trips', '$_totalTrips', Icons.directions_car),
              _buildInfoItem('Rating', '$_rating', Icons.star),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Colors.white),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildBatteryStatus() {
    final chargeTime = _calculateChargeTime();
    final formattedTime = '${chargeTime.inHours}h ${chargeTime.inMinutes.remainder(60)}m';
    final range = (_batteryLevel * 5.2).toInt();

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
            'BATTERY STATUS',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_batteryLevel.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$_range km range',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Chip(
                    label: Text(
                      _isCharging ? 'CHARGING' : 'DRIVING',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                    backgroundColor: _isCharging ? Colors.green : Colors.blue,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '~$formattedTime',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const Text(
                    'to full',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: _batteryLevel / 100,
            backgroundColor: Colors.grey[200],
            color: _getBatteryColor(_batteryLevel),
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBatteryInfo('Health', '${_carStatus.batteryHealth}%', Icons.health_and_safety),
              _buildBatteryInfo('Efficiency', '5.8 km/kWh', Icons.bolt),
              _buildBatteryInfo('Cost', '\$${(_batteryLevel * 0.05).toStringAsFixed(2)}', Icons.attach_money),
              _buildBatteryInfo('Last Charge', '2h ago', Icons.access_time),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBatteryInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 16, color: Colors.blue[800]),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildCarStatus() {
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
            'CAR STATUS',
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
            childAspectRatio: 1.2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _buildCarStatusItem('Tires', '${_carStatus.tirePressure} PSI', Icons.settings, Colors.green),
              _buildCarStatusItem('Brakes', '${_carStatus.brakeHealth}%', Icons.settings_backup_restore, Colors.green),
              _buildCarStatusItem('Motor', '${_carStatus.motorTemp}°C', Icons.engineering, Colors.blue),
              _buildCarStatusItem('Odometer', '${_carStatus.odometer} km', Icons.speed, Colors.purple),
              _buildCarStatusItem('Service', '${_carStatus.nextService} km', Icons.build, Colors.orange),
              _buildCarStatusItem('Climate', '${_carStatus.interiorTemp}°C', Icons.thermostat, Colors.teal),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCarStatusItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTrip() {
    if (_upcomingTrips.isEmpty) return const SizedBox();

    final nextTrip = _upcomingTrips[0];
    final timeDifference = nextTrip.pickupTime.difference(DateTime.now());
    final hours = timeDifference.inHours;
    final minutes = timeDifference.inMinutes.remainder(60);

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
                'NEXT TRIP',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Chip(
                label: Text(
                  '$_passengerCount passengers',
                  style: const TextStyle(fontSize: 10),
                ),
                backgroundColor: Colors.blue[100],
              ),
            ],
          ),
          const SizedBox(height: 15),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: Colors.blue[100],
              child: const Icon(Icons.person, color: Colors.blue),
            ),
            title: Text(
              nextTrip.passengerName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(nextTrip.passengerPhone),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${hours}h ${minutes}m',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const Text(
                  'to pickup',
                  style: TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pickup: ${nextTrip.pickupLocation}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.flag, size: 16, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Dropoff: ${nextTrip.dropoffLocation}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Distance: ${nextTrip.distance} km',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Fare: \$${nextTrip.estimatedFare.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _generateOtpForPassenger(nextTrip),
                  icon: const Icon(Icons.lock, size: 16),
                  label: const Text('GENERATE OTP'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _viewTripDetails(nextTrip),
                  icon: const Icon(Icons.info, size: 16),
                  label: const Text('DETAILS'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrafficConditions() {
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
            'TRAFFIC CONDITIONS',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _trafficCondition.route,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_trafficCondition.currentSpeed} km/h • ${_trafficCondition.trafficLevel} traffic',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  '${_trafficCondition.delay} min delay',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
                backgroundColor: _trafficCondition.delay > 15
                    ? Colors.red
                    : _trafficCondition.delay > 5
                        ? Colors.orange
                        : Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTrafficInfo('Accidents', '${_trafficCondition.accidents}', Icons.car_crash),
              _buildTrafficInfo('Construction', '${_trafficCondition.constructions}', Icons.construction),
              _buildTrafficInfo('Weather', _trafficCondition.weather, Icons.cloud),
              _buildTrafficInfo('Temp', '${_trafficCondition.temperature}°C', Icons.thermostat),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrafficInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Colors.blue[800]),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      QuickAction('Start Trip', Icons.play_arrow, Colors.green, _startTrip),
      QuickAction('Navigate', Icons.navigation, Colors.blue, _startNavigation),
      QuickAction('Charge', Icons.ev_station, Colors.orange, _findCharging),
      QuickAction('Documents', Icons.folder, Colors.purple, _viewDocuments),
      QuickAction('Earnings', Icons.attach_money, Colors.teal, _viewEarnings),
      QuickAction('Support', Icons.help, Colors.red, _contactSupport),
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
            childAspectRatio: 1,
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
            Icon(action.icon, color: action.color, size: 24),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: TextStyle(
                color: action.color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripCard(Trip trip) {
    final timeDifference = trip.pickupTime.difference(DateTime.now());
    final hours = timeDifference.inHours;
    final minutes = timeDifference.inMinutes.remainder(60);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: _getTripStatusColor(trip.status),
          child: Text(
            trip.passengerName[0],
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          trip.passengerName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${trip.pickupLocation} → ${trip.dropoffLocation}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${hours}h ${minutes}m • ${trip.distance} km • \$${trip.estimatedFare.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            if (trip.specialRequests.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.info, size: 14, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text(
                    trip.specialRequests,
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                ],
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Chip(
              label: Text(
                trip.status,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                ),
              ),
              backgroundColor: _getTripStatusColor(trip.status),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            ),
            const SizedBox(height: 4),
            IconButton(
              icon: const Icon(Icons.qr_code, size: 20),
              onPressed: () => _generateOtpForPassenger(trip),
              color: Colors.blue,
            ),
          ],
        ),
        onTap: () => _viewTripDetails(trip),
      ),
    );
  }

  Widget _buildChargingStationCard(ChargingStation station) {
    final totalTime = station.timeToReach + station.chargeTimeToFull;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _getStationColor(station.stationType).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.ev_station,
            color: _getStationColor(station.stationType),
            size: 30,
          ),
        ),
        title: Text(
          station.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(station.address),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${station.distance} km'),
                const SizedBox(width: 12),
                Icon(Icons.bolt, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(station.powerLevel),
                const SizedBox(width: 12),
                Icon(Icons.attach_money, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('\$${station.costPerKwh}/kWh'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('Travel: ${station.timeToReach}min • Charge: ${station.chargeTimeToFull}min'),
              ],
            ),
            Text(
              'Total time: ${totalTime}min',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Chip(
              label: Text(
                '${station.availablePorts}/${station.totalPorts}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor: station.availablePorts > 0 ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, size: 14, color: Colors.yellow),
                const SizedBox(width: 2),
                Text(station.rating.toString()),
              ],
            ),
          ],
        ),
        onTap: () => _navigateToStation(station),
      ),
    );
  }

  Widget _buildProfileHeader() {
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
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.blue[100],
            child: const Icon(
              Icons.person,
              size: 60,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _driverInfo.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Driver ID: ${_driverInfo.driverId}',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildProfileStat('Trips', '$_totalTrips'),
              _buildProfileStat('Rating', '$_rating'),
              _buildProfileStat('Earnings', '\$${_driverInfo.totalEarnings.toStringAsFixed(0)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentsSection() {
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
            'DOCUMENTS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          ..._documents.map((doc) => _buildDocumentTile(doc)),
        ],
      ),
    );
  }

  Widget _buildDocumentTile(Document doc) {
    final daysUntilExpiry = doc.expiryDate.difference(DateTime.now()).inDays;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: doc.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(doc.icon, color: doc.color),
      ),
      title: Text(doc.type),
      subtitle: Text('${doc.number} • Expires in $daysUntilExpiry days'),
      trailing: Chip(
        label: Text(
          doc.status,
          style: const TextStyle(fontSize: 10, color: Colors.white),
        ),
        backgroundColor: daysUntilExpiry < 30 ? Colors.orange : Colors.green,
      ),
      onTap: () => _viewDocument(doc),
    );
  }

  Widget _buildStatistics() {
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
            'DRIVER STATISTICS',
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
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _buildStatCard('Total Hours', '1,245 h', Icons.timer),
              _buildStatCard('Avg Rating', '4.8/5.0', Icons.star),
              _buildStatCard('Cancel Rate', '2.3%', Icons.cancel),
              _buildStatCard('Acceptance', '98.7%', Icons.check_circle),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue[800], size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettings() {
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
            'SETTINGS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          ..._buildSettingsOptions(),
        ],
      ),
    );
  }

  List<Widget> _buildSettingsOptions() {
    return [
      _buildSettingsOption('Edit Profile', Icons.edit, _editProfile),
      _buildSettingsOption('Vehicle Details', Icons.car_repair, _viewVehicleDetails),
      _buildSettingsOption('Payment Methods', Icons.payment, _managePayments),
      _buildSettingsOption('Notifications', Icons.notifications, _manageNotifications),
      _buildSettingsOption('Privacy', Icons.privacy_tip, _privacySettings),
      _buildSettingsOption('Help & Support', Icons.help, _contactSupport),
      _buildSettingsOption('Logout', Icons.logout, _logout),
    ];
  }

  Widget _buildSettingsOption(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue[800]),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildNotificationBadge() {
    final unreadCount = _notifications.where((n) => !n.read).length;

    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: _showNotifications,
        ),
        if (unreadCount > 0)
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
                unreadCount.toString(),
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

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: _isOnline ? _goOffline : _goOnline,
      backgroundColor: _isOnline ? Colors.red : Colors.green,
      foregroundColor: Colors.white,
      icon: Icon(_isOnline ? Icons.pause : Icons.play_arrow),
      label: Text(_isOnline ? 'GO OFFLINE' : 'GO ONLINE'),
      elevation: 4,
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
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
          icon: Icon(Icons.directions_car),
          label: 'Trips',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.ev_station),
          label: 'Charging',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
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

  // Helper Methods
  Duration _calculateChargeTime() {
    final remainingPercent = 100 - _batteryLevel;
    final hours = (remainingPercent * 1.2) / 100;
    return Duration(minutes: (hours * 60).toInt());
  }

  Color _getBatteryColor(double level) {
    if (level > 60) return Colors.green;
    if (level > 30) return Colors.orange;
    return Colors.red;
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

  Color _getTripStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return Colors.blue;
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  // Action Methods
  Future<void> _refreshData() async {
    setState(() {
      // Refresh logic
    });
  }

  void _generateOtpForPassenger(Trip trip) {
    final otp = _generateRandomOtp();
    setState(() {
      _generatedOtp = otp;
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Passenger OTP Generated'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Share this OTP with passenger:'),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue),
              ),
              child: Text(
                otp,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Passenger: ${trip.passengerName}\nPhone: ${trip.passengerPhone}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Trip ID: ${trip.id}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
          ElevatedButton(
            onPressed: () {
              // Share OTP logic
              Navigator.pop(context);
            },
            child: const Text('SHARE OTP'),
          ),
        ],
      ),
    );
  }

  String _generateRandomOtp() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  void _viewTripDetails(Trip trip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Trip Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Passenger'),
                subtitle: Text('${trip.passengerName}\n${trip.passengerPhone}'),
              ),
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Pickup Location'),
                subtitle: Text(trip.pickupLocation),
              ),
              ListTile(
                leading: const Icon(Icons.flag),
                title: const Text('Dropoff Location'),
                subtitle: Text(trip.dropoffLocation),
              ),
              ListTile(
                leading: const Icon(Icons.timer),
                title: const Text('Pickup Time'),
                subtitle: Text(_formatDateTime(trip.pickupTime)),
              ),
              ListTile(
                leading: const Icon(Icons.directions),
                title: const Text('Distance'),
                subtitle: Text('${trip.distance} km'),
              ),
              ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Estimated Fare'),
                subtitle: Text('\$${trip.estimatedFare.toStringAsFixed(2)}'),
              ),
              if (trip.specialRequests.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('Special Requests'),
                  subtitle: Text(trip.specialRequests),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _generateOtpForPassenger(trip),
                  child: const Text('GENERATE OTP'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} • ${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: _notifications.length,
                  itemBuilder: (context, index) {
                    final notification = _notifications[index];
                    return ListTile(
                      leading: Icon(
                        _getNotificationIcon(notification.type),
                        color: _getNotificationColor(notification.type),
                      ),
                      title: Text(notification.title),
                      subtitle: Text(notification.message),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_formatTimeAgo(notification.time)),
                          if (!notification.read)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      onTap: () {
                        setState(() {
                          notification.read = true;
                        });
                      },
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

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'trip':
        return Icons.directions_car;
      case 'charging':
        return Icons.bolt;
      case 'payment':
        return Icons.attach_money;
      case 'maintenance':
        return Icons.build;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'trip':
        return Colors.blue;
      case 'charging':
        return Colors.green;
      case 'payment':
        return Colors.green;
      case 'maintenance':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatTimeAgo(DateTime time) {
    final difference = DateTime.now().difference(time);
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _showChargingMap() {
    // Show charging stations on map
  }

  void _navigateToStation(ChargingStation station) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Navigate to ${station.name}'),
        content: Text('Travel time: ${station.timeToReach} minutes\n'
            'Charging time: ${station.chargeTimeToFull} minutes\n'
            'Total time: ${station.timeToReach + station.chargeTimeToFull} minutes\n'
            'Cost: ~\$${(100 - _batteryLevel) * 0.05 * station.costPerKwh}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Start navigation
            },
            child: const Text('START NAVIGATION'),
          ),
        ],
      ),
    );
  }

  void _viewDocument(Document doc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doc.type),
        content: Text('Number: ${doc.number}\n'
            'Expiry Date: ${doc.expiryDate.day}/${doc.expiryDate.month}/${doc.expiryDate.year}\n'
            'Status: ${doc.status}'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  void _goOnline() {
    setState(() {
      _isOnline = true;
    });
  }

  void _goOffline() {
    setState(() {
      _isOnline = false;
    });
  }

  void _startTrip() {
    // Start trip logic
  }

  void _startNavigation() {
    // Start navigation
  }

  void _findCharging() {
    // Find charging stations
  }

  void _viewDocuments() {
    setState(() {
      _currentIndex = 3;
    });
  }

  void _viewEarnings() {
    // View earnings
  }

  void _contactSupport() {
    // Contact support
  }

  void _editProfile() {
    // Edit profile
  }

  void _viewVehicleDetails() {
    // View vehicle details
  }

  void _managePayments() {
    // Manage payments
  }

  void _manageNotifications() {
    // Manage notifications
  }

  void _privacySettings() {
    // Privacy settings
  }

  void _logout() {
    // Logout logic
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
  final int timeToReach;
  final int chargeTimeToFull;
  final StationType stationType;
  final String address;
  final double rating;

  ChargingStation({
    required this.name,
    required this.distance,
    required this.availablePorts,
    required this.totalPorts,
    required this.powerLevel,
    required this.estimatedWaitTime,
    required this.costPerKwh,
    required this.timeToReach,
    required this.chargeTimeToFull,
    required this.stationType,
    required this.address,
    required this.rating,
  });
}

class Trip {
  final String id;
  final String passengerName;
  final String passengerPhone;
  final String pickupLocation;
  final String dropoffLocation;
  final DateTime pickupTime;
  final double distance;
  final double estimatedFare;
  final String status;
  final int passengerCount;
  final String specialRequests;

  Trip({
    required this.id,
    required this.passengerName,
    required this.passengerPhone,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.pickupTime,
    required this.distance,
    required this.estimatedFare,
    required this.status,
    required this.passengerCount,
    required this.specialRequests,
  });
}

class Document {
  final String type;
  final String number;
  final DateTime expiryDate;
  final String status;
  final IconData icon;
  final Color color;

  Document({
    required this.type,
    required this.number,
    required this.expiryDate,
    required this.status,
    required this.icon,
    required this.color,
  });
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  final String type;
  bool read;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.read,
  });
}

class CarStatus {
  final int batteryHealth;
  final int tirePressure;
  final int brakeHealth;
  final int motorTemp;
  final int interiorTemp;
  final int exteriorTemp;
  final int odometer;
  final int nextService;
  final DateTime lastService;

  CarStatus({
    this.batteryHealth = 100,
    this.tirePressure = 32,
    this.brakeHealth = 100,
    this.motorTemp = 70,
    this.interiorTemp = 22,
    this.exteriorTemp = 25,
    this.odometer = 0,
    this.nextService = 5000,
    DateTime? lastService,
  }) : lastService = lastService ?? DateTime.now();
}

class DriverInfo {
  final String name;
  final String driverId;
  final String phoneNumber;
  final String email;
  final String address;
  final String licenseNumber;
  final DateTime licenseExpiry;
  final double rating;
  final int totalTrips;
  final double totalEarnings;
  final DateTime memberSince;
  final String profileImageUrl;

  DriverInfo({
    this.name = 'Driver Name',
    this.driverId = 'DRV-0000',
    this.phoneNumber = '',
    this.email = '',
    this.address = '',
    this.licenseNumber = '',
    DateTime? licenseExpiry,
    this.rating = 0.0,
    this.totalTrips = 0,
    this.totalEarnings = 0.0,
    DateTime? memberSince,
    this.profileImageUrl = '',
  })  : licenseExpiry = licenseExpiry ?? DateTime.now().add(const Duration(days: 365)),
        memberSince = memberSince ?? DateTime.now();
}

class TrafficCondition {
  final String route;
  final int currentSpeed;
  final int averageSpeed;
  final String trafficLevel;
  final int delay;
  final int accidents;
  final int constructions;
  final String weather;
  final int temperature;

  TrafficCondition({
    this.route = '',
    this.currentSpeed = 0,
    this.averageSpeed = 0,
    this.trafficLevel = 'Low',
    this.delay = 0,
    this.accidents = 0,
    this.constructions = 0,
    this.weather = 'Clear',
    this.temperature = 25,
  });
}

class QuickAction {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  QuickAction(this.label, this.icon, this.color, this.onTap);
}