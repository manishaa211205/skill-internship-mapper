import 'package:flutter/material.dart';

class SkillGapPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: Text("Skill Gap")),

      body: ListView(
        children: [

          ListTile(
            title: Text("React"),
            subtitle: Text("Needed for Web Developer Internship"),
          ),

          ListTile(
            title: Text("TensorFlow"),
            subtitle: Text("Needed for AI Internship"),
          )

        ],
      ),
    );
  }
}