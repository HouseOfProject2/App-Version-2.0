class UserDatabase {

  static List<Map<String, dynamic>> _users = [];

  // 🔥 CURRENT SESSION USER (NEW - SAFE ADD)
  static Map<String, dynamic>? currentUser;

  // ==============================
  // ✅ CREATE USER (UNCHANGED)
  // ==============================
  static Map<String, dynamic> createUser({
    required String email,
    required String password,
    required String role,
  }) {
    final user = {
      "id": DateTime.now().millisecondsSinceEpoch.toString(), // ✅ UNIQUE ID
      "email": email,
      "password": password,
      "roles": [role],
      "activeRole": role,

      // 🔥 ADD SAFE DEFAULTS (DOES NOT BREAK EXISTING)
      "skills": [],
      "languages": [],
      "createdAt": DateTime.now().toIso8601String(),
    };

    _users.add(user);
    return user;
  }

  // ==============================
  // ✅ LOGIN USER (EXTENDED)
  // ==============================
  static Map<String, dynamic>? login({
    required String email,
    required String password,
  }) {
    try {
      final user = _users.firstWhere(
        (user) =>
            user["email"] == email &&
            user["password"] == password,
      );

      // 🔥 STORE SESSION
      currentUser = user;

      return user;

    } catch (e) {
      return null;
    }
  }

  // ==============================
  // ✅ CHECK IF USER EXISTS (UNCHANGED)
  // ==============================
  static bool userExists(String email) {
    return _users.any((user) => user["email"] == email);
  }

  // ==============================
  // 🔥 ADD ROLE TO EXISTING USER (NEW)
  // ==============================
  static void addRole(String role) {
    if (currentUser == null) return;

    List roles = currentUser!["roles"];

    if (!roles.contains(role)) {
      roles.add(role);
    }
  }

  // ==============================
  // 🔥 SET ACTIVE ROLE (NEW)
  // ==============================
  static void setActiveRole(String role) {
    if (currentUser == null) return;

    currentUser!["activeRole"] = role;
  }

  // ==============================
  // 🔥 UPDATE TALENT PROFILE (NEW)
  // ==============================
  static void updateProfile({
    List<String>? skills,
    List<String>? languages,
  }) {
    if (currentUser == null) return;

    if (skills != null) {
      currentUser!["skills"] = skills;
    }

    if (languages != null) {
      currentUser!["languages"] = languages;
    }
  }

  // ==============================
  // 🔥 LOGOUT (NEW)
  // ==============================
  static void logout() {
    currentUser = null;
  }

  // ==============================
  // 🔥 GET USER BY ID (FUTURE USE)
  // ==============================
  static Map<String, dynamic>? getUserById(String id) {
    try {
      return _users.firstWhere((u) => u["id"] == id);
    } catch (e) {
      return null;
    }
  }
}