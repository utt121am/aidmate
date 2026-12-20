import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../domain/chat_message.dart';

abstract class AiRepository {
  Future<AiReply> ask({required String prompt, String? conversationId});
}

class _DemoTopicRule {
  const _DemoTopicRule({
    required this.keywords,
    required this.text,
    this.urgency = AiUrgency.normal,
    this.guideId,
    this.guideTitle,
    this.suggestHospital = false,
    this.suggestLab = false,
  });

  final List<String> keywords;
  final String text;
  final AiUrgency urgency;
  final String? guideId;
  final String? guideTitle;
  final bool suggestHospital;
  final bool suggestLab;
}

class MockAiRepository implements AiRepository {
  static const _rules = <_DemoTopicRule>[
    _DemoTopicRule(
      keywords: ['blood test', 'blood report', 'lab', 'x-ray', 'xray', 'ecg', 'mri', 'ultrasound', 'pathology', 'urine test', 'thyroid', 'diabetes test', 'diagnostic'],
      text:
          'Sample demo response (not medical advice): You can search for nearby diagnostic labs and imaging centers using the Diagnostic Labs finder (GPS or manual area search in Google Maps).',
      suggestLab: true,
    ),
    _DemoTopicRule(
      keywords: ['chest pain', 'heart attack', 'heart pain', 'chest tight', 'cardiac'],
      text:
          'Sample demo response (not medical advice): Sudden chest pain or pressure can be serious. If this is happening now, contact emergency services immediately (112 in India) and do not wait. This app cannot assess heart conditions.',
      urgency: AiUrgency.urgent,
      guideId: 'chest_pain',
      guideTitle: 'Chest Pain',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['stroke', 'slurred', 'face droop', 'arm weak', 'paralys'],
      text:
          'Sample demo response (not medical advice): Sudden speech, face, or arm weakness needs urgent medical help. Call emergency services (112 in India) right away and note the time symptoms began.',
      urgency: AiUrgency.urgent,
      guideId: 'stroke_signs',
      guideTitle: 'Stroke Alert',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['chok', 'swallow', 'airway'],
      text:
          'Sample demo response (not medical advice): If someone cannot breathe, cough, or speak, contact emergency services immediately (112 in India). This app cannot assess severity or give treatment instructions.',
      urgency: AiUrgency.urgent,
      guideId: 'choking',
      guideTitle: 'Choking',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['drown', 'underwater', 'submerg'],
      text:
          'Sample demo response (not medical advice): Call emergency services (112 in India) immediately for water rescue emergencies. Do not enter unsafe water beyond your training.',
      urgency: AiUrgency.urgent,
      guideId: 'drowning',
      guideTitle: 'Drowning',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['electric', 'electrocut', 'shock'],
      text:
          'Sample demo response (not medical advice): Do not touch the person while still connected to electricity. Contact emergency services (112 in India) immediately for safe rescue.',
      urgency: AiUrgency.urgent,
      guideId: 'electric_shock',
      guideTitle: 'Electric Shock',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['poison', 'chemical', 'swallowed pill', 'ingest', 'toxic'],
      text:
          'Sample demo response (not medical advice): Keep yourself safe from hazardous substances or fumes and contact emergency services (112 in India) right away. Keep the container label if safe.',
      urgency: AiUrgency.urgent,
      guideId: 'poisoning',
      guideTitle: 'Suspected Poisoning',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['gas leak', 'smoke', 'carbon monoxide', 'fume'],
      text:
          'Sample demo response (not medical advice): If safe to exit, move everyone to open fresh air and call emergency services (112 in India) from outside.',
      urgency: AiUrgency.urgent,
      guideId: 'gas_leak',
      guideTitle: 'Gas / Smoke Exposure',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['snake'],
      text:
          'Sample demo response (not medical advice): Keep the person calm and still in a safe place and contact emergency services (112 in India) immediately for professional care.',
      urgency: AiUrgency.urgent,
      guideId: 'snake',
      guideTitle: 'Snake Bite',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['dog bite', 'animal bite', 'cat bite', 'monkey bite', 'bitten'],
      text:
          'Sample demo response (not medical advice): Move safely away from the animal and seek prompt medical evaluation at a nearby hospital or clinic.',
      guideId: 'animal_bite',
      guideTitle: 'Animal Bite',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['bee', 'wasp', 'sting', 'insect'],
      text:
          'Sample demo response (not medical advice): Move away from the stinging insect area. If breathing trouble or rapid swelling appears, call 112 (India) immediately.',
      guideId: 'insect_sting',
      guideTitle: 'Insect Sting',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['allerg', 'anaphylax', 'swelling throat', 'hives'],
      text:
          'Sample demo response (not medical advice): Sudden allergic reactions with breathing difficulty or swelling need urgent medical help. Contact emergency services (112 in India) right away.',
      urgency: AiUrgency.urgent,
      guideId: 'allergic_reaction',
      guideTitle: 'Severe Allergy',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['seizur', 'convuls', 'epilep', 'fits'],
      text:
          'Sample demo response (not medical advice): Clear nearby hard or sharp objects if safe and contact emergency services (112 in India) for medical evaluation.',
      urgency: AiUrgency.urgent,
      guideId: 'seizure',
      guideTitle: 'Seizure',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['bleed', 'blood', 'cut', 'wound'],
      text:
          'Sample demo response (not medical advice): Stay safe, keep the person calm, and contact emergency services (112 in India) if bleeding is severe or you are unsure. Open the demo Bleeding guide for placeholder details.',
      urgency: AiUrgency.urgent,
      guideId: 'bleeding',
      guideTitle: 'Bleeding',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['burn', 'scald', 'fire', 'hot water'],
      text:
          'Sample demo response (not medical advice): Move away from the heat source if safe and seek professional medical help. Open the demo Burns topic card below. This is not medical instruction.',
      guideId: 'burns',
      guideTitle: 'Burns',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['fracture', 'broken bone', 'sprain', 'twist ankle'],
      text:
          'Sample demo response (not medical advice): Avoid moving the injured area unnecessarily and arrange professional medical evaluation.',
      guideId: 'fracture',
      guideTitle: 'Fracture / Sprain',
      suggestHospital: true,
      suggestLab: true,
    ),
    _DemoTopicRule(
      keywords: ['head injur', 'hit head', 'concussion'],
      text:
          'Sample demo response (not medical advice): Contact emergency services (112 in India) immediately if the person is unconscious, confused, or vomiting after a head impact.',
      urgency: AiUrgency.urgent,
      guideId: 'head_injury',
      guideTitle: 'Head Injury',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['accident', 'crash', 'collision', 'road'],
      text:
          'Sample demo response (not medical advice): Stay alert for traffic safety first and call 112 (India) immediately with the location details.',
      urgency: AiUrgency.urgent,
      guideId: 'road_accident',
      guideTitle: 'Road Accident',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['asthma', 'inhaler', 'wheez'],
      text:
          'Sample demo response (not medical advice): Help the person stay calm and seated comfortably, and seek urgent medical help if breathing does not improve.',
      urgency: AiUrgency.urgent,
      guideId: 'asthma_attack',
      guideTitle: 'Asthma Flare-Up',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['breath', 'shortness of breath', 'suffocat'],
      text:
          'Sample demo response (not medical advice): Keep the environment calm and ventilated, and contact emergency services (112 in India) immediately if severe.',
      urgency: AiUrgency.urgent,
      guideId: 'breathing_difficulty',
      guideTitle: 'Breathing Trouble',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['heat', 'sunstroke', 'dehydrat'],
      text:
          'Sample demo response (not medical advice): Move to a cooler, shaded area if possible and contact emergency services for severe symptoms.',
      guideId: 'heat',
      guideTitle: 'Heat Illness',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['faint', 'dizzy', 'unconscious', 'collaps'],
      text:
          'Sample demo response (not medical advice): Make the surrounding area safe and get medical help (112 in India) if the person does not recover quickly.',
      guideId: 'fainting',
      guideTitle: 'Fainting',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['fever', 'temperature'],
      text:
          'Sample demo response (not medical advice): Keep the person resting comfortably and seek professional medical advice if fever is high, persistent, or paired with alarming symptoms.',
      guideId: 'high_fever',
      guideTitle: 'High Fever',
      suggestHospital: true,
      suggestLab: true,
    ),
    _DemoTopicRule(
      keywords: ['pregnan', 'matern', 'labor', 'delivery'],
      text:
          'Sample demo response (not medical advice): Keep the person calm and resting safely, and contact emergency services (112 in India) or a maternity hospital immediately.',
      urgency: AiUrgency.urgent,
      guideId: 'pregnancy_alert',
      guideTitle: 'Pregnancy Alert',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['child', 'baby', 'infant', 'kid'],
      text:
          'Sample demo response (not medical advice): Stay calm, keep the child safe, and contact emergency services (112 in India) immediately for urgent concerns.',
      urgency: AiUrgency.urgent,
      guideId: 'child_emergency',
      guideTitle: 'Child Emergency',
      suggestHospital: true,
    ),
    _DemoTopicRule(
      keywords: ['hospital', 'clinic', 'doctor', 'ambulance', 'nearest'],
      text:
          'Sample demo response (not medical advice): Tap Nearest hospital below to open Google Maps using your GPS coordinates or area name. In a life-threatening emergency, call 112 (India) directly.',
      suggestHospital: true,
    ),
  ];

  @override
  Future<AiReply> ask({required String prompt, String? conversationId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final lower = prompt.trim().toLowerCase();
    final convId = conversationId ?? 'demo-conversation';

    for (final rule in _rules) {
      if (rule.keywords.any(lower.contains)) {
        return AiReply(
          text: rule.text,
          urgency: rule.urgency,
          conversationId: convId,
          relatedGuideId: rule.guideId,
          relatedGuideTitle: rule.guideTitle,
          suggestHospital: rule.suggestHospital,
          suggestLab: rule.suggestLab,
          isDemo: true,
        );
      }
    }

    return AiReply(
      text:
          'Sample demo response (not medical advice): I can help you jump to demo first-aid categories, emergency calling (112 in India), nearby hospitals, or diagnostic test labs. Try asking about bleeding, burns, choking, chest pain, snake bite, nearest hospital, or blood test labs. A medically reviewed AI backend will be connected later.',
      conversationId: convId,
      suggestHospital: true,
      suggestLab: true,
      isDemo: true,
    );
  }
}

class RemoteAiRepository implements AiRepository {
  RemoteAiRepository(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<AiReply> ask({required String prompt, String? conversationId}) async {
    try {
      var activeId = conversationId;
      if (activeId == null || activeId.isEmpty) {
        final createRes = await _apiClient.dio.post<Map<String, dynamic>>(
          ApiEndpoints.aiConversations,
          data: const {'channel': 'mobile'},
        );
        activeId = createRes.data?['id']?.toString();
        if (activeId == null || activeId.isEmpty) {
          throw const AppException('Could not start an assistant conversation.');
        }
      }

      final msgRes = await _apiClient.dio.post<Map<String, dynamic>>(
        ApiEndpoints.aiMessages(activeId),
        data: {'message': prompt},
      );
      final data = msgRes.data ?? const <String, dynamic>{};
      final text = (data['reply'] ?? data['message'] ?? '').toString().trim();
      if (text.isEmpty) {
        throw const AppException('Assistant returned an empty response.');
      }
      final urgentFlag = data['urgent'] == true || data['urgency']?.toString().toLowerCase() == 'urgent';
      return AiReply(
        text: text,
        urgency: urgentFlag ? AiUrgency.urgent : AiUrgency.normal,
        conversationId: activeId,
        relatedGuideId: data['relatedGuideId']?.toString(),
        relatedGuideTitle: data['relatedGuideTitle']?.toString(),
        suggestHospital: data['suggestHospital'] == true,
        suggestLab: data['suggestLab'] == true,
        isDemo: false,
      );
    } catch (e) {
      _apiClient.mapError(e);
    }
  }
}
