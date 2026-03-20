class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.phone,
    this.address = '',
    this.learnerLevel = '',
    this.currentTrack = '',
    this.weeklyCommitment = '',
    this.certificatesEarned = 0,
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final String learnerLevel;
  final String currentTrack;
  final String weeklyCommitment;
  final int certificatesEarned;

  AuthUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? learnerLevel,
    String? currentTrack,
    String? weeklyCommitment,
    int? certificatesEarned,
  }) {
    return AuthUser(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      learnerLevel: learnerLevel ?? this.learnerLevel,
      currentTrack: currentTrack ?? this.currentTrack,
      weeklyCommitment: weeklyCommitment ?? this.weeklyCommitment,
      certificatesEarned: certificatesEarned ?? this.certificatesEarned,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'learner_level': learnerLevel,
      'current_track': currentTrack,
      'weekly_commitment': weeklyCommitment,
      'certificates_earned': certificatesEarned,
    };
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      learnerLevel: json['learner_level'] as String? ?? '',
      currentTrack: json['current_track'] as String? ?? '',
      weeklyCommitment: json['weekly_commitment'] as String? ?? '',
      certificatesEarned: (json['certificates_earned'] as num?)?.toInt() ?? 0,
    );
  }
}
