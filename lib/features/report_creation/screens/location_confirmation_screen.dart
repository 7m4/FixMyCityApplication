
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';
import 'issue_type_screen.dart';

class LocationConfirmationScreen extends StatefulWidget {
  final String selectedDepartment;

  const LocationConfirmationScreen({
    super.key,
    required this.selectedDepartment,
  });

  @override
  State<LocationConfirmationScreen> createState() =>
      _LocationConfirmationScreenState();
}

class _LocationConfirmationScreenState
    extends State<LocationConfirmationScreen> {

  final MapController mapController = MapController();

  bool isLocationConfirmed = false;
  bool isLoading = false;
  bool isMapReady = false;

  LatLng? selectedLocation;

  // الموقع الافتراضي للخريطة: عمان
  final LatLng defaultLocation = const LatLng(
    31.9539,
    35.9106,
  );

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getCurrentLocation();
      }
    });
  }

  // تحديد موقع المستخدم باستخدام GPS
  Future<void> getCurrentLocation() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      isLocationConfirmed = false;
    });

    try {
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        showMessage('يرجى تشغيل خدمة الموقع GPS');
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        showMessage('لم يتم السماح بالوصول إلى الموقع');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        showMessage('يرجى السماح بالموقع من إعدادات التطبيق');
        return;
      }

      Position position =
          await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        selectedLocation = LatLng(
          position.latitude,
          position.longitude,
        );
        isLocationConfirmed = false;
      });

      if (isMapReady) {
        mapController.move(selectedLocation!, 17);
      }

    } catch (e) {
      showMessage(
        'تعذر تحديد موقعك. حاول مرة أخرى أو اختر الموقع يدوياً.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // عرض الرسائل للمستخدم
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // تحرير الموارد عند إغلاق الشاشة
  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تحديد موقع المشكلة'),
          centerTitle: true,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),

        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'تأكيد موقع المشكلة',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'حدد موقعك الحالي أو اضغط على الخريطة لاختيار موقع المشكلة.',
                style: TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 20),

              // عرض الخريطة الحقيقية
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [

                      FlutterMap(
                        mapController: mapController,

                        options: MapOptions(
                          initialCenter:
                              selectedLocation ?? defaultLocation,
                          initialZoom: 15,

                          onMapReady: () {
                            isMapReady = true;

                            if (selectedLocation != null) {
                              mapController.move(
                                selectedLocation!,
                                17,
                              );
                            }
                          },

                          // اختيار الموقع يدوياً
                          onTap: (tapPosition, point) {
                            if (isLoading) return;

                            setState(() {
                              selectedLocation = point;
                              isLocationConfirmed = false;
                            });
                          },
                        ),

                        children: [

                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName:
                                'com.example.fix_my_city',
                          ),

                          // علامة موقع المشكلة
                          MarkerLayer(
                            markers: [
                              if (selectedLocation != null)
                                Marker(
                                  point: selectedLocation!,
                                  width: 55,
                                  height: 55,
                                  alignment: Alignment.topCenter,
                                  child: const Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                    size: 50,
                                  ),
                                ),
                            ],
                          ),

                          const SimpleAttributionWidget(
                            source: Text('OpenStreetMap contributors'),
                          ),
                        ],
                      ),

                      // زر العودة للموقع الحالي
                      Positioned(
                        bottom: 35,
                        right: 12,
                        child: FloatingActionButton.small(
                          heroTag: 'gps_button',
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          onPressed: isLoading
                              ? null
                              : getCurrentLocation,
                          child: const Icon(Icons.my_location),
                        ),
                      ),

                      // مؤشر تحميل GPS
                      if (isLoading)
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // عرض إحداثيات الموقع
              if (selectedLocation != null)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'Latitude: ${selectedLocation!.latitude.toStringAsFixed(6)}\n'
                    'Longitude: ${selectedLocation!.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                    ),
                  ),
                ),

              const SizedBox(height: 12),

              // تأكيد الموقع
              Card(
                color: Colors.white,
                child: CheckboxListTile(
                  title: const Text('أؤكد موقع المشكلة'),
                  subtitle: Text(
                    selectedLocation == null
                        ? 'يرجى تحديد الموقع أولاً'
                        : 'تم تحديد موقع المشكلة',
                  ),
                  value: isLocationConfirmed,
                  activeColor: AppColors.primary,
                  onChanged:
                      selectedLocation == null || isLoading
                          ? null
                          : (value) {
                              setState(() {
                                isLocationConfirmed =
                                    value ?? false;
                              });
                            },
                ),
              ),

              const SizedBox(height: 20),

              // الانتقال للشاشة الثالثة
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed:
                      isLocationConfirmed &&
                      selectedLocation != null &&
                      !isLoading
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      IssueTypeScreen(
                                    selectedDepartment:
                                        widget.selectedDepartment,
                                  ),
                                ),
                              );
                            }
                          : null,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),

                  child: const Text('التالي'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// تأكيد الموقع
