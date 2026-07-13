import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // ================= GLOBAL EVENT =================
  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  // ================= SCREEN TRACK =================
  static Future<void> logScreen({
    required String screenName,
  }) async {
    await _analytics.logScreenView(
      screenName: screenName,
    );
  }

  // ================= USER ID =================
  static Future<void> setUser({
    required String userId,
  }) async {
    await _analytics.setUserId(id: userId);
  }

  // ================= APP OPEN =================
  static Future<void> trackAppOpen() async {
    await _analytics.logEvent(name: "app_open");
  }

  // ================= PREDEFINED EVENTS =================

  static Future<void> trackSignup() async {
    await logEvent(name: "signup_complete");
  }

  static Future<void> trackLogin() async {
    await logEvent(name: "login");
  }

  static Future<void> trackProjectPosted(String projectId) async {
    await logEvent(
      name: "project_posted",
      parameters: {
        "project_id": projectId,
      },
    );
  }

  static Future<void> trackBidSent(String projectId) async {
    await logEvent(
      name: "offer_sent",
      parameters: {
        "project_id": projectId,
      },
    );
  }

  static Future<void> trackChatStarted(String conversationId) async {
    await logEvent(
      name: "chat_started",
      parameters: {
        "conversation_id": conversationId,
      },
    );
  }

  static Future<void> trackMessageSent() async {
    await logEvent(name: "message_sent");
  }
}