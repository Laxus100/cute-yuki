import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class LocationService {
  String _currentCity = AppConstants.defaultCity;
  String _currentState = AppConstants.defaultState;
  String _currentCountry = AppConstants.defaultCountry;

  String get currentCity => _currentCity;
  String get currentState => _currentState;
  String get currentCountry => _currentCountry;

  String get currentTime => DateFormat('hh:mm a').format(DateTime.now());
  String get currentDate => DateFormat('dd MMMM yyyy').format(DateTime.now());
  String get currentDateTime => DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());

  String get locationString => '$_currentCity, $_currentState, $_currentCountry';

  String get timeOfDay {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Morning';
    if (hour >= 12 && hour < 17) return 'Afternoon';
    if (hour >= 17 && hour < 21) return 'Evening';
    return 'Night';
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good Morning';
    if (hour >= 12 && hour < 17) return 'Good Afternoon';
    if (hour >= 17 && hour < 21) return 'Good Evening';
    return 'Good Night';
  }

  /// Try to update location using Geolocator
  /// Falls back to defaults if permission denied or error
  Future<void> updateLocation() async {
    try {
      // For now, use defaults (Mumbai)
      // In production, use Geolocator to get actual location
      // and reverse geocode to get city name
      _currentCity = AppConstants.defaultCity;
      _currentState = AppConstants.defaultState;
      _currentCountry = AppConstants.defaultCountry;
    } catch (_) {
      // Keep defaults
    }
  }

  /// Get context string for AI prompts
  String getContextString() {
    return '''Current Location: $locationString
Current Time: $currentTime
Current Date: $currentDate
Time of Day: $timeOfDay''';
  }
}
