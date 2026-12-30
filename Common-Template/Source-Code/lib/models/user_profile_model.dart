/// Locally stored PawCover user profile and preferences.
class UserProfileModel {
  const UserProfileModel({
    required this.name,
    required this.email,
    required this.phone,
    this.claimNotifications = true,
    this.reminderAlerts = true,
  });

  final String name;
  final String email;
  final String phone;
  final bool claimNotifications;
  final bool reminderAlerts;

  UserProfileModel copyWith({
    String? name,
    String? email,
    String? phone,
    bool? claimNotifications,
    bool? reminderAlerts,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      claimNotifications: claimNotifications ?? this.claimNotifications,
      reminderAlerts: reminderAlerts ?? this.reminderAlerts,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'claimNotifications': claimNotifications,
        'reminderAlerts': reminderAlerts,
      };

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        name: json['name'] as String? ?? 'Alex Morgan',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        claimNotifications: json['claimNotifications'] as bool? ?? true,
        reminderAlerts: json['reminderAlerts'] as bool? ?? true,
      );

  static const UserProfileModel initial = UserProfileModel(
    name: 'Alex Morgan',
    email: '',
    phone: '',
  );
}
