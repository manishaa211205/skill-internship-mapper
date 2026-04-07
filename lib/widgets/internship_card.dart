import 'package:flutter/material.dart';

class InternshipCard extends StatelessWidget {

  final String role;
  final String company;
  final double match;

  const InternshipCard({
    required this.role,
    required this.company,
    required this.match,
  });

  @override
  Widget build(BuildContext context) {

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(Icons.work, color: Colors.blue),
        title: Text(role),
        subtitle: Text(company),
        trailing: Text("${match.toStringAsFixed(0)}%"),
      ),
    );
  }
}