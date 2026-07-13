class AppDatabase {

  static List<Map<String, dynamic>> _projects = [];

  // ✅ GET ALL PROJECTS (SAFE COPY)
  static List<Map<String, dynamic>> getProjects() {
    return List<Map<String, dynamic>>.from(_projects);
  }

  // ✅ GET PROJECTS BY USER (IMPORTANT FOR EXPLORER SIDE)
  static List<Map<String, dynamic>> getProjectsByUser(String userId) {
    return _projects.where((p) => p["userId"] == userId).toList();
  }

  // ✅ GET PROJECTS BY LANGUAGE (FOR TALENT FILTER - FUTURE)
  static List<Map<String, dynamic>> getProjectsByLanguage(String language) {
    return _projects.where((p) {
      final langs = p["languages"] as List? ?? [];
      return langs.contains(language);
    }).toList();
  }

  // ✅ GET PROJECTS BY SKILL (FOR TALENT MATCHING - FUTURE)
  static List<Map<String, dynamic>> getProjectsBySkill(String skill) {
    return _projects.where((p) {
      final skills = p["skills"] as List? ?? [];
      return skills.contains(skill);
    }).toList();
  }

  // ✅ ADD PROJECT
  static void addProject(Map<String, dynamic> project) {

    final now = DateTime.now().toIso8601String();

    final newProject = {
      "id": DateTime.now().millisecondsSinceEpoch.toString(),

      // 🔥 IMPORTANT (future Firebase mapping)
      "userId": project["userId"] ?? "demo_user",

      "title": project["title"] ?? "",
      "short": project["short"] ?? "",
      "description": project["description"] ?? "",
      "budget": project["budget"] ?? "",
      "time": project["time"] ?? "",

      "skills": project["skills"] ?? [],
      "languages": project["languages"] ?? [],

      // 🔥 FUTURE READY FIELDS
      "status": project["status"] ?? "open",
      "bidCount": project["bidCount"] ?? 0,

      "createdAt": now,
      "updatedAt": now,
    };

    _projects.add(newProject);
  }

  // ✅ UPDATE PROJECT
  static void updateProject(Map<String, dynamic> updatedProject) {

    final index = _projects.indexWhere(
      (p) => p["id"] == updatedProject["id"],
    );

    if (index != -1) {
      final oldProject = _projects[index];

      _projects[index] = {
        ...oldProject, // keep existing data
        ...updatedProject,
        "updatedAt": DateTime.now().toIso8601String(),
      };
    }
  }

  // ✅ DELETE PROJECT
  static void deleteProject(String id) {
    _projects.removeWhere((p) => p["id"] == id);
  }

  // ✅ GET SINGLE PROJECT
  static Map<String, dynamic>? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p["id"] == id);
    } catch (e) {
      return null;
    }
  }

  // ✅ DEBUG: ADD SAMPLE PROJECTS (FOR TESTING TALENT FEED)
  static void addDummyProjects() {

    if (_projects.isNotEmpty) return;

    addProject({
      "title": "Instagram Reel Editing",
      "short": "Need engaging reels",
      "description": "Looking for fast-paced reel editor with trendy cuts",
      "budget": "₹ 2000",
      "time": "3 days",
      "skills": ["Reel editing"],
      "languages": ["Hindi", "English"],
    });

    addProject({
      "title": "Podcast Editing",
      "short": "Long-form podcast",
      "description": "Clean cuts, subtitles, noise reduction needed",
      "budget": "₹ 8000",
      "time": "7 days",
      "skills": ["Podcast editing"],
      "languages": ["English"],
    });
  }
}