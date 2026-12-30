class SkillCourse {
  const SkillCourse({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.fees,
    required this.duration,
    required this.rating,
    required this.eligibility,
    required this.description,
  });

  final String id;
  final String name;
  final String category;
  final String location;
  final int fees;
  final String duration;
  final double rating;
  final String eligibility;
  final String description;
}

class TrainingCentre {
  const TrainingCentre({
    required this.id,
    required this.name,
    required this.location,
    required this.address,
    required this.fees,
    required this.rating,
    required this.phone,
    required this.email,
  });

  final String id;
  final String name;
  final String location;
  final String address;
  final int fees;
  final double rating;
  final String phone;
  final String email;
}

class CentreReview {
  const CentreReview({
    required this.name,
    required this.comment,
    required this.rating,
  });

  final String name;
  final String comment;
  final int rating;
}

const courses = <SkillCourse>[
  SkillCourse(
    id: 'digital-marketing',
    name: 'Digital Marketing',
    category: 'Marketing',
    location: 'Online',
    fees: 12000,
    duration: '10 weeks',
    rating: 4.8,
    eligibility: 'Anyone aged 16 or above',
    description:
        'Learn social media, SEO, content marketing and campaign analytics.',
  ),
  SkillCourse(
    id: 'web-development',
    name: 'Web Development',
    category: 'Technology',
    location: 'Online',
    fees: 18000,
    duration: '14 weeks',
    rating: 4.9,
    eligibility: 'Basic computer knowledge',
    description:
        'Build responsive websites using modern HTML, CSS and Dart concepts.',
  ),
  SkillCourse(
    id: 'flutter-development',
    name: 'Flutter App Development',
    category: 'Technology',
    location: 'Pune',
    fees: 22000,
    duration: '12 weeks',
    rating: 4.7,
    eligibility: 'Basic programming knowledge',
    description:
        'Create polished cross-platform mobile applications with Flutter.',
  ),
  SkillCourse(
    id: 'graphic-design',
    name: 'Graphic Design',
    category: 'Design',
    location: 'Mumbai',
    fees: 15000,
    duration: '8 weeks',
    rating: 4.6,
    eligibility: 'Creative interest and basic computer skills',
    description: 'Learn visual hierarchy, branding and practical design tools.',
  ),
  SkillCourse(
    id: 'spoken-english',
    name: 'Spoken English',
    category: 'Communication',
    location: 'Online',
    fees: 8000,
    duration: '6 weeks',
    rating: 4.5,
    eligibility: 'No prior experience required',
    description: 'Improve fluency, confidence and professional communication.',
  ),
  SkillCourse(
    id: 'video-editing',
    name: 'Video Editing',
    category: 'Design',
    location: 'Delhi',
    fees: 14000,
    duration: '9 weeks',
    rating: 4.7,
    eligibility: 'Basic computer knowledge',
    description:
        'Edit engaging videos with timelines, sound, effects and colour.',
  ),
];

const centres = <TrainingCentre>[
  TrainingCentre(
    id: 'pune-skill',
    name: 'SkillHub Pune',
    location: 'Pune',
    address: 'FC Road, Shivajinagar, Pune, Maharashtra',
    fees: 12000,
    rating: 4.8,
    phone: '+919876543210',
    email: 'hello@skillhub-pune.example',
  ),
  TrainingCentre(
    id: 'mumbai-academy',
    name: 'Bright Minds Academy',
    location: 'Mumbai',
    address: 'Andheri West, Mumbai, Maharashtra',
    fees: 15000,
    rating: 4.6,
    phone: '+919876543211',
    email: 'admissions@brightminds.example',
  ),
  TrainingCentre(
    id: 'delhi-learn',
    name: 'NextStep Institute',
    location: 'Delhi',
    address: 'Connaught Place, New Delhi',
    fees: 10000,
    rating: 4.7,
    phone: '+919876543212',
    email: 'info@nextstep.example',
  ),
  TrainingCentre(
    id: 'online-campus',
    name: 'SkillFlow Online Campus',
    location: 'Online',
    address: 'Online training at SkillFlow',
    fees: 8000,
    rating: 4.9,
    phone: '+919876543213',
    email: 'support@skillflow.example',
  ),
];
