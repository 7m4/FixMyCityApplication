// الخطوة الأولى: الحصول على الموقع من GPS أو الخريطة وتأكيده.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_bar.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/logic/controllers/location_controller.dart';

class LocationConfirmationScreen extends StatefulWidget {
  const LocationConfirmationScreen({super.key, required this.draft, required this.onNext, required this.onBack});
  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<LocationConfirmationScreen> createState() =>
      _LocationConfirmationScreenState();
}

class _LocationConfirmationScreenState
    extends State<LocationConfirmationScreen> {

  final MapController _mapController = MapController();

  bool _isLocationConfirmed = false;
  bool _isLoading = false;
  bool _isMapReady = false;

  LatLng? _selectedLocation;

  // الموقع الافتراضي للخريطة: عمان
  final LatLng _defaultLocation = const LatLng(
    31.9539,
    35.9106,
  );

  @override
  void initState() {
    super.initState();

    // عند الرجوع نقرأ الموقع المحفوظ ولا نعيد طلب GPS تلقائياً.
    _selectedLocation = widget.draft.location;
    _isLocationConfirmed = _selectedLocation != null;
    if (_selectedLocation == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _getCurrentLocation();
      });
    }
  }

  // تحديد موقع المستخدم باستخدام GPS
  Future<void> _getCurrentLocation() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _isLocationConfirmed = false;
    });

    try {
      final position = await const LocationController().currentLocation();

      // mounted: هل الشاشة ما زالت موجودة بعد انتظار GPS؟
      if (!mounted) return;

      setState(() {
        _selectedLocation = position;
        _isLocationConfirmed = false;
      });

      if (_isMapReady) {
        _mapController.move(_selectedLocation!, 17);
      }

    } on LocationAccessException catch (e) {
      _showMessage(e.message);
    } catch (e) {
      _showMessage(
        'تعذر تحديد موقعك. حاول مرة أخرى أو اختر الموقع يدوياً.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // عرض الرسائل للمستخدم
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // تحرير الموارد عند إغلاق الشاشة
  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppHeader(title: 'تحديد موقع المشكلة', onBack: widget.onBack),

        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                'تأكيد موقع المشكلة',
                style: AppTextStyles.screenTitle,
              ),

              const SizedBox(height: AppSpacing.sm),

              const Text(
                'حدد موقعك الحالي أو اضغط على الخريطة لاختيار موقع المشكلة.',
                style: TextStyle(fontSize: AppFontSizes.body),
              ),

              const SizedBox(height: AppSpacing.page),

              // عرض الخريطة الحقيقية
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Stack(
                    children: [

                      FlutterMap(
                        mapController: _mapController,

                        options: MapOptions(
                          initialCenter:
                              _selectedLocation ?? _defaultLocation,
                          initialZoom: 15,

                          onMapReady: () {
                            _isMapReady = true;

                            if (_selectedLocation != null) {
                              _mapController.move(
                                _selectedLocation!,
                                17,
                              );
                            }
                          },

                          // اختيار الموقع يدوياً
                          onTap: (tapPosition, point) {
                            if (_isLoading) return;

                            setState(() {
                              _selectedLocation = point;
                              _isLocationConfirmed = false;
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
                              if (_selectedLocation != null)
                                Marker(
                                  point: _selectedLocation!,
                                  width: AppSizes.size55,
                                  height: AppSizes.size55,
                                  alignment: Alignment.topCenter,
                                  child: const Icon(
                                    Icons.location_on,
                                    color: AppColors.red,
                                    size: AppSizes.size50,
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
                        bottom: AppSpacing.gap35,
                        right: AppSpacing.between,
                        child: FloatingActionButton.small(
                          heroTag: 'gps_button',
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primary,
                          onPressed: _isLoading
                              ? null
                              : _getCurrentLocation,
                          child: const Icon(Icons.my_location),
                        ),
                      ),

                      // مؤشر تحميل GPS
                      if (_isLoading)
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.between),

              // عرض إحداثيات الموقع
              if (_selectedLocation != null)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'Latitude: ${_selectedLocation!.latitude.toStringAsFixed(6)}\n'
                    'Longitude: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(
                      fontSize: AppFontSizes.hint,
                      color: AppColors.primary,
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.between),

              // تأكيد الموقع
              Card(
                color: AppColors.white,
                child: CheckboxListTile(
                  title: const Text('أؤكد موقع المشكلة'),
                  subtitle: Text(
                    _selectedLocation == null
                        ? 'يرجى تحديد الموقع أولاً'
                        : 'تم تحديد موقع المشكلة',
                  ),
                  value: _isLocationConfirmed,
                  activeColor: AppColors.primary,
                  onChanged:
                      _selectedLocation == null || _isLoading
                          ? null
                          : (value) {
                              setState(() {
                                _isLocationConfirmed =
                                    value ?? false;
                              });
                            },
                ),
              ),

              const SizedBox(height: AppSpacing.page),

              // نحفظ الموقع ثم نطلب من الشاشة الأب الانتقال للخطوة التالية.
              SizedBox(
                width: double.infinity,
                height: AppSizes.buttonHeight,
                child: AppButton(label: 'التالي',
                  onPressed:
                      _isLocationConfirmed &&
                      _selectedLocation != null &&
                      !_isLoading
                          ? () {
                              widget.draft.confirmLocation(_selectedLocation!);
                              widget.onNext();
                            }
                          : null,

                ),
              ),
            ],
          ),
        ),
      );
  }
}
