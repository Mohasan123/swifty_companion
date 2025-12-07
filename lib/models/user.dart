class User {
  final String login;
  final String email;
  final String? displayName;
  final String? imageUrl;
  final double level;
  final String? location;
  final int wallet;
  final int correctionPoints;
  final List<Skill> skills;
  final List<Project> projects;
  final List<Map<String, dynamic>> allCursusData; // Store all cursus data

  User({
    required this.login,
    required this.email,
    this.displayName,
    this.imageUrl,
    required this.level,
    this.location,
    required this.wallet,
    required this.correctionPoints,
    required this.skills,
    required this.projects,
    required this.allCursusData,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Store ALL cursus data for toggle functionality
    final cursusList = json['cursus_users'] as List? ?? [];

    // Find the 42cursus data (not Piscine) for default display
    Map<String, dynamic>? cursus42;
    if (cursusList.isNotEmpty) {
      // Try to find 42cursus (cursus_id = 21)
      cursus42 = cursusList.firstWhere(
            (c) => c['cursus_id'] == 21,
        orElse: () => cursusList.last,
      );
    }

    return User(
      login: json['login'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayname'],
      imageUrl: json['image']?['link'],
      level: cursus42 != null
          ? (cursus42['level'] as num?)?.toDouble() ?? 0.0
          : 0.0,
      location: json['location'],
      wallet: json['wallet'] ?? 0,
      correctionPoints: json['correction_point'] ?? 0,
      skills: cursus42 != null && cursus42['skills'] != null
          ? (cursus42['skills'] as List)
          .map((s) => Skill.fromJson(s))
          .toList()
          : [],
      projects: (json['projects_users'] != null)
          ? (json['projects_users'] as List)
          .map((p) => Project.fromJson(p))
          .toList()
          : [],
      allCursusData: List<Map<String, dynamic>>.from(cursusList),
    );
  }
}

class Skill {
  final String name;
  final double level;

  Skill({
    required this.name,
    required this.level,
  });

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      name: json['name'] ?? '',
      level: (json['level'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Project {
  final String name;
  final int? finalMark;
  final String status;
  final bool validated;
  final List<int>? cursusIds; // Track which cursus this project belongs to

  Project({
    required this.name,
    required this.finalMark,
    required this.status,
    required this.validated,
    this.cursusIds,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      name: json['project']?['name'] ?? '',
      finalMark: json['final_mark'],
      status: json['status'] ?? '',
      validated: json['validated?'] ?? false,
      cursusIds: json['cursus_ids'] != null
          ? List<int>.from(json['cursus_ids'])
          : null,
    );
  }
}