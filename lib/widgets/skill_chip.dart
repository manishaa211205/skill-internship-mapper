import 'package:flutter/material.dart';

class SkillChip extends StatelessWidget {

  final String skill;

  const SkillChip({required this.skill});

  @override
  Widget build(BuildContext context) {

    return Chip(
      label: Text(skill),
      backgroundColor: Colors.blue.shade100,
      avatar: Icon(Icons.code, size: 18),
    );
  }
}