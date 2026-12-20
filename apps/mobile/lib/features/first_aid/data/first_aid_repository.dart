import '../domain/first_aid_guide.dart';

abstract class FirstAidRepository {
  Future<List<FirstAidGuide>> getGuides();
}

class MockFirstAidRepository implements FirstAidRepository {
  static const _demoWarning =
      'Demo content — not medical instructions. In an emergency, contact professional help immediately.';
  static const _reviewedBy = 'Pending medical review';
  static const _reviewedAt = 'Not reviewed';
  static const _sourceName = 'Sample placeholder source';

  static const _defaultRedFlags = [
    'Difficulty breathing, gasping, or unable to speak clearly.',
    'Sudden unresponsiveness, extreme confusion, or collapse.',
    'Symptoms getting rapidly worse or lasting longer than expected.',
    'Whenever you are unsure how serious the situation is — call 112 (India).',
  ];

  static const _defaultDispatcherInfo = [
    'Your exact address, floor/unit, and nearest landmark.',
    'What happened and roughly when symptoms started.',
    'How many people need help and their approximate age.',
    'Whether the person is awake and breathing normally.',
    'A callback phone number in case the call drops.',
  ];

  static const _defaultWhileWaiting = [
    'Stay on the line with the 112 operator until they tell you it is okay to hang up.',
    'Keep the entrance gate, door, or hallway clear for responders if safe.',
    'Watch for any change in alertness or breathing and tell responders when they arrive.',
    'Try to keep the surrounding area calm and free of unnecessary crowds.',
  ];

  static const _defaultItemsHandy = [
    'Charged phone with location details ready.',
    'The person’s ID, allergy info, or list of regular medicines (if easily available).',
    'Torch or phone light if it is dark outside so responders can spot you.',
    'A close family member or emergency contact number to notify when safe.',
  ];

  static List<String> _defaultDosForCategory(String category) {
    switch (category) {
      case 'Injury':
        return const [
          'Check that the scene is safe before approaching (demo placeholder).',
          'Stay calm and reassure the person while getting professional help.',
          'Call 112 (India) for severe injury, impact, or heavy bleeding.',
          'Note how and when the injury occurred to tell medical responders.',
        ];
      case 'Breathing':
        return const [
          'Ensure the surrounding space is calm and well-ventilated (demo placeholder).',
          'Call 112 (India) immediately if breathing seems difficult or noisy.',
          'Help keep the person upright and comfortable if safe to do so.',
          'Ask a bystander to unlock the door or guide responders if available.',
        ];
      case 'Heart & Neuro':
        return const [
          'Encourage the person to stop moving and rest safely (demo placeholder).',
          'Write down or remember the exact time symptoms started.',
          'Call 112 (India) right away — rapid professional evaluation matters.',
          'Keep the person supervised and calm until trained help arrives.',
        ];
      case 'Environment':
        return const [
          'Prioritize your own safety from heat, water, or electricity first (demo placeholder).',
          'Move to a safer surrounding area only if there is no hazard to you.',
          'Call 112 (India) immediately for severe exposure or collapse.',
          'Tell responders exactly what environmental hazard is present.',
        ];
      case 'Bite/Sting':
        return const [
          'Move safely away from the animal, snake, or insect area (demo placeholder).',
          'Keep the person calm, still, and reassured while arranging medical care.',
          'Call 112 (India) right away for suspected snake bites or severe reactions.',
          'Note the approximate time of the bite/sting and description from a safe distance.',
        ];
      case 'Poisoning':
        return const [
          'Move away from fumes, smoke, or hazardous spills if safe (demo placeholder).',
          'Call 112 (India) immediately from a safe location.',
          'Keep the product name or container label nearby for responders if safe to do so.',
          'Tell responders what substance may be involved and when exposure happened.',
        ];
      case 'Maternal & Child':
        return const [
          'Stay calm and reassure the person or caregiver (demo placeholder).',
          'Call 112 (India) or a hospital emergency line right away if worried.',
          'Gather basic details (age, pregnancy stage, known conditions) if easily available.',
          'Stay nearby and monitor closely until qualified medical help arrives.',
        ];
      default:
        return const [
          'Make sure you and the surrounding area are safe first (demo placeholder).',
          'Stay calm and speak reassuringly to the person.',
          'Call 112 (India) whenever symptoms seem sudden, severe, or unclear.',
          'Keep track of when symptoms started to share with medical staff.',
        ];
    }
  }

  static List<String> _defaultDontsForCategory(String category) {
    switch (category) {
      case 'Injury':
        return const [
          'Do not put yourself in traffic, fire, or unsafe ground to help.',
          'Do not delay calling 112 (India) while waiting to see if it improves.',
          'Do not follow unverified home remedies or unreviewed online instructions.',
          'Do not force the person to stand or walk if they feel hurt or dizzy.',
        ];
      case 'Breathing':
        return const [
          'Do not panic or crowd closely around someone struggling to breathe.',
          'Do not give food or drinks while breathing is distressed (demo caution).',
          'Do not delay calling 112 (India) hoping symptoms will pass on their own.',
          'Do not rely on demo app text as medical instruction.',
        ];
      case 'Heart & Neuro':
        return const [
          'Do not let the person drive themselves to the hospital.',
          'Do not ignore sudden speech, chest, or alertness changes.',
          'Do not leave the person alone while waiting for emergency services.',
          'Do not give unprescribed medicines based on unreviewed app content.',
        ];
      case 'Environment':
        return const [
          'Do not touch a live electrical source or enter unsafe rushing water.',
          'Do not assume someone feels fine right after a shock or near-drowning.',
          'Do not delay calling 112 (India) for emergency assessment.',
          'Do not attempt rescue techniques beyond your training.',
        ];
      case 'Bite/Sting':
        return const [
          'Do not try to catch, kill, or chase the snake or animal.',
          'Do not use unverified folk remedies or delay professional care.',
          'Do not allow the person to walk long distances unnecessarily.',
          'Do not ignore swelling, dizziness, or breathing trouble after a sting.',
        ];
      case 'Poisoning':
        return const [
          'Do not stay in an enclosed room filled with smoke or gas fumes.',
          'Do not use open flames or switches if a gas leak is suspected.',
          'Do not try home antidotes or unreviewed instructions — call professionals.',
          'Do not leave children unsupervised around unknown liquids or containers.',
        ];
      case 'Maternal & Child':
        return const [
          'Do not wait too long before contacting a doctor or 112 (India).',
          'Do not give adult medicines or unprescribed remedies.',
          'Do not panic — calm, steady communication helps everyone stay safe.',
          'Do not rely on demo placeholder content for medical decisions.',
        ];
      default:
        return const [
          'Do not delay contacting official emergency services (112) when unsure.',
          'Do not give unverified remedies or follow unreviewed instructions.',
          'Do not leave a distressed person alone if you can stay safely.',
          'Do not crowd the area — give space and fresh air.',
        ];
    }
  }

  static FirstAidGuide _demoGuide({
    required String id,
    required String title,
    required String category,
    required String summary,
    required List<String> steps,
    List<String>? redFlags,
    List<String>? doList,
    List<String>? dontList,
    List<String>? tellDispatcher,
    List<String>? itemsToKeepHandy,
    List<String>? whileWaiting,
  }) {
    return FirstAidGuide(
      id: id,
      title: '$title (demo)',
      category: category,
      summary: summary,
      steps: steps,
      warning: _demoWarning,
      reviewedBy: _reviewedBy,
      reviewedAt: _reviewedAt,
      sourceName: _sourceName,
      redFlags: redFlags ?? _defaultRedFlags,
      doList: doList ?? _defaultDosForCategory(category),
      dontList: dontList ?? _defaultDontsForCategory(category),
      tellDispatcher: tellDispatcher ?? _defaultDispatcherInfo,
      itemsToKeepHandy: itemsToKeepHandy ?? _defaultItemsHandy,
      whileWaiting: whileWaiting ?? _defaultWhileWaiting,
    );
  }

  @override
  Future<List<FirstAidGuide>> getGuides() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return [
      // Injury
      _demoGuide(
        id: 'bleeding',
        title: 'Bleeding',
        category: 'Injury',
        summary: 'Demo placeholder for a bleeding emergency topic.',
        steps: const [
          'Demo step 1: Keep yourself safe and look around before helping.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact local emergency services (112) for severe bleeding.',
        ],
        redFlags: const [
          'Bleeding that seems heavy, continuous, or rapidly worsening.',
          'Person feels faint, pale, confused, or unusually drowsy.',
          'Injury involves a major fall, deep wound, or collision.',
          'Whenever unsure — call 112 (India) immediately (demo placeholder).',
        ],
      ),
      _demoGuide(
        id: 'burns',
        title: 'Burns',
        category: 'Injury',
        summary: 'Demo placeholder for heat, fire, or scald burns.',
        steps: const [
          'Demo step 1: Move away from the heat source if safe.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Seek professional medical care for real burns.',
        ],
        dontList: const [
          'Do not put yourself near active flames, steam, or live wiring.',
          'Do not apply unverified kitchen items or folk remedies (demo caution).',
          'Do not delay calling 112 (India) for large or severe burns.',
          'Do not rely on placeholder app text as medical instruction.',
        ],
      ),
      _demoGuide(
        id: 'fracture',
        title: 'Fracture / Sprain',
        category: 'Injury',
        summary: 'Demo placeholder for suspected bone or joint injuries.',
        steps: const [
          'Demo step 1: Avoid moving the injured area unnecessarily.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services or visit a hospital.',
        ],
      ),
      _demoGuide(
        id: 'head_injury',
        title: 'Head Injury',
        category: 'Injury',
        summary: 'Demo placeholder for falls or impacts to the head.',
        steps: const [
          'Demo step 1: Ensure the surrounding area is safe.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) immediately if unconscious or confused.',
        ],
        redFlags: const [
          'Any loss of consciousness, even briefly.',
          'Confusion, repeated questions, slurred speech, or severe headache.',
          'Vomiting, seizure activity, or unequal alertness.',
          'Call 112 (India) immediately after any concerning head impact.',
        ],
      ),
      _demoGuide(
        id: 'road_accident',
        title: 'Road Accident',
        category: 'Injury',
        summary: 'Demo placeholder for traffic or collision emergencies.',
        steps: const [
          'Demo step 1: Stay alert for traffic and protect your own safety first.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Call 112 (India) immediately with the location details.',
        ],
        itemsToKeepHandy: const [
          'Highway marker, road name, or GPS landmark for responders.',
          'Vehicle details and number of people involved (only if safe to observe).',
          'Charged phone and emergency contact details.',
        ],
      ),

      // Breathing
      _demoGuide(
        id: 'choking',
        title: 'Choking',
        category: 'Breathing',
        summary: 'Demo placeholder for a choking emergency topic.',
        steps: const [
          'Demo step 1: Check if the person can cough, breathe, or speak.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) right away if severe.',
        ],
        redFlags: const [
          'Person cannot speak, cough effectively, or breathe normally.',
          'Silent distress or clutching at the throat.',
          'Loss of alertness or collapsing — call 112 (India) immediately.',
        ],
      ),
      _demoGuide(
        id: 'breathing_difficulty',
        title: 'Breathing Trouble',
        category: 'Breathing',
        summary: 'Demo placeholder for sudden shortness of breath.',
        steps: const [
          'Demo step 1: Keep the environment calm and well-ventilated.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) immediately.',
        ],
      ),
      _demoGuide(
        id: 'asthma_attack',
        title: 'Asthma Flare-Up',
        category: 'Breathing',
        summary: 'Demo placeholder for breathing distress in asthma.',
        steps: const [
          'Demo step 1: Help the person stay calm and seated comfortably.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Seek urgent medical help if symptoms do not improve.',
        ],
        itemsToKeepHandy: const [
          'The person’s own prescribed asthma plan or inhaler (if they carry it).',
          'Exact address and landmark ready for 112 (India) if needed.',
          'Charged phone and emergency contact details.',
        ],
      ),

      // Heart & Neuro
      _demoGuide(
        id: 'chest_pain',
        title: 'Chest Pain',
        category: 'Heart & Neuro',
        summary: 'Demo placeholder for sudden chest discomfort or pressure.',
        steps: const [
          'Demo step 1: Have the person stop activity and rest safely.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) immediately.',
        ],
        redFlags: const [
          'Sudden chest pressure, tightness, or discomfort.',
          'Pain spreading, shortness of breath, sweating, or nausea.',
          'Dizziness, fainting, or feeling suddenly unwell.',
          'Call 112 (India) immediately — do not wait to see if it passes.',
        ],
      ),
      _demoGuide(
        id: 'stroke_signs',
        title: 'Stroke Alert',
        category: 'Heart & Neuro',
        summary: 'Demo placeholder for sudden speech, face, or limb changes.',
        steps: const [
          'Demo step 1: Note the time symptoms were first noticed.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Call 112 (India) right away — time is critical.',
        ],
        redFlags: const [
          'Sudden facial droop or uneven smile.',
          'Sudden arm or leg weakness or numbness.',
          'Slurred speech, trouble finding words, or sudden confusion.',
          'Note the exact time noticed and call 112 (India) immediately.',
        ],
      ),
      _demoGuide(
        id: 'seizure',
        title: 'Seizure',
        category: 'Heart & Neuro',
        summary: 'Demo placeholder for seizure or convulsion situations.',
        steps: const [
          'Demo step 1: Clear nearby hard or sharp objects if safe.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) for medical evaluation.',
        ],
        dontList: const [
          'Do not put anything inside the person’s mouth (demo caution).',
          'Do not crowd or try to forcefully hold the person down.',
          'Do not leave them alone while waiting for help.',
          'Do not delay calling 112 (India) if it continues or seems unusual.',
        ],
      ),

      // Environment
      _demoGuide(
        id: 'heat',
        title: 'Heat Illness',
        category: 'Environment',
        summary: 'Demo placeholder for heat exhaustion or heatstroke.',
        steps: const [
          'Demo step 1: Move to a cooler, shaded area if possible.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services for severe symptoms.',
        ],
      ),
      _demoGuide(
        id: 'electric_shock',
        title: 'Electric Shock',
        category: 'Environment',
        summary: 'Demo placeholder for electrical contact emergencies.',
        steps: const [
          'Demo step 1: Do not touch the person while still connected to electricity.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Call 112 (India) immediately and wait for safe clearance.',
        ],
      ),
      _demoGuide(
        id: 'drowning',
        title: 'Drowning',
        category: 'Environment',
        summary: 'Demo placeholder for water rescue emergencies.',
        steps: const [
          'Demo step 1: Do not enter unsafe water beyond your training.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) immediately.',
        ],
      ),

      // Bite/Sting
      _demoGuide(
        id: 'snake',
        title: 'Snake Bite',
        category: 'Bite/Sting',
        summary: 'Demo placeholder for suspected snake bite.',
        steps: const [
          'Demo step 1: Keep the person calm and still in a safe spot.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) immediately.',
        ],
        redFlags: const [
          'Any suspected snake bite needs urgent hospital evaluation.',
          'Rapid swelling, dizziness, nausea, or difficulty breathing.',
          'Call 112 (India) immediately and arrange safe transport.',
        ],
      ),
      _demoGuide(
        id: 'animal_bite',
        title: 'Animal Bite',
        category: 'Bite/Sting',
        summary: 'Demo placeholder for dog, cat, or other animal bites.',
        steps: const [
          'Demo step 1: Move safely away from the animal.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Seek prompt professional medical assessment.',
        ],
      ),
      _demoGuide(
        id: 'insect_sting',
        title: 'Insect Sting',
        category: 'Bite/Sting',
        summary: 'Demo placeholder for bee, wasp, or insect stings.',
        steps: const [
          'Demo step 1: Move away from the swarm or stinging insect area.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Call 112 immediately if breathing or swelling symptoms appear.',
        ],
      ),

      // Poisoning
      _demoGuide(
        id: 'poisoning',
        title: 'Suspected Poisoning',
        category: 'Poisoning',
        summary: 'Demo placeholder for accidental ingestion or chemical exposure.',
        steps: const [
          'Demo step 1: Keep yourself safe from fumes or hazardous material.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) and keep the container label if safe.',
        ],
        itemsToKeepHandy: const [
          'Container, bottle, or wrapper label (only if safe to handle).',
          'Approximate time of exposure and person’s approximate age.',
          'Exact address and phone number for emergency responders.',
        ],
      ),
      _demoGuide(
        id: 'gas_leak',
        title: 'Gas / Smoke Exposure',
        category: 'Poisoning',
        summary: 'Demo placeholder for smoke or household gas exposure.',
        steps: const [
          'Demo step 1: Move everyone to open fresh air if safe to exit.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Call emergency services (112) from outside the building.',
        ],
      ),

      // General
      _demoGuide(
        id: 'fainting',
        title: 'Fainting',
        category: 'General',
        summary: 'Demo placeholder for sudden collapse or dizziness.',
        steps: const [
          'Demo step 1: Make the surrounding area safe.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Get medical help if the person does not recover quickly.',
        ],
      ),
      _demoGuide(
        id: 'allergic_reaction',
        title: 'Severe Allergy',
        category: 'General',
        summary: 'Demo placeholder for sudden allergic reactions.',
        steps: const [
          'Demo step 1: Watch for trouble breathing or rapid swelling.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) right away.',
        ],
        redFlags: const [
          'Rapid facial, lip, tongue, or throat swelling.',
          'Wheezing, coughing, or trouble breathing.',
          'Sudden dizziness, hives spreading quickly, or collapse.',
          'Call 112 (India) immediately.',
        ],
      ),
      _demoGuide(
        id: 'high_fever',
        title: 'High Fever',
        category: 'General',
        summary: 'Demo placeholder for severe or persistent fever.',
        steps: const [
          'Demo step 1: Keep the person resting in a comfortable space.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Seek professional medical care for alarming symptoms.',
        ],
      ),

      // Maternal & Child
      _demoGuide(
        id: 'child_emergency',
        title: 'Child Emergency',
        category: 'Maternal & Child',
        summary: 'Demo placeholder for urgent infant or child situations.',
        steps: const [
          'Demo step 1: Stay calm and ensure the child is in a safe position.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) immediately.',
        ],
      ),
      _demoGuide(
        id: 'pregnancy_alert',
        title: 'Pregnancy Alert',
        category: 'Maternal & Child',
        summary: 'Demo placeholder for urgent pregnancy-related concerns.',
        steps: const [
          'Demo step 1: Keep the person calm, seated, or resting safely.',
          'Demo step 2: This is placeholder content, not a medical instruction.',
          'Demo step 3: Contact emergency services (112) or a maternity hospital immediately.',
        ],
      ),
    ];
  }
}
