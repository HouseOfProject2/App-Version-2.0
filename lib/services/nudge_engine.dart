import 'dart:math';

class NudgeEngine {

  static String getNudge(Map bid, List<String> langs) {

    final created = DateTime.parse(bid["createdAt"]);
    final now = DateTime.now();

    final days = now.difference(created).inDays;
    final views = bid["explorerViewCount"] ?? 0;

    if (days < 2) return "";

    if (views >= 5 && days >= 3) {
      return _message(langs, "high");
    }

    if (views >= 3) {
      return _message(langs, "medium");
    }

    if (days >= 5) {
      return _message(langs, "time");
    }

    return "";
  }

  static String _message(List<String> langs, String type) {

    final random = Random();

    final isHindi = langs.contains("Hindi");

    Map<String, List<String>> messages = {

      "high_en": [
        "This opportunity is getting attention. A small tweak could help.",
        "You might be close to closing this deal.",
      ],
      "medium_en": [
        "Looks like there's interest 👀",
        "You may want to refine your offer.",
      ],
      "time_en": [
        "It's been a few days. Try adjusting your offer.",
      ],

      "high_hi": [
        "Strong interest lag raha hai 👀, thoda price adjust karein?",
        "Deal close hone ke kareeb ho.",
      ],
      "medium_hi": [
        "Interest dikh raha hai 👀",
        "Thoda offer improve karna help karega.",
      ],
      "time_hi": [
        "Kuch din ho gaye, thoda revise karna sahi rahega.",
      ],
    };

    String key = "${type}_${isHindi ? "hi" : "en"}";

    final list = messages[key]!;

    return list[random.nextInt(list.length)];
  }
}