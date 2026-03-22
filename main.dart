import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:math' as math;
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final cameras = await availableCameras();
  final firstCamera = cameras.first;

  runApp(AgriFarmApp(camera: firstCamera));
}

class AgriFarmApp extends StatelessWidget {
  final CameraDescription camera;

  const AgriFarmApp({Key? key, required this.camera}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriFarm',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/dashboard': (context) => DashboardScreen(camera: camera),
        '/query': (context) => QueryScreen(camera: camera),
        '/rental': (context) => RentalScreen(),
        '/profile': (context) => ProfileScreen(),
        '/officers': (context) => AgriOfficersScreen(),
      },
    );
  }
}

// Splash Screen
class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  _navigateToLogin() async {
    await Future.delayed(Duration(seconds: 2));
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.agriculture, size: 100, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'AgriFarm',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'AI Query & Advisory System for Farmers',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Login/Signup Screen
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  String _email = '';
  String _password = '';
  String _name = '';
  String _phone = '';
  bool _isLoading = false;

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      setState(() {
        _isLoading = true;
      });
      
      // Simulate authentication process
      await Future.delayed(Duration(seconds: 2));
      
      setState(() {
        _isLoading = false;
      });
      
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Login' : 'Sign Up'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (!_isLogin)
                TextFormField(
                  decoration: InputDecoration(labelText: 'Full Name'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                  onSaved: (value) => _name = value!,
                ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                  }
                  return null;
                },
                onSaved: (value) => _email = value!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                  }
                  return null;
                },
                onSaved: (value) => _password = value!,
              ),
              if (!_isLogin)
                TextFormField(
                  decoration: InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
                    }
                    return null;
                  },
                  onSaved: (value) => _phone = value!,
                ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading 
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text(_isLogin ? 'Login' : 'Sign Up'),
              ),
              TextButton(
                onPressed: _isLoading ? null : () {
                  setState(() {
                    _isLogin = !_isLogin;
                  });
                },
                child: Text(_isLogin
                    ? 'Create an account'
                    : 'I already have an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Dashboard Screen
class DashboardScreen extends StatefulWidget {
  final CameraDescription camera;

  const DashboardScreen({Key? key, required this.camera}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  Position? _currentLocation;
  Map<String, dynamic> _weatherData = {};
  Map<String, dynamic> _aiPredictions = {};
  bool _isLoadingWeather = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocationAndWeather();
  }

  Future<void> _getCurrentLocationAndWeather() async {
    setState(() {
      _isLoadingWeather = true;
    });

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best
      );
      
      setState(() {
        _currentLocation = position;
      });

      await _fetchWeatherData(position.latitude, position.longitude);
      _generateAIPredictions();

    } catch (e) {
      print('Error getting location or weather: $e');
      _useDemoData();
    } finally {
      setState(() {
        _isLoadingWeather = false;
      });
    }
  }

  Future<void> _fetchWeatherData(double lat, double lng) async {
    await Future.delayed(Duration(seconds: 2));
    
    final random = math.Random();
    
    setState(() {
      _weatherData = {
        'temperature': 28.5 + (DateTime.now().hour - 12) * 0.8,
        'humidity': 65 + random.nextInt(10),
        'rainfall': random.nextInt(20),
        'windSpeed': 8 + random.nextInt(7),
        'pressure': 1013 + random.nextInt(10),
        'condition': ['Sunny', 'Partly Cloudy', 'Cloudy'][random.nextInt(3)],
        'timestamp': DateTime.now(),
      };
    });
  }

  void _generateAIPredictions() {
    final now = DateTime.now();
    final month = now.month;
    final isRaining = _weatherData['rainfall'] > 5;
    
    List<String> recommendedCrops = [];
    String season = '';
    
    if (month >= 3 && month <= 6) {
      season = 'Summer';
      recommendedCrops = ['Cotton', 'Groundnut', 'Rice', 'Maize'];
    } else if (month >= 7 && month <= 10) {
      season = 'Monsoon';
      recommendedCrops = ['Rice', 'Soybean', 'Pearl Millet', 'Pulses'];
    } else {
      season = 'Winter';
      recommendedCrops = ['Wheat', 'Barley', 'Mustard', 'Chickpea'];
    }

    if (isRaining && recommendedCrops.contains('Rice')) {
      recommendedCrops = ['Rice', 'Jute', 'Sugarcane'];
    }

    final baseYield = 12.0;
    final yieldModifier = _weatherData['temperature'] > 30 ? 0.9 : 1.1;
    final rainfallModifier = _weatherData['rainfall'] > 10 ? 1.2 : 0.8;
    final predictedYield = (baseYield * yieldModifier * rainfallModifier).roundToDouble();

    setState(() {
      _aiPredictions = {
        'recommendedCrops': recommendedCrops,
        'season': season,
        'predictedYield': predictedYield,
        'plantingWindow': _getPlantingWindow(month),
        'riskFactors': _getRiskFactors(),
        'irrigationAdvice': _getIrrigationAdvice(),
        'lastUpdated': DateTime.now(),
      };
    });
  }

  String _getPlantingWindow(int month) {
    if (month >= 6 && month <= 7) return 'June - July (Kharif Season)';
    if (month >= 10 && month <= 11) return 'October - November (Rabi Season)';
    return 'Anytime (suitable for multiple crops)';
  }

  List<String> _getRiskFactors() {
    List<String> risks = [];
    if (_weatherData['rainfall'] > 15) risks.add('Heavy rainfall risk');
    if (_weatherData['temperature'] > 35) risks.add('Heat stress possible');
    if (_weatherData['humidity'] > 80) risks.add('High humidity - watch for fungi');
    if (risks.isEmpty) risks.add('Low risk conditions');
    return risks;
  }

  String _getIrrigationAdvice() {
    if (_weatherData['rainfall'] > 10) return 'Reduce irrigation - sufficient rainfall';
    if (_weatherData['temperature'] > 32) return 'Increase irrigation - high evaporation';
    return 'Normal irrigation recommended';
  }

  void _useDemoData() {
    setState(() {
      _weatherData = {
        'temperature': 28.5,
        'humidity': 65,
        'rainfall': 12,
        'windSpeed': 10,
        'pressure': 1015,
        'condition': 'Partly Cloudy',
        'timestamp': DateTime.now(),
      };
      
      _aiPredictions = {
        'recommendedCrops': ['Wheat', 'Barley', 'Mustard'],
        'season': 'Winter',
        'predictedYield': 14.5,
        'plantingWindow': 'October - November',
        'riskFactors': ['Low risk conditions'],
        'irrigationAdvice': 'Normal irrigation recommended',
        'lastUpdated': DateTime.now(),
      };
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });
    
    await _getCurrentLocationAndWeather();
    
    setState(() {
      _isRefreshing = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Weather data updated!'))
    );
  }

  Widget _buildWeatherInfo(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        SizedBox(height: 4),
        Text(title, style: TextStyle(fontSize: 12)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCropChip(String crop, IconData icon) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(crop),
      backgroundColor: Colors.green[100],
    );
  }

  void _showDetailedPrediction(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Real-Time AI Climate Analysis'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location: ${_currentLocation != null ? 
                  '${_currentLocation!.latitude.toStringAsFixed(6)}, ${_currentLocation!.longitude.toStringAsFixed(6)}' : 
                  'Unknown'}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(height: 16),
              Text(
                'Current Weather Conditions:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              _buildDetailItem('Temperature', '${_weatherData['temperature']?.toStringAsFixed(1) ?? '--'}°C'),
              _buildDetailItem('Humidity', '${_weatherData['humidity'] ?? '--'}%'),
              _buildDetailItem('Rainfall', '${_weatherData['rainfall'] ?? '--'}mm'),
              _buildDetailItem('Wind Speed', '${_weatherData['windSpeed'] ?? '--'} km/h'),
              _buildDetailItem('Pressure', '${_weatherData['pressure'] ?? '--'} hPa'),
              _buildDetailItem('Condition', '${_weatherData['condition'] ?? '--'}'),
              
              SizedBox(height: 16),
              Text(
                'AI Recommendations:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Best crops: ${(_aiPredictions['recommendedCrops'] as List<String>? ?? []).join(', ')}'),
              Text('• Optimal planting: ${_aiPredictions['plantingWindow'] ?? '--'}'),
              Text('• Expected yield: ${_aiPredictions['predictedYield'] ?? '--'} quintals/acre'),
              Text('• Irrigation: ${_aiPredictions['irrigationAdvice'] ?? '--'}'),
              Text('• Risk factors: ${(_aiPredictions['riskFactors'] as List<String>? ?? []).join(', ')}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: _refreshData,
            child: Text('Refresh Data'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMachineCard({
    required IconData icon,
    required String title,
    required String price,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, size: 40, color: Colors.green),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(price),
        trailing: ElevatedButton(
          onPressed: onTap,
          child: Text('Rent Now'),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildHomeScreen() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Welcome to AgriFarm',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(_isRefreshing ? Icons.refresh : Icons.refresh),
                  onPressed: _isRefreshing ? null : _refreshData,
                ),
              ],
            ),
            SizedBox(height: 16),
            
            if (_isLoadingWeather)
              Center(child: CircularProgressIndicator())
            else
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.wb_sunny, color: Colors.orange),
                          SizedBox(width: 8),
                          Text(
                            'Real-Time AI Climate Prediction',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Location: ${_currentLocation != null ? 
                          '${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)}' : 
                          'Getting location...'}',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      SizedBox(height: 12),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildWeatherInfo('Temperature', '${_weatherData['temperature']?.toStringAsFixed(1) ?? '--'}°C', Icons.thermostat),
                          _buildWeatherInfo('Humidity', '${_weatherData['humidity'] ?? '--'}%', Icons.water_drop),
                          _buildWeatherInfo('Rainfall', '${_weatherData['rainfall'] ?? '--'}mm', Icons.beach_access),
                        ],
                      ),
                      SizedBox(height: 16),
                      
                      Text(
                        'Current Season: ${_aiPredictions['season'] ?? '--'}',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Recommended Crops:',
                        style: TextStyle(f
