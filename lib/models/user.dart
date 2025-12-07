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
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      login: json['login'] ?? '',
      email: json['email'] ?? '',
      displayName: json['displayname'],
      imageUrl: json['image']?['link'],
      level: (json['cursus_users'] != null &&
          (json['cursus_users'] as List).isNotEmpty)
          ? (json['cursus_users'][0]['level'] as num).toDouble()
          : 0.0,
      location: json['location'],
      wallet: json['wallet'] ?? 0,
      correctionPoints: json['correction_point'] ?? 0,
      skills: (json['cursus_users'] != null &&
          (json['cursus_users'] as List).isNotEmpty &&
          json['cursus_users'][0]['skills'] != null)
          ? (json['cursus_users'][0]['skills'] as List)
          .map((s) => Skill.fromJson(s))
          .toList()
          : [],
      projects: (json['projects_users'] != null)
          ? (json['projects_users'] as List)
          .map((p) => Project.fromJson(p))
          .toList()
          : [],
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

  Project({
    required this.name,
    required this.finalMark,
    required this.status,
    required this.validated,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      name: json['project']?['name'] ?? '',
      finalMark: json['final_mark'],
      status: json['status'] ?? '',
      validated: json['validated?'] ?? false,
    );
  }
}