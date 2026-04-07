class Internship {
  final String id;
  final String companyName;
  final String role;
  final List<String> requiredSkills;
  final String duration;
  final String stipend;

  Internship({
    required this.id,
    required this.companyName,
    required this.role,
    required this.requiredSkills,
    required this.duration,
    required this.stipend,
  });

  factory Internship.fromJson(Map<String, dynamic> json) {
    return Internship(
      id: json['id'],
      companyName: json['company_name'],
      role: json['role'],
      requiredSkills: List<String>.from(json['required_skills']),
      duration: json['duration'],
      stipend: json['stipend'],
    );
  }
}