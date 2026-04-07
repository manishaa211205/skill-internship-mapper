class Skill {
  final String id;
  final String skillName;

  Skill({
    required this.id,
    required this.skillName,
  });

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'],
      skillName: json['skill_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'skill_name': skillName,
    };
  }
}