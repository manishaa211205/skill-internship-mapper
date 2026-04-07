class MatchingAlgorithm {

  static double calculateMatch(
      List<String> studentSkills,
      List<String> internshipSkills
      ) {

    int matched = 0;

    for (var skill in internshipSkills) {

      if (studentSkills.contains(skill)) {
        matched++;
      }

    }

    return (matched / internshipSkills.length) * 100;
  }

}