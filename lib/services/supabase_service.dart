import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {

  final supabase = Supabase.instance.client;

  // ✅ Safe student creation — won't crash if email already exists
  Future<void> createStudentProfile(String userId, String email, String name) async {
    await supabase.from('students').upsert({
      'id': userId,
      'email': email,
      'name': name,
    }, onConflict: 'email');
  }

  // Fetch internships
  Future<List<Map<String, dynamic>>> getInternships() async {
    final data = await supabase
        .from('internships')
        .select();
    return List<Map<String, dynamic>>.from(data);
  }

  // Fetch internship skills
  Future<List<Map<String, dynamic>>> getInternshipSkills(String internshipId) async {
    final data = await supabase
        .from('internship_skills')
        .select()
        .eq('internship_id', internshipId);
    return List<Map<String, dynamic>>.from(data);
  }

  // Add student skill
  Future<void> addSkill(String studentId, String skill) async {
    await supabase.from('student_skills').insert({
      "student_id": studentId,
      "skill_name": skill,
    });
  }

  // Get student skills
  Future<List<String>> getStudentSkills(String studentId) async {
    final data = await supabase
        .from('student_skills')
        .select('skill_name')
        .eq('student_id', studentId);
    return data.map<String>((e) => e['skill_name']).toList();
  }
  // ✅ Add skill with safe student creation
Future<void> addSkillWithProfile(
  String userId,
  String email,
  String name,
  String skill,
) async {

  // 🔹 Check if student exists
  final existing = await supabase
      .from('students')
      .select('id')
      .eq('id', userId)
      .maybeSingle();

  // 🔹 Insert only if not exists
  if (existing == null) {
    await supabase.from('students').insert({
      "id": userId,
      "email": email,
      "name": name,
      "department": "CSE",
      "year": 3,
    });
  }

  // 🔹 Add skill
  await supabase.from('student_skills').insert({
    "student_id": userId,
    "skill_name": skill,
  });
}

}
