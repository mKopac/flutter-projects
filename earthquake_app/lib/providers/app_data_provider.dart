
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/earthquake_model.dart';
import '../utils/helper_functions.dart';

class AppDataProvider with ChangeNotifier {
  // API URL
  final Uri _baseUrl = Uri.parse(
    'https://earthquake.usgs.gov/fdsnws/event/1/query',
  );

  // Query parameters
  Map<String, dynamic> _queryParams = {};

  // Variables
  double _maxRadiusKm = 500.0;
  // Default location: Tokyo, Japan (very seismically active)
  double _latitude = 35.6762;
  double _longitude = 139.6503;

  String _startTime = '';
  String _endTime = '';

  String _orderBy = 'time';

  String? _currentCity = 'Tokyo';

  final double _maxRadiusThreshold = 20001.6;

  bool _shouldUseLocation = true;

  EarthquakeModel? _earthquakeModel;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Getters
  double get maxRadiusKm => _maxRadiusKm;
  double get latitude => _latitude;
  double get longitude => _longitude;
  String get startTime => _startTime;
  String get endTime => _endTime;
  String get orderBy => _orderBy;
  String? get currentCity => _currentCity;
  double get maxRadiusThreshold => _maxRadiusThreshold;
  bool get shouldUseLocation => _shouldUseLocation;
  EarthquakeModel? get earthquakeModel => _earthquakeModel;

  // Check if data has been loaded
  bool get hasDataLoaded => _earthquakeModel != null;

  // Get alert color
  Color getAlertColor(String alertLevel) {
    switch (alertLevel) {
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.yellow;
      case 'orange':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  // Set sorting order
  void setOrder(String value) {
    _orderBy = value;
    notifyListeners();
    _setQueryParams();
    getEarthquakeData();
  }

  // Set start time
  void setStartTime(String date) {
    _startTime = date;
    _setQueryParams();
    notifyListeners();
  }

  // Set end time
  void setEndTime(String date) {
    _endTime = date;
    _setQueryParams();
    notifyListeners();
  }

  // Set query parameters
  void _setQueryParams() {
    _queryParams['format'] = 'geojson';
    _queryParams['starttime'] = _startTime;
    _queryParams['endtime'] = _endTime;
    _queryParams['minmagnitude'] = '4';
    _queryParams['orderby'] = _orderBy;
    _queryParams['limit'] = '500';

    // Only filter by area when a real location is in use; otherwise
    // with location off, search worldwide.
    if (_shouldUseLocation) {
      _queryParams['latitude'] = '$_latitude';
      _queryParams['longitude'] = '$_longitude';
      _queryParams['maxradiuskm'] = '$_maxRadiusKm';
    } else {
      _queryParams.remove('latitude');
      _queryParams.remove('longitude');
      _queryParams.remove('maxradiuskm');
    }
  }

  // Initialization
  void init() {
    final now = DateTime.now();
    final earlier = now.subtract(
      const Duration(days: 10),
    );

    _startTime = getFormattedDateTime(
      earlier.millisecondsSinceEpoch,
    );

    _endTime = getFormattedDateTime(
      now.millisecondsSinceEpoch,
    );

    _maxRadiusKm = 500.0;

    _setQueryParams();

    getEarthquakeData();
  }

  // Get earthquake data from API
  Future<void> getEarthquakeData() async {
    final uri = Uri.https(
      _baseUrl.authority,
      _baseUrl.path,
      _queryParams,
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        _earthquakeModel = EarthquakeModel.fromJson(json);
        _errorMessage = null;

        print(
          'Počet zemetrasení: ${_earthquakeModel?.features.length}',
        );
      } else {
        _errorMessage = 'HTTP Error: ${response.statusCode}';
        print(_errorMessage);
      }
    } catch (error, stackTrace) {
      _errorMessage = 'Chyba pri načítaní dát: $error';
      print(_errorMessage);
      print(stackTrace);
    }
    notifyListeners();
  }
}
