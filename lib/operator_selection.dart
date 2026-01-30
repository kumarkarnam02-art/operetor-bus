// lib/operator_selection.dart
import 'package:flutter/material.dart';
import 'bus_driver_dashboard.dart';
import 'car_dashboard.dart';

class OperatorSelectionScreen extends StatefulWidget {
  final String phoneNumber;
  final String? email;
  final String operatorType;

  const OperatorSelectionScreen({
    super.key,
    required this.phoneNumber,
    this.email,
    required this.operatorType,
  });

  @override
  State<OperatorSelectionScreen> createState() => _OperatorSelectionScreenState();
}

class _OperatorSelectionScreenState extends State<OperatorSelectionScreen> {
  String? _selectedOperator;
  bool _isLoading = false;

  final List<Operator> _operators = [
    Operator(
      id: 'bus_driver',
      name: 'Bus Driver',
      description: 'Manage EV buses, routes, and passenger information',
      icon: Icons.directions_bus,
      color: Colors.blue,
      dashboard: EVBusDriverDashboard(),
    ),
    Operator(
      id: 'car_driver',
      name: 'Car Driver',
      description: 'Manage EV car rentals, charging, and trips',
      icon: Icons.electric_car,
      color: Colors.green,
      dashboard: CarDriverDashboard(),
    ),
    
  ];

  @override
  void initState() {
    super.initState();
    // Auto-select based on registration
    if (widget.operatorType.isNotEmpty) {
      _selectedOperator = widget.operatorType;
      // Navigate after delay to show selection
      Future.delayed(const Duration(milliseconds: 500), () {
        _continueToDashboard();
      });
    }
  }

  void _selectOperator(String operatorId) {
    setState(() {
      _selectedOperator = operatorId;
    });
  }

  void _continueToDashboard() async {
    if (_selectedOperator == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an operator type'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate loading
    await Future.delayed(const Duration(seconds: 1));

    final selectedOp = _operators.firstWhere((op) => op.id == _selectedOperator);
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => selectedOp.dashboard),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Operator Type',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Phone: ${widget.phoneNumber}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (widget.email != null)
                            Text(
                              'Email: ${widget.email}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                Text(
                  'Choose your role to access the appropriate dashboard',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Operator Grid
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: _operators.length,
                    itemBuilder: (context, index) {
                      final operator = _operators[index];
                      final isSelected = _selectedOperator == operator.id;
                      
                      return GestureDetector(
                        onTap: () => _selectOperator(operator.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? operator.color.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: isSelected
                                  ? operator.color
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isSelected ? 0.1 : 0.05),
                                blurRadius: isSelected ? 15 : 10,
                                spreadRadius: isSelected ? 2 : 1,
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Icon
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: operator.color.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    operator.icon,
                                    color: operator.color,
                                    size: 28,
                                  ),
                                ),
                                
                                const SizedBox(height: 15),
                                
                                // Name
                                Text(
                                  operator.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: operator.color,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                
                                const SizedBox(height: 8),
                                
                                // Description
                                Text(
                                  operator.description,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade600,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                
                                const SizedBox(height: 10),
                                
                                // Selection Indicator
                                if (isSelected)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: operator.color,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.check, size: 12, color: Colors.white),
                                        SizedBox(width: 4),
                                        Text(
                                          'SELECTED',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Continue Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _continueToDashboard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'CONTINUE TO DASHBOARD',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Info Text
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue.shade800),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your selection determines the features and controls available in your dashboard',
                          style: TextStyle(
                            color: Colors.blue.shade800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Operator {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final Widget dashboard;

  Operator({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.dashboard,
  });
}

// Placeholder for other dashboards
class PlaceholderDashboard extends StatelessWidget {
  final String title;
  
  const PlaceholderDashboard(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Text('Dashboard under development'),
      ),
    );
  }
}