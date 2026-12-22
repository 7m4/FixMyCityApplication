// الخطوة الأولى: الحصول على الموقع من GPS أو الخريطة وتأكيده.
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_step_scaffold.dart';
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
    });

    try {
      final position = await const LocationController().currentLocation();

      // mounted: هل الشاشة ما زالت موجودة بعد انتظار GPS؟
      if (!mounted) return;

      setState(() {
        _selectedLocation = position;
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
    return ReportStepScaffold(
      title: 'تحديد موقع المشكلة',
      onBack: widget.onBack,
      step: 1,
      showProgress: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl,
        ),
        children: [
          const Text('حدد مكان المشكلة بدقة', style: AppTextStyles.reportHeading),
          const Text(
            'حرّك الخريطة واضغط على موقع المشكلة لاختياره.',
            style: AppTextStyles.reportBody,
          ),
          const SizedBox(height: AppSpacing.page),
          SizedBox(
            height: AppSizes.reportMapHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Stack(
                children: [
                  // خريطة حقيقية بدلاً من الرسم التوضيحي للخرائط في Figma.
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _selectedLocation ?? _defaultLocation,
                      initialZoom: 15,
                      onMapReady: () {
                        _isMapReady = true;
                        if (_selectedLocation != null) {
                          _mapController.move(_selectedLocation!, 17);
                        }
                      },
                      onTap: (_, point) {
                        if (_isLoading) return;
                        setState(() => _selectedLocation = point);
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.fix_my_city',
                      ),
                      MarkerLayer(
                        markers: [
                          if (_selectedLocation != null)
                            Marker(
                              point: _selectedLocation!,
                              width: AppSizes.reportPinWidth,
                              height: AppSizes.reportPinHeight,
                              alignment: Alignment.topCenter,
                              child: SvgPicture.asset(
                                'assets/figma/report_creation/location_pin.svg',
                              ),
                            ),
                        ],
                      ),
                      const SimpleAttributionWidget(
                        source: Text('OpenStreetMap contributors'),
                      ),
                    ],
                  ),
                  Positioned(
                    top: AppSpacing.between, left: AppSpacing.between,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm, vertical: AppSpacing.gap6,
                        ),
                        child: Text('اضغط على الخريطة لتحديد الموقع',
                          style: TextStyle(
                            color: AppColors.navy, fontSize: AppFontSizes.tiny,
                          )),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.gap35, right: AppSpacing.md,
                    child: FloatingActionButton.small(
                      heroTag: 'gps_button',
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.primary,
                      tooltip: 'موقعي الحالي',
                      onPressed: _isLoading ? null : _getCurrentLocation,
                      child: const Icon(Icons.my_location),
                    ),
                  ),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.page),
          AppCard(
            radius: AppRadius.md,
            padding: const EdgeInsets.all(AppSpacing.between),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الموقع المحدد', style: AppTextStyles.reportValue),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _selectedLocation == null
                    ? 'اضغط على الخريطة لاختيار نقطة الموقع'
                    : '${_selectedLocation!.latitude.toStringAsFixed(6)}, '
                      '${_selectedLocation!.longitude.toStringAsFixed(6)}',
                  style: AppTextStyles.reportLabel,
                ),
                if (_selectedLocation != null)
                  const Text('تم تحديد الموقع', style: AppTextStyles.reportStep),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.page),
          // الضغط على تأكيد الموقع هو التأكيد الصريح في تصميم Figma.
          AppButton(
            label: 'تأكيد الموقع',
            textStyle: AppTextStyles.reportButton,
            onPressed: _selectedLocation == null || _isLoading ? null : () {
              widget.draft.confirmLocation(_selectedLocation!);
              widget.onNext();
            },
          ),
          const SizedBox(height: AppSpacing.page),
          const Text('يمكنك الرجوع وتعديل الموقع قبل إرسال البلاغ',
            textAlign: TextAlign.center, style: AppTextStyles.reportLabel),
        ],
      ),
    );
  }
}
