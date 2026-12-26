import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';

class AdminMapCanvas extends StatefulWidget {
  final List<CityReport> filtered;
  final ValueChanged<CityReport> onReportTap;
  final ValueChanged<List<CityReport>>? onClusterTap;
  final VoidCallback? onMapTap;
  final String? selectedReportId;

  const AdminMapCanvas({
    super.key,
    required this.filtered,
    required this.onReportTap,
    this.onClusterTap,
    this.onMapTap,
    this.selectedReportId,
  });

  static const statusColors = <String, Color>{
    'بانتظار الموافقة': AppColors.warning,
    'قيد التنفيذ': AppColors.primary,
    'تم الحل': AppColors.success,
  };

  static Color reportColor(String status) {
    return statusColors[status] ?? AppColors.grey;
  }

  @override
  State<AdminMapCanvas> createState() => _AdminMapCanvasState();
}

class _AdminMapCanvasState extends State<AdminMapCanvas> {
  final MapController _mapController = MapController();

  bool _mapReady = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _changeZoom(double amount) {
    if (!_mapReady) return;

    final camera = _mapController.camera;

    final zoom = (camera.zoom + amount).clamp(5.0, 19.0).toDouble();

    _mapController.move(camera.center, zoom);
  }

  List<_ReportCluster> _clusterReports(List<CityReport> reports) {
    final clusters = <_ReportCluster>[];

    final camera = _mapController.camera;

    for (final report in reports) {
      final point = LatLng(report.latitude!, report.longitude!);

      _ReportCluster? nearbyCluster;

      for (final cluster in clusters) {
        final first = camera.latLngToScreenOffset(cluster.center);

        final second = camera.latLngToScreenOffset(point);

        final distance = (first - second).distance;

        if (distance <= AppSizes.size48) {
          nearbyCluster = cluster;
          break;
        }
      }

      if (nearbyCluster != null) {
        nearbyCluster.reports.add(report);
      } else {
        clusters.add(_ReportCluster(center: point, reports: [report]));
      }
    }

    return clusters;
  }

  void _openCluster(List<CityReport> reports) {
    widget.onClusterTap?.call(List<CityReport>.of(reports));
  }

  @override
  Widget build(BuildContext context) {
    final reports = widget.filtered
        .where((report) => report.hasLocation)
        .toList();

    final clusters = _mapReady ? _clusterReports(reports) : <_ReportCluster>[];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.radius20),
        child: SizedBox(
          height: AppSizes.size310,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,

                options: MapOptions(
                  initialCenter: const LatLng(31.2, 36.2),

                  initialZoom: 7,
                  minZoom: 5,
                  maxZoom: 19,

                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),

                  onMapReady: () {
                    if (!mounted) return;

                    setState(() {
                      _mapReady = true;
                    });
                  },

                  onTap: (_, __) {
                    widget.onMapTap?.call();
                  },

                  onPositionChanged: (_, __) {
                    if (mounted && _mapReady) {
                      setState(() {});
                    }
                  },
                ),

                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                    userAgentPackageName: 'fix_my_city_application',

                    maxNativeZoom: 19,
                  ),

                  MarkerLayer(
                    markers: [
                      for (final cluster in clusters)
                        Marker(
                          point: cluster.center,

                          width: cluster.reports.length == 1
                              ? AppSizes.size100
                              : AppSizes.size48,

                          height: cluster.reports.length == 1
                              ? AppSizes.size55
                              : AppSizes.size48,

                          child: cluster.reports.length == 1
                              ? _ReportMarker(
                                  report: cluster.reports.first,

                                  color: AdminMapCanvas.reportColor(
                                    cluster.reports.first.status,
                                  ),

                                  selected:
                                      widget.selectedReportId ==
                                      cluster.reports.first.id,

                                  onTap: () {
                                    widget.onReportTap(cluster.reports.first);
                                  },
                                )
                              : _ClusterMarker(
                                  count: cluster.reports.length,

                                  onTap: () {
                                    _openCluster(cluster.reports);
                                  },
                                ),
                        ),
                    ],
                  ),

                  const SimpleAttributionWidget(
                    source: Text('© OpenStreetMap contributors'),
                  ),
                ],
              ),

              Positioned(
                top: AppSpacing.md,
                left: AppSpacing.md,

                child: _MapZoomControls(
                  onZoomIn: () => _changeZoom(1),
                  onZoomOut: () => _changeZoom(-1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportCluster {
  final LatLng center;
  final List<CityReport> reports;

  _ReportCluster({required this.center, required this.reports});
}

class _ReportMarker extends StatelessWidget {
  final CityReport report;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ReportMarker({
    required this.report,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,

      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,

          child: Container(
            width: selected ? AppSizes.size24 : AppSizes.size16,

            height: selected ? AppSizes.size24 : AppSizes.size16,

            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,

              border: Border.all(color: AppColors.white, width: AppSizes.size3),

              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.18),
                  blurRadius: AppSizes.size5,
                ),
              ],
            ),
          ),
        ),

        if (selected)
          Positioned(
            top: AppSizes.size44,

            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),

                decoration: BoxDecoration(
                  color: AppColors.white,

                  borderRadius: BorderRadius.circular(AppRadius.radius14),

                  border: Border.all(color: AppColors.border),
                ),

                child: Text(
                  report.id,

                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ClusterMarker extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _ClusterMarker({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,

        child: Container(
          width: AppSizes.size42,
          height: AppSizes.size42,

          alignment: Alignment.center,

          decoration: BoxDecoration(
            color: AppColors.navy,
            shape: BoxShape.circle,

            border: Border.all(color: AppColors.white, width: AppSizes.size3),

            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.18),

                blurRadius: AppSizes.size5,
              ),
            ],
          ),

          child: Text(
            count.toString(),

            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _MapZoomControls extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _MapZoomControls({required this.onZoomIn, required this.onZoomOut});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 2,

      borderRadius: BorderRadius.circular(AppRadius.radius14),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          IconButton(
            onPressed: onZoomIn,

            icon: const Icon(Icons.add, color: AppColors.navy),
          ),

          const SizedBox(
            width: AppSizes.size31,

            child: Divider(height: AppSpacing.none, color: AppColors.border),
          ),

          IconButton(
            onPressed: onZoomOut,

            icon: const Icon(Icons.remove, color: AppColors.navy),
          ),
        ],
      ),
    );
  }
}
