// يتعامل مع صلاحيات GPS وخدمة الموقع ويعيد LatLng؛ لا يعرف شيئاً عن الواجهة.
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationAccessException implements Exception {
  const LocationAccessException(this.message);
  final String message;
}

class LocationController {
  const LocationController();
  Future<LatLng> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationAccessException('يرجى تشغيل خدمة الموقع GPS');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationAccessException('لم يتم السماح بالوصول إلى الموقع');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationAccessException('يرجى السماح بالموقع من إعدادات التطبيق');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)));
    return LatLng(position.latitude, position.longitude);
  }
}
