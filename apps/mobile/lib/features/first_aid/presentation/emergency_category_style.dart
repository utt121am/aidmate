import 'package:flutter/material.dart';

class EmergencyCategoryStyle {
  const EmergencyCategoryStyle({
    required this.category,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.lightBg,
    required this.border,
  });

  final String category;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color lightBg;
  final Color border;
}

class QuickSymptomShortcut {
  const QuickSymptomShortcut({
    required this.guideId,
    required this.label,
    required this.category,
    required this.icon,
    this.isUrgent = false,
  });

  final String guideId;
  final String label;
  final String category;
  final IconData icon;
  final bool isUrgent;
}

const List<EmergencyCategoryStyle> emergencyCategoryStyles = [
  EmergencyCategoryStyle(
    category: 'Injury',
    subtitle: 'Bleeding, burns, trauma',
    icon: Icons.healing_rounded,
    color: Color(0xFFE11D48),
    lightBg: Color(0xFFFFF1F2),
    border: Color(0xFFFECDD3),
  ),
  EmergencyCategoryStyle(
    category: 'Breathing',
    subtitle: 'Choking, asthma, breathlessness',
    icon: Icons.air_rounded,
    color: Color(0xFF2563EB),
    lightBg: Color(0xFFEFF6FF),
    border: Color(0xFFBFDBFE),
  ),
  EmergencyCategoryStyle(
    category: 'Heart & Neuro',
    subtitle: 'Chest pain, stroke, seizure',
    icon: Icons.monitor_heart_outlined,
    color: Color(0xFFBE123C),
    lightBg: Color(0xFFFFF1F2),
    border: Color(0xFFFDA4AF),
  ),
  EmergencyCategoryStyle(
    category: 'Environment',
    subtitle: 'Heat, shock, drowning',
    icon: Icons.wb_sunny_outlined,
    color: Color(0xFFD97706),
    lightBg: Color(0xFFFFFBEB),
    border: Color(0xFFFDE68A),
  ),
  EmergencyCategoryStyle(
    category: 'Bite/Sting',
    subtitle: 'Snake, animal, insect',
    icon: Icons.pest_control_outlined,
    color: Color(0xFF7C3AED),
    lightBg: Color(0xFFF5F3FF),
    border: Color(0xFFDDD6FE),
  ),
  EmergencyCategoryStyle(
    category: 'Poisoning',
    subtitle: 'Poison, gas, smoke',
    icon: Icons.science_outlined,
    color: Color(0xFF0F766E),
    lightBg: Color(0xFFF0FDFA),
    border: Color(0xFF99F6E4),
  ),
  EmergencyCategoryStyle(
    category: 'General',
    subtitle: 'Fainting, allergy, fever',
    icon: Icons.medical_information_outlined,
    color: Color(0xFF059669),
    lightBg: Color(0xFFECFDF5),
    border: Color(0xFFA7F3D0),
  ),
  EmergencyCategoryStyle(
    category: 'Maternal & Child',
    subtitle: 'Child & pregnancy alerts',
    icon: Icons.child_care_rounded,
    color: Color(0xFFDB2777),
    lightBg: Color(0xFFFDF2F8),
    border: Color(0xFFFBCFE8),
  ),
];

const List<QuickSymptomShortcut> quickSymptomShortcuts = [
  QuickSymptomShortcut(
    guideId: 'chest_pain',
    label: 'Chest Pain',
    category: 'Heart & Neuro',
    icon: Icons.monitor_heart_rounded,
    isUrgent: true,
  ),
  QuickSymptomShortcut(
    guideId: 'bleeding',
    label: 'Bleeding',
    category: 'Injury',
    icon: Icons.water_drop_rounded,
    isUrgent: true,
  ),
  QuickSymptomShortcut(
    guideId: 'choking',
    label: 'Choking',
    category: 'Breathing',
    icon: Icons.air_rounded,
    isUrgent: true,
  ),
  QuickSymptomShortcut(
    guideId: 'stroke_signs',
    label: 'Stroke Alert',
    category: 'Heart & Neuro',
    icon: Icons.psychology_outlined,
    isUrgent: true,
  ),
  QuickSymptomShortcut(
    guideId: 'snake',
    label: 'Snake Bite',
    category: 'Bite/Sting',
    icon: Icons.pest_control_rounded,
    isUrgent: true,
  ),
  QuickSymptomShortcut(
    guideId: 'burns',
    label: 'Burns',
    category: 'Injury',
    icon: Icons.local_fire_department_rounded,
  ),
  QuickSymptomShortcut(
    guideId: 'seizure',
    label: 'Seizure',
    category: 'Heart & Neuro',
    icon: Icons.bolt_rounded,
    isUrgent: true,
  ),
  QuickSymptomShortcut(
    guideId: 'allergic_reaction',
    label: 'Severe Allergy',
    category: 'General',
    icon: Icons.coronavirus_outlined,
    isUrgent: true,
  ),
];

const Set<String> _criticalTopicIds = {
  'bleeding',
  'head_injury',
  'road_accident',
  'choking',
  'breathing_difficulty',
  'chest_pain',
  'stroke_signs',
  'seizure',
  'electric_shock',
  'drowning',
  'snake',
  'poisoning',
  'gas_leak',
  'allergic_reaction',
  'child_emergency',
  'pregnancy_alert',
};

EmergencyCategoryStyle styleForEmergencyCategory(String category) {
  for (final s in emergencyCategoryStyles) {
    if (s.category == category) return s;
  }
  return emergencyCategoryStyles[6]; // General fallback
}

bool isCriticalEmergencyTopic(String guideId) => _criticalTopicIds.contains(guideId);
