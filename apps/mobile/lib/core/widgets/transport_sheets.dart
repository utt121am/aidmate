import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_buttons.dart';
import 'app_cards.dart';

Future<void> launchExternalSafe(
  BuildContext context,
  Uri uri,
  String errorMessage,
) async {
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

/// Shows an explicit ambulance calling sheet for India (108 / 102 / 112).
/// Never places calls automatically; launches the phone dialer on user tap.
void showCallAmbulanceSheet(BuildContext context) {
  const options = <(String number, String title, String subtitle, IconData icon, Color color)>[
    (
      '108',
      'Emergency Ambulance',
      '24×7 emergency medical response (India)',
      Icons.local_hospital_rounded,
      Color(0xFFDC2626),
    ),
    (
      '102',
      'Maternal & Child Ambulance',
      'Pregnancy, newborn & patient transport (India)',
      Icons.child_care_rounded,
      Color(0xFFDB2777),
    ),
    (
      '112',
      'National Emergency',
      'All-in-one ambulance, police & fire',
      Icons.emergency_rounded,
      Color(0xFFB91C1C),
    ),
  ];

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Call an ambulance', style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Opens your phone dialer. AidMate does not place the call for you.',
              style: Theme.of(sheetContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            ...options.map((opt) {
              final (number, title, subtitle, icon, color) = opt;
              final fg = isDark ? Color.lerp(color, Colors.white, 0.3)! : color;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await launchExternalSafe(
                        context,
                        Uri(scheme: 'tel', path: number),
                        'Could not open the phone dialer on this device.',
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: color.withValues(alpha: isDark ? 0.38 : 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: fg, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: Theme.of(sheetContext).textTheme.titleSmall),
                                Text(subtitle, style: Theme.of(sheetContext).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.call_rounded, size: 14, color: Colors.white),
                                const SizedBox(width: 4),
                                Text(
                                  number,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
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
              );
            }),
            const SizedBox(height: 6),
            AidMateSecondaryButton(
              label: 'Cancel',
              icon: Icons.close_rounded,
              onPressed: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      );
    },
  );
}

/// Shows an honest transport launcher sheet for Uber / Rapido to reach a hospital.
void showBookRideSheet(
  BuildContext context,
  WidgetRef ref, {
  String initialDestination = 'Nearest Hospital',
}) {
  final destController = TextEditingController(text: initialDestination);
  final savedLoc = ref.read(userLocationProvider);

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      final pickupLabel = savedLoc?.hasCoordinates == true
          ? '${savedLoc!.latitude!.toStringAsFixed(5)}, ${savedLoc.longitude!.toStringAsFixed(5)}'
          : (savedLoc?.label?.isNotEmpty == true ? savedLoc!.label! : 'Current location (set in app)');

      Uri uberUri() {
        final dest = destController.text.trim().isEmpty
            ? 'Nearest Hospital'
            : destController.text.trim();
        final params = <String, String>{
          'action': 'setPickup',
          'pickup': 'my_location',
          'dropoff[nickname]': dest,
          if (savedLoc?.hasCoordinates == true) ...{
            'pickup[latitude]': savedLoc!.latitude!.toStringAsFixed(6),
            'pickup[longitude]': savedLoc.longitude!.toStringAsFixed(6),
          },
        };
        return Uri.https('m.uber.com', '/ul/', params);
      }

      Uri rapidoUri() => Uri.https('www.rapido.bike', '/');

      return SingleChildScrollView(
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
            Text('Book a ride (Uber / Rapido)', style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 8),
            const InfoBanner(
              message: 'For life-threatening emergencies, call an ambulance (108 / 112) first. Use Uber or Rapido only for safe, non-critical hospital visits.',
              icon: Icons.warning_amber_rounded,
              color: Color(0xFF9A5A00),
              background: Color(0xFFFFF8EF),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: destController,
              decoration: const InputDecoration(
                labelText: 'Destination (hospital or clinic)',
                prefixIcon: Icon(Icons.local_hospital_outlined),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pickup: $pickupLabel',
              style: Theme.of(sheetContext).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),

            // Uber Button
            _RideProviderTile(
              title: 'Open Uber',
              subtitle: 'Pre-fills pickup & hospital drop-off in Uber app/web',
              badge: 'Cab / Auto',
              icon: Icons.directions_car_filled_rounded,
              accent: isDark ? const Color(0xFFE5E7EB) : const Color(0xFF111827),
              badgeBg: isDark ? const Color(0xFF27272A) : const Color(0xFFF3F4F6),
              onTap: () async {
                final uri = uberUri();
                Navigator.pop(sheetContext);
                await launchExternalSafe(
                  context,
                  uri,
                  'Could not open Uber on this device.',
                );
              },
            ),
            const SizedBox(height: 10),

            // Rapido Button
            _RideProviderTile(
              title: 'Open Rapido',
              subtitle: 'Opens Rapido app/web (paste copied destination)',
              badge: 'Bike / Auto',
              icon: Icons.two_wheeler_rounded,
              accent: isDark ? const Color(0xFFFACC15) : const Color(0xFFB45309),
              badgeBg: isDark ? const Color(0xFF3F3308) : const Color(0xFFFEF3C7),
              onTap: () async {
                final dest = destController.text.trim().isEmpty
                    ? 'Nearest Hospital'
                    : destController.text.trim();
                await Clipboard.setData(ClipboardData(text: dest));
                final uri = rapidoUri();
                if (sheetContext.mounted) Navigator.pop(sheetContext);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Copied "$dest" — paste it in Rapido.')),
                  );
                  await launchExternalSafe(
                    context,
                    uri,
                    'Could not open Rapido on this device.',
                  );
                }
              },
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final dest = destController.text.trim().isEmpty
                          ? 'Nearest Hospital'
                          : destController.text.trim();
                      final note = 'Pickup: $pickupLabel\nDrop-off: $dest';
                      await Clipboard.setData(ClipboardData(text: note));
                      HapticFeedback.selectionClick();
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pickup & destination copied.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text('Copy details'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      showCallAmbulanceSheet(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? AppColors.darkEmergency : AppColors.emergency,
                      side: BorderSide(
                        color: isDark ? const Color(0xFF6B2A30) : const Color(0xFFFCA5A5),
                      ),
                    ),
                    icon: const Icon(Icons.call_rounded, size: 17),
                    label: const Text('Call 108'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  ).whenComplete(destController.dispose);
}

class _RideProviderTile extends StatelessWidget {
  const _RideProviderTile({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.accent,
    required this.badgeBg,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color accent;
  final Color badgeBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkSurface : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accent.withValues(alpha: isDark ? 0.35 : 0.2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              color: accent,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.open_in_new_rounded, size: 18, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows an honest launcher sheet for popular Indian pharmacy / medicine apps
/// plus a live Google Maps search for the nearest open pharmacy.
void showOrderMedicinesSheet(
  BuildContext context,
  WidgetRef ref, {
  String initialQuery = '',
}) {
  final queryController = TextEditingController(text: initialQuery);
  final savedLoc = ref.read(userLocationProvider);

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;

      String currentQuery() => queryController.text.trim();

      Uri mapsPharmacyUri() {
        if (savedLoc?.hasCoordinates == true) {
          return Uri.https(
            'www.google.com',
            '/maps/search/pharmacy/@${savedLoc!.latitude!.toStringAsFixed(6)},${savedLoc.longitude!.toStringAsFixed(6)},14z',
          );
        }
        final area = (savedLoc?.label ?? '').trim();
        return Uri.https(
          'www.google.com',
          '/maps/search/',
          {'api': '1', 'query': area.isNotEmpty ? 'pharmacy near $area' : 'pharmacy near me'},
        );
      }

      final apps = <(
        String name,
        String subtitle,
        String badge,
        IconData icon,
        Color accent,
        Color lightBg,
        Color darkBg,
        Uri Function(String q) buildUri,
      )>[
        (
          'Tata 1mg',
          'Medicines, health essentials & lab bookings',
          'Pharmacy',
          Icons.medication_rounded,
          const Color(0xFFDC2626),
          const Color(0xFFFFF1F2),
          const Color(0xFF3A1A1D),
          (q) => q.isEmpty
              ? Uri.https('www.1mg.com', '/')
              : Uri.https('www.1mg.com', '/search/all', {'name': q}),
        ),
        (
          'PharmEasy',
          'Prescription, OTC medicines & wellness',
          'Delivery',
          Icons.local_pharmacy_rounded,
          const Color(0xFF0F766E),
          const Color(0xFFF0FDFA),
          const Color(0xFF133834),
          (q) => q.isEmpty
              ? Uri.https('pharmeasy.in', '/')
              : Uri.https('pharmeasy.in', '/search/all', {'name': q}),
        ),
        (
          'Apollo 24|7',
          'Apollo Pharmacy & daily healthcare essentials',
          '24×7',
          Icons.medical_services_rounded,
          const Color(0xFF0284C7),
          const Color(0xFFF0F9FF),
          const Color(0xFF123044),
          (q) => q.isEmpty
              ? Uri.https('www.apollopharmacy.in', '/')
              : Uri.https('www.apollopharmacy.in', '/search-medicines/${Uri.encodeComponent(q)}'),
        ),
        (
          'Netmeds',
          'Online pharmacy & healthcare products',
          'Meds',
          Icons.vaccines_rounded,
          const Color(0xFF059669),
          const Color(0xFFECFDF5),
          const Color(0xFF123529),
          (q) => q.isEmpty
              ? Uri.https('www.netmeds.com', '/')
              : Uri.https('www.netmeds.com', '/catalogsearch/result/${Uri.encodeComponent(q)}/all'),
        ),
        (
          'Truemeds',
          'Medicines & pharmacist-guided substitutes',
          'Savings',
          Icons.health_and_safety_rounded,
          const Color(0xFF7C3AED),
          const Color(0xFFF5F3FF),
          const Color(0xFF281D45),
          (q) => q.isEmpty
              ? Uri.https('www.truemeds.in', '/')
              : Uri.https('www.truemeds.in', '/search/${Uri.encodeComponent(q)}'),
        ),
        (
          'Amazon Pharmacy',
          'Health supplies, first-aid kits & OTC care',
          'Essentials',
          Icons.shopping_bag_rounded,
          const Color(0xFFD97706),
          const Color(0xFFFFFBEB),
          const Color(0xFF3A280E),
          (q) => Uri.https(
                'www.amazon.in',
                '/s',
                {'k': q.isEmpty ? 'first aid kit' : q, 'i': 'hpc'},
              ),
        ),
      ];

      return SingleChildScrollView(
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
            Text('Order medicines & health items', style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 8),
            const InfoBanner(
              message: 'AidMate does not sell or recommend medicines. Always consult a qualified doctor or pharmacist. For emergencies, call 108 / 112 first.',
              icon: Icons.info_outline_rounded,
              color: Color(0xFF9A5A00),
              background: Color(0xFFFFF8EF),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: queryController,
              decoration: const InputDecoration(
                labelText: 'Search item (optional)',
                hintText: 'e.g. ORS, bandage, thermometer',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 14),
            ...apps.map((app) {
              final (name, subtitle, badge, icon, accent, lightBg, darkBg, buildUri) = app;
              final fg = isDark ? Color.lerp(accent, Colors.white, 0.28)! : accent;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _RideProviderTile(
                  title: name,
                  subtitle: subtitle,
                  badge: badge,
                  icon: icon,
                  accent: fg,
                  badgeBg: isDark ? darkBg : lightBg,
                  onTap: () async {
                    final q = currentQuery();
                    final uri = buildUri(q);
                    if (q.isNotEmpty) {
                      await Clipboard.setData(ClipboardData(text: q));
                    }
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                    if (context.mounted) {
                      await launchExternalSafe(
                        context,
                        uri,
                        'Could not open $name on this device.',
                      );
                    }
                  },
                ),
              );
            }),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final uri = mapsPharmacyUri();
                      Navigator.pop(sheetContext);
                      await launchExternalSafe(
                        context,
                        uri,
                        'Could not open Maps on this device.',
                      );
                    },
                    icon: const Icon(Icons.location_on_outlined, size: 17),
                    label: const Text('Nearest pharmacy'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      showCallAmbulanceSheet(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? AppColors.darkEmergency : AppColors.emergency,
                      side: BorderSide(
                        color: isDark ? const Color(0xFF6B2A30) : const Color(0xFFFCA5A5),
                      ),
                    ),
                    icon: const Icon(Icons.call_rounded, size: 17),
                    label: const Text('Call 108'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  ).whenComplete(queryController.dispose);
}

/// Shows an honest doctor appointment launcher sheet for India (Practo,
/// Apollo 24|7, Tata 1mg, eSanjeevani, Lybrate) plus live clinic search in Maps.
void showBookDoctorSheet(
  BuildContext context,
  WidgetRef ref, {
  String initialSpecialty = 'General Physician',
}) {
  const specialties = [
    'General Physician',
    'Pediatrician',
    'Cardiologist',
    'Gynecologist',
    'Orthopedic',
    'Dermatologist',
    'ENT',
    'Dentist',
  ];

  final queryController = TextEditingController();
  final savedLoc = ref.read(userLocationProvider);
  var selectedSpecialty = specialties.contains(initialSpecialty)
      ? initialSpecialty
      : specialties.first;

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (modalContext, setModalState) {
        final isDark = Theme.of(modalContext).brightness == Brightness.dark;

        String effectiveQuery() {
          final typed = queryController.text.trim();
          return typed.isNotEmpty ? typed : selectedSpecialty;
        }

        Uri mapsClinicUri() {
          final term = '${effectiveQuery()} clinic';
          if (savedLoc?.hasCoordinates == true) {
            return Uri.https(
              'www.google.com',
              '/maps/search/${Uri.encodeComponent(term)}/@${savedLoc!.latitude!.toStringAsFixed(6)},${savedLoc.longitude!.toStringAsFixed(6)},14z',
            );
          }
          final area = (savedLoc?.label ?? '').trim();
          return Uri.https(
            'www.google.com',
            '/maps/search/',
            {'api': '1', 'query': area.isNotEmpty ? '$term near $area' : '$term near me'},
          );
        }

        final platforms = <(
          String name,
          String subtitle,
          String badge,
          IconData icon,
          Color accent,
          Color lightBg,
          Color darkBg,
          Uri Function(String q) buildUri,
        )>[
          (
            'Practo',
            'In-clinic appointments & video consultations',
            'Clinic',
            Icons.event_available_rounded,
            const Color(0xFF2563EB),
            const Color(0xFFEFF6FF),
            const Color(0xFF172C4D),
            (q) => Uri.https(
                  'www.practo.com',
                  '/search/doctors',
                  {'results_type': 'doctor', 'q': q},
                ),
          ),
          (
            'Apollo 24|7 Doctors',
            'Online consults & Apollo hospital specialists',
            'Specialists',
            Icons.medical_information_rounded,
            const Color(0xFF0284C7),
            const Color(0xFFF0F9FF),
            const Color(0xFF123044),
            (_) => Uri.https('www.apollo247.com', '/specialties'),
          ),
          (
            'eSanjeevani (Govt.)',
            'Free national telemedicine service by MoHFW',
            'Free',
            Icons.verified_user_rounded,
            const Color(0xFF059669),
            const Color(0xFFECFDF5),
            const Color(0xFF123529),
            (_) => Uri.https('esanjeevani.mohfw.gov.in', '/'),
          ),
          (
            'Tata 1mg Consult',
            'Quick online doctor chat & follow-ups',
            'Online',
            Icons.video_call_rounded,
            const Color(0xFFDC2626),
            const Color(0xFFFFF1F2),
            const Color(0xFF3A1A1D),
            (_) => Uri.https('www.1mg.com', '/online-doctor-consultation'),
          ),
          (
            'Lybrate',
            'Find doctors & book clinic slots near you',
            'Doctors',
            Icons.person_search_rounded,
            const Color(0xFF7C3AED),
            const Color(0xFFF5F3FF),
            const Color(0xFF281D45),
            (q) => Uri.https('www.lybrate.com', '/search', {'find': q}),
          ),
        ];

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            MediaQuery.of(modalContext).viewInsets.bottom + AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Book doctor appointment', style: Theme.of(modalContext).textTheme.titleLarge),
              const SizedBox(height: 8),
              const InfoBanner(
                message: 'AidMate does not book appointments directly or guarantee availability. For emergencies, call 108 / 112 first.',
                icon: Icons.info_outline_rounded,
                color: Color(0xFF9A5A00),
                background: Color(0xFFFFF8EF),
              ),
              const SizedBox(height: 14),
              Text(
                'Choose specialty',
                style: Theme.of(modalContext).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: specialties.map((sp) {
                  final selected = selectedSpecialty == sp;
                  return ChoiceChip(
                    label: Text(sp),
                    selected: selected,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setModalState(() => selectedSpecialty = sp);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: queryController,
                decoration: InputDecoration(
                  labelText: 'Doctor name or symptom (optional)',
                  hintText: 'Defaults to $selectedSpecialty',
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 14),
              ...platforms.map((p) {
                final (name, subtitle, badge, icon, accent, lightBg, darkBg, buildUri) = p;
                final fg = isDark ? Color.lerp(accent, Colors.white, 0.28)! : accent;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RideProviderTile(
                    title: name,
                    subtitle: subtitle,
                    badge: badge,
                    icon: icon,
                    accent: fg,
                    badgeBg: isDark ? darkBg : lightBg,
                    onTap: () async {
                      final q = effectiveQuery();
                      final uri = buildUri(q);
                      await Clipboard.setData(ClipboardData(text: q));
                      if (modalContext.mounted) Navigator.pop(modalContext);
                      if (context.mounted) {
                        await launchExternalSafe(
                          context,
                          uri,
                          'Could not open $name on this device.',
                        );
                      }
                    },
                  ),
                );
              }),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final uri = mapsClinicUri();
                        Navigator.pop(modalContext);
                        await launchExternalSafe(
                          context,
                          uri,
                          'Could not open Maps on this device.',
                        );
                      },
                      icon: const Icon(Icons.location_on_outlined, size: 17),
                      label: const Text('Nearest clinic'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(modalContext);
                        showCallAmbulanceSheet(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? AppColors.darkEmergency : AppColors.emergency,
                        side: BorderSide(
                          color: isDark ? const Color(0xFF6B2A30) : const Color(0xFFFCA5A5),
                        ),
                      ),
                      icon: const Icon(Icons.call_rounded, size: 17),
                      label: const Text('Call 108'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  ).whenComplete(queryController.dispose);
}
