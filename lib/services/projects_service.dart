import 'package:cloud_firestore/cloud_firestore.dart';
import 'project_analytics_service.dart';

class ProjectsService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static Future<String> createProject({
    required String explorerId,
    required String title,
    required String description,
    required int budget,
    String timeline = "",
    List<String> skills = const [],
    List<String> languages = const [],
  }) async {

    final doc = firestore.collection("projects").doc();

    final data = {
      "id": doc.id,
      "explorerId": explorerId,
      "title": title,
      "description": description,
      "budget": budget,
      "timeline": timeline,
      "skills": skills,
      "languages": languages,
      "status": "open",
      "totalBids": 0,
      "totalViews": 0,
      "isActive": true,
      "isDeleted": false,
      "createdAt": FieldValue.serverTimestamp(),
      "updatedAt": FieldValue.serverTimestamp(),
    };

    await doc.set(data);

    // 🔥 INIT ANALYTICS (VERY IMPORTANT)
    await ProjectAnalyticsService.initProjectAnalytics(doc.id);

    return doc.id;
  }

  // ================= GET PROJECT =================
  static Future<DocumentSnapshot> getProject(String projectId) {
    return firestore.collection("projects").doc(projectId).get();
  }

  // ================= INCREMENT VIEWS =================
  static Future<void> incrementViews(String projectId) async {
    await firestore.collection("projects").doc(projectId).update({
      "totalViews": FieldValue.increment(1),
    });

    await ProjectAnalyticsService.incrementViews(projectId);
  }

  // ================= UPDATE PROJECT =================
  static Future<void> updateProject({
    required String projectId,
    String? title,
    String? description,
    int? budget,
    String? timeline,
    List<String>? skills,
    List<String>? languages,
  }) async {

    final updateData = <String, dynamic>{};

    if (title != null) updateData["title"] = title;
    if (description != null) updateData["description"] = description;
    if (budget != null) updateData["budget"] = budget;
    if (timeline != null) updateData["timeline"] = timeline;
    if (skills != null) updateData["skills"] = skills;
    if (languages != null) updateData["languages"] = languages;

    updateData["updatedAt"] = FieldValue.serverTimestamp();

    await firestore.collection("projects").doc(projectId).update(updateData);
  }

  // ================= SOFT DELETE =================
  static Future<void> deleteProject(String projectId) async {
    await firestore.collection("projects").doc(projectId).update({
      "isDeleted": true,
      "isActive": false,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }
}