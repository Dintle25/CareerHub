// Populated exclusively from a decoded JWT payload - never serialised back
// to JSON, never stored in Isar. No @freezed, no fromJson/toJson: this
// class only ever needs to exist in memory for the length of a session.
class User {
  final String id;
  final String email;
  final String displayName;

  const User({
    required this.id,
    required this.email,
    required this.displayName,
  });
}