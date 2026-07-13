class BidsDatabase {

  static List<Map<String, dynamic>> _bids = [];

  // ✅ ADD BID
  static void addBid({
    required String projectId,
    required String talentId,
    required String amount,
    required String message,

    // 🔥 NEW (IMPORTANT)
    String? explorerId,
  }) {

    final now = DateTime.now().toIso8601String();

    final bid = {
      "id": DateTime.now().millisecondsSinceEpoch.toString(),

      "projectId": projectId,
      "talentId": talentId,

      // 🔥 LINKING (VERY IMPORTANT FOR CHAT)
      "explorerId": explorerId ?? "demo_user",

      "amount": amount,
      "message": message,

      // 🔥 CORE SYSTEM
      "status": "pending",
      "createdAt": now,
      "lastUpdated": now,

      // 🔥 BEHAVIOR TRACKING
      "explorerViewCount": 0,
      "lastViewedAt": null,
      "nudgeSentCount": 0,
    };

    _bids.add(bid);
  }

  // ✅ GET BIDS BY TALENT
  static List<Map<String, dynamic>> getBidsByTalent(String talentId) {
    return _bids.where((b) => b["talentId"] == talentId).toList();
  }

  // 🔥 NEW: GET BIDS BY EXPLORER (NEXT STEP READY)
  static List<Map<String, dynamic>> getBidsByExplorer(String explorerId) {
    return _bids.where((b) => b["explorerId"] == explorerId).toList();
  }

  // 🔥 GET SINGLE BID
  static Map<String, dynamic>? getBidById(String bidId) {
    try {
      return _bids.firstWhere((b) => b["id"] == bidId);
    } catch (e) {
      return null;
    }
  }

  // 🔥 TRACK EXPLORER VIEW (VERY IMPORTANT)
  static void trackExplorerView(String bidId) {
    final index = _bids.indexWhere((b) => b["id"] == bidId);

    if (index != -1) {
      _bids[index]["explorerViewCount"] =
          (_bids[index]["explorerViewCount"] ?? 0) + 1;

      _bids[index]["lastViewedAt"] =
          DateTime.now().toIso8601String();
    }
  }

  // 🔥 UPDATE BID PRICE (REVISION)
  static void updateBidAmount(String bidId, String newAmount) {
    final index = _bids.indexWhere((b) => b["id"] == bidId);

    if (index != -1) {
      _bids[index]["amount"] = newAmount;
      _bids[index]["lastUpdated"] =
          DateTime.now().toIso8601String();
    }
  }

  // 🔥 NEW: UPDATE STATUS (NEGOTIATE / ACCEPT)
  static void updateStatus(String bidId, String status) {
    final index = _bids.indexWhere((b) => b["id"] == bidId);

    if (index != -1) {
      _bids[index]["status"] = status;
      _bids[index]["lastUpdated"] =
          DateTime.now().toIso8601String();
    }
  }

  // 🔥 OPTIONAL: DELETE / ARCHIVE
  static void deleteBid(String bidId) {
    _bids.removeWhere((b) => b["id"] == bidId);
  }
}