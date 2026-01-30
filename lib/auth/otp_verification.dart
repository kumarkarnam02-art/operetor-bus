// lib/auth/otp_verification.dart
import 'package:flutter/material.dart';
import '../operator_selection.dart';

class OTPVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String? email;
  final bool isLogin;
  final String? name;
  final String? operatorType;

  const OTPVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.email,
    required this.isLogin,
    this.name,
    this.operatorType,
  });

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isLoading = false;
  int _timer = 30;
  bool _resendEnabled = false;
  String _verificationStatus = '';

  @override
  void initState() {
    super.initState();
    _startTimer();
    _setupOTPListeners();
  }

  void _setupOTPListeners() {
    for (int i = 0; i < _otpControllers.length; i++) {
      _otpControllers[i].addListener(() {
        if (_otpControllers[i].text.isNotEmpty && i < 5) {
          _focusNodes[i + 1].requestFocus();
        }
      });
    }
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        if (_timer > 0) {
          setState(() {
            _timer--;
          });
          _startTimer();
        } else {
          setState(() {
            _resendEnabled = true;
          });
        }
      }
    });
  }

  void _verifyOTP() async {
    final otp = _otpControllers.map((c) => c.text).join();
    
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter complete 6-digit OTP'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _verificationStatus = 'Verifying...';
    });

    // Simulate OTP verification
    await Future.delayed(const Duration(seconds: 2));

    // Simulate success
    setState(() {
      _isLoading = false;
      _verificationStatus = 'Verified ✓';
    });

    await Future.delayed(const Duration(milliseconds: 500));

    // Navigate based on registration/login
    if (widget.isLogin) {
      // For login, go to operator selection
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OperatorSelectionScreen(
            phoneNumber: widget.phoneNumber,
            email: widget.email,
            operatorType: widget.operatorType ?? '',
          ),
        ),
      );
    } else {
      // For registration, go to operator selection with operator type
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OperatorSelectionScreen(
            phoneNumber: widget.phoneNumber,
            email: widget.email,
            operatorType: widget.operatorType ?? '',
          ),
        ),
      );
    }
  }

  void _resendOTP() {
    if (_resendEnabled) {
      setState(() {
        _timer = 30;
        _resendEnabled = false;
        _verificationStatus = 'OTP Resent';
      });
      _startTimer();
      // Resend OTP logic
    }
  }

  String get _maskedPhone {
    final phone = widget.phoneNumber;
    if (phone.length > 4) {
      return '${phone.substring(0, 2)}****${phone.substring(phone.length - 2)}';
    }
    return phone;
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
              Colors.blue.shade900,
              Colors.blue.shade700,
              Colors.grey.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Header
                  const Text(
                    'Verify OTP',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    widget.isLogin ? 'Login Verification' : 'Registration Verification',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // OTP Form Container
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // User Info
                        Column(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.blue.shade100,
                              child: Icon(
                                widget.isLogin ? Icons.lock : Icons.person_add,
                                size: 30,
                                color: Colors.blue,
                              ),
                            ),
                            
                            const SizedBox(height: 16),
                            
                            Text(
                              widget.isLogin ? 'Welcome Back!' : 'Almost Done!',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            if (widget.name != null)
                              Text(
                                widget.name!,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            
                            const SizedBox(height: 4),
                            
                            Text(
                              'OTP sent to ${_maskedPhone}',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            
                            if (widget.email != null)
                              Text(
                                'and ${widget.email}',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            
                            if (widget.operatorType != null && widget.operatorType!.isNotEmpty)
                              Container(
                                margin: const EdgeInsets.only(top: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.blue.shade100),
                                ),
                                child: Text(
                                  widget.operatorType!.replaceAll('_', ' ').toUpperCase(),
                                  style: TextStyle(
                                    color: Colors.blue.shade800,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // OTP Input Fields
                        const Text(
                          'Enter 6-digit OTP',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // OTP Boxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (index) {
                            return SizedBox(
                              width: 45,
                              child: TextFormField(
                                controller: _otpControllers[index],
                                focusNode: _focusNodes[index],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                decoration: InputDecoration(
                                  counterText: '',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value.isNotEmpty && index < 5) {
                                    _focusNodes[index + 1].requestFocus();
                                  }
                                  if (value.isEmpty && index > 0) {
                                    _focusNodes[index - 1].requestFocus();
                                  }
                                },
                              ),
                            );
                          }),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Timer and Resend
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _resendEnabled ? "Didn't receive code? " : "Resend code in ",
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            TextButton(
                              onPressed: _resendEnabled ? _resendOTP : null,
                              child: Text(
                                _resendEnabled ? 'Resend OTP' : '$_timer seconds',
                                style: TextStyle(
                                  color: _resendEnabled ? Colors.blue : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 10),
                        
                        // Verification Status
                        if (_verificationStatus.isNotEmpty)
                          Text(
                            _verificationStatus,
                            style: TextStyle(
                              color: _verificationStatus.contains('✓') ? Colors.green : Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        
                        const SizedBox(height: 30),
                        
                        // Verify Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _verifyOTP,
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
                                : const Text(
                                    'VERIFY OTP',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Help Text
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.info, size: 16, color: Colors.grey),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'The OTP is valid for 10 minutes. Please check your SMS or email.',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Security Info
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.security, size: 40, color: Colors.white),
                        const SizedBox(height: 10),
                        Text(
                          'Secure Verification',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Your information is protected',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12,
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
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }
}