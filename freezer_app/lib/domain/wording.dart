/// The app's recurring phrases.
library;

/// A food name inside a sentence: "Beef chili" becomes "beef chili", while
/// "BBQ ribs" stays as it is.
String inSentence(String name) {
  final startsWithAcronym = name.length > 1 && name[1] != name[1].toLowerCase();
  return startsWithAcronym ? name : name[0].toLowerCase() + name.substring(1);
}

/// "1 pack", "3 packs".
String packs(int count) => count == 1 ? '1 pack' : '$count packs';

/// "1 day", "59 days", "7 months".
String timeLeft(int days) {
  if (days == 1) return '1 day';
  return days < 60 ? '$days days' : '${(days / 30.4).round()} months';
}

/// "At its best for 4 days", or what to say once the last day has come.
/// Never "spoiled": frozen food stays safe, only the taste fades.
String bestFor(int daysLeft) =>
    daysLeft > 0 ? 'At its best for ${timeLeft(daysLeft)}' : 'Best used now';
