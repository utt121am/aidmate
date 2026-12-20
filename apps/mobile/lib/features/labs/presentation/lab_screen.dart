import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/location_permission_service.dart';
import '../../../core/widgets/animated_scroll_effects.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../shared/providers/app_providers.dart';
import '../domain/diagnostic_lab.dart';

Future<void> _openExternalUri(BuildContext context, Uri uri, String errorMessage) async {
  try {
    var ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      ok = await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }
}

Uri _nearestLabsMapsUri({double? lat, double? lng, String? areaQuery}) {
  if (lat != null && lng != null) {
    return Uri.https(
      'www.google.com',
      '/maps/search/diagnostic+lab/@${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)},14z',
    );
  }
  final area = (areaQuery ?? '').trim();
  if (area.isNotEmpty) {
    return Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': 'diagnostic lab near $area'});
  }
  return Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': 'diagnostic lab near me'});
}

class LabScreen extends ConsumerStatefulWidget {
  const LabScreen({super.key});
  @override
  ConsumerState<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends ConsumerState<LabScreen> {
  final _searchController = TextEditingController();
  final _locationService = const LocationPermissionService();
  String _query = '';
  String _selectedTest = 'All';
  String? _locationStatus;
  bool _requestingLocation = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _findNearestWithGps({bool openMaps = false}) async {
    setState(() => _requestingLocation = true);
    final result = await _locationService.requestAndGetLocation();
    if (!mounted) return;

    final pos = result.position;
    if (result.granted && pos != null) {
      ref.read(userLocationProvider.notifier).state = UserLocationState(
        latitude: pos.latitude,
        longitude: pos.longitude,
        label: 'Current GPS location',
        isGps: true,
      );
      setState(() {
        _requestingLocation = false;
        _locationStatus = 'Location ready (${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}). Tap below to view real nearby diagnostic labs in Maps.';
      });
      if (openMaps) {
        await _openExternalUri(
          context,
          _nearestLabsMapsUri(lat: pos.latitude, lng: pos.longitude),
          'Could not open Maps on this device.',
        );
      }
      return;
    }

    setState(() {
      _requestingLocation = false;
      _locationStatus = result.message;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message)));
  }

  Future<void> _openMapsForCurrentOrArea() async {
    final saved = ref.read(userLocationProvider);
    final typed = _query.trim();
    final uri = _nearestLabsMapsUri(
      lat: saved?.latitude,
      lng: saved?.longitude,
      areaQuery: typed.isNotEmpty ? typed : saved?.label,
    );
    await _openExternalUri(context, uri, 'Could not open Maps on this device.');
  }

  Future<void> _callEmergency() async {
    await _openExternalUri(
      context,
      Uri(scheme: 'tel', path: AppConstants.emergencyNumber),
      'Could not open the phone dialer on this device.',
    );
  }

  void _showManualLocationSheet(BuildContext context) {
    final l10n = context.l10n;
    final current = ref.read(userLocationProvider);
    final controller = TextEditingController(
      text: (current != null && !current.isGps) ? (current.label ?? '') : '',
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.t('useMyLocation'), style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Allow GPS to search near your current spot, or type your area/city to open nearby diagnostic labs in Maps.',
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            AidMatePrimaryButton(
              label: 'Use GPS & open Maps',
              icon: Icons.my_location_rounded,
              onPressed: () async {
                Navigator.pop(sheetContext);
                await _findNearestWithGps(openMaps: true);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.t('manualLocation'),
                hintText: 'e.g. Salt Lake, Kolkata',
                prefixIcon: const Icon(Icons.edit_location_alt_outlined),
              ),
            ),
            const SizedBox(height: 12),
            AidMateSecondaryButton(
              label: 'Save & find in Maps',
              icon: Icons.map_outlined,
              onPressed: () async {
                final text = controller.text.trim();
                Navigator.pop(sheetContext);
                if (text.isEmpty) return;
                ref.read(userLocationProvider.notifier).state = UserLocationState(
                  label: text,
                  isGps: false,
                );
                if (!mounted) return;
                setState(() {
                  _locationStatus = 'Area set to "$text". Opening nearby diagnostic labs in Maps.';
                });
                await _openExternalUri(
                  this.context,
                  _nearestLabsMapsUri(areaQuery: text),
                  'Could not open Maps on this device.',
                );
              },
            ),
          ],
        ),
      ),
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labsAsync = ref.watch(labsProvider);
    final savedLocation = ref.watch(userLocationProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('labFinder'))),
      body: SafeArea(
        child: AnimatedScrollEffects(
          accentColors: const [Color(0xFF0F766E), Color(0xFF7C3AED), Color(0xFF2563EB)],
          child: AidMateRefreshIndicator(
            color: const Color(0xFF0F766E),
            onRefresh: () async {
              ref.invalidate(labsProvider);
              await ref.read(labsProvider.future).catchError((_) => const <DiagnosticLab>[]);
            },
            child: ListView(
              physics: aidMateRefreshPhysics,
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
            // Nearest diagnostic lab GPS + Maps hero panel
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [Color(0xFF143836), Color(0xFF1D2442)]
                      : const [Color(0xFFE6FFFA), Color(0xFFF3F0FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(
                  color: isDark ? const Color(0xFF285F5B) : const Color(0xFF99F6E4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? AppColors.darkShadow : const Color(0x140F766E),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF164E4A) : const Color(0xFFCCFBF1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.biotech_rounded,
                          color: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Find nearest test lab', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              savedLocation?.hasAnyLocation == true
                                  ? savedLocation!.label ?? 'Location ready'
                                  : 'Uses your GPS or area to search real diagnostic labs in Maps.',
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AidMatePrimaryButton(
                    label: _requestingLocation
                        ? 'Checking GPS...'
                        : (savedLocation?.hasCoordinates == true
                            ? 'Open nearest labs in Maps'
                            : 'Find nearest lab (GPS)'),
                    icon: savedLocation?.hasCoordinates == true
                        ? Icons.map_rounded
                        : Icons.my_location_rounded,
                    isLoading: _requestingLocation,
                    onPressed: _requestingLocation
                        ? null
                        : () {
                            if (savedLocation?.hasCoordinates == true) {
                              _openMapsForCurrentOrArea();
                            } else {
                              _findNearestWithGps(openMaps: true);
                            }
                          },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showManualLocationSheet(context),
                          icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
                          label: const Text('Enter area'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _callEmergency,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? AppColors.darkEmergency : AppColors.emergency,
                            side: BorderSide(
                              color: isDark ? const Color(0xFF6B2A30) : const Color(0xFFFCA5A5),
                            ),
                          ),
                          icon: const Icon(Icons.call_rounded, size: 18),
                          label: const Text('Call 112'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
            if (_locationStatus != null) ...[
              const SizedBox(height: 12),
              InfoBanner(message: _locationStatus!, icon: Icons.location_on_outlined),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.t('searchLabs'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.trim().isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Clear search',
                      ),
              ),
            ),
            if (_query.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _openMapsForCurrentOrArea,
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text('Search "${_query.trim()}" in Google Maps'),
              ),
            ],
            const SizedBox(height: 18),
            const InfoBanner(
              message: 'Listings below are sample placeholders only. Test prices, availability, and opening hours are not shown.',
              icon: Icons.science_outlined,
              color: Color(0xFF9A5A00),
              background: Color(0xFFFFF8EF),
            ),
            const SizedBox(height: 18),
            SectionHeader(
              title: l10n.t('nearbyLabs'),
              subtitle: 'Sample diagnostic labs for preview. Use Maps above for live search.',
            ),
            const SizedBox(height: 12),
            labsAsync.when(
              loading: () => const Column(
                children: [LoadingSkeleton(height: 140), SizedBox(height: 12), LoadingSkeleton(height: 140)],
              ),
              error: (e, _) => ErrorStateCard(
                message: e.toString(),
                onRetry: () => ref.invalidate(labsProvider),
              ),
              data: (items) {
                final testFilters = <String>{'All', 'Home sample'};
                for (final lab in items) {
                  testFilters.addAll(lab.tests);
                }
                final q = _query.trim().toLowerCase();
                final filtered = items.where((lab) {
                  final matchesQuery = q.isEmpty ||
                      lab.name.toLowerCase().contains(q) ||
                      lab.address.toLowerCase().contains(q) ||
                      lab.tests.any((t) => t.toLowerCase().contains(q));
                  final matchesTest = _selectedTest == 'All' ||
                      (_selectedTest == 'Home sample'
                          ? lab.homeCollection
                          : lab.tests.contains(_selectedTest));
                  return matchesQuery && matchesTest;
                }).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: testFilters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final filter = testFilters.elementAt(index);
                          return ChoiceChip(
                            label: Text(filter),
                            selected: _selectedTest == filter,
                            onSelected: (_) => setState(() => _selectedTest = filter),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      const EmptyState(
                        title: 'No sample labs found',
                        message: 'Try a different test filter, or tap "Find nearest lab (GPS)" above to search live in Maps.',
                        icon: Icons.biotech_outlined,
                      )
                    else
                      ...filtered.asMap().entries.map((entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _LabCard(lab: entry.value)
                                .animate(delay: (entry.key * 55).ms)
                                .fadeIn(duration: 280.ms)
                                .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                          )),
                  ],
                );
              },
            ),
          ],
        ),
        ),
      ),
    ),
    );
  }
}

class _LabCard extends StatelessWidget {
  const _LabCard({required this.lab});
  final DiagnosticLab lab;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tealFg = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0F766E);
    final tealBg = isDark ? const Color(0xFF164E4A) : const Color(0xFFCCFBF1);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: tealBg, borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.biotech_rounded, color: tealFg),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(lab.name, style: Theme.of(context).textTheme.titleSmall)),
              const SizedBox(width: 8),
              const DemoPill(label: 'Sample data'),
            ],
          ),
          const SizedBox(height: 10),
          Text(lab.address, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _LabMetaChip(icon: Icons.phone_outlined, label: lab.phone),
              _LabMetaChip(icon: Icons.social_distance_outlined, label: lab.distanceLabel),
              _LabMetaChip(icon: Icons.schedule_outlined, label: lab.openStatus),
              if (lab.homeCollection)
                _LabMetaChip(
                  icon: Icons.home_outlined,
                  label: 'Home sample (sample)',
                  iconColor: tealFg,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: lab.tests
                .map((t) => Chip(label: Text(t), visualDensity: VisualDensity.compact))
                .toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openExternalUri(
                    context,
                    Uri(scheme: 'tel', path: lab.phone.replaceAll(' ', '')),
                    'Could not open the phone dialer.',
                  ),
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Call'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final query = lab.isSample
                        ? 'diagnostic lab near me'
                        : '${lab.name}, ${lab.address}';
                    _openExternalUri(
                      context,
                      Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query}),
                      'Could not open Maps on this device.',
                    );
                  },
                  icon: const Icon(Icons.directions_outlined),
                  label: Text(lab.isSample ? 'Find in Maps' : 'Directions'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabMetaChip extends StatelessWidget {
  const _LabMetaChip({required this.icon, required this.label, this.iconColor});
  final IconData icon;
  final String label;
  final Color? iconColor;
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor ?? (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}
