class User {
  int? userId;
  String username;
  String email;
  String passwordHash;     // lưu password đã hash
  String? fullName;
  String? registrationDate;
  String? lastLogin;
  int isActive;            // 0 = false, 1 = true
  String? passwordResetToken;
  String? tokenExpiryTime;
  String? avatar;

  User({
    this.userId,
    required this.username,
    required this.email,
    required this.passwordHash,
    this.fullName,
    this.registrationDate,
    this.lastLogin,
    this.isActive = 1,
    this.passwordResetToken,
    this.tokenExpiryTime,
    this.avatar,
  });

  /// Convert từ Map (SQLite row) sang User
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'],
      username: map['username'],
      email: map['email'],
      passwordHash: map['password_hash'],
      fullName: map['full_name'],
      registrationDate: map['registration_date'],
      lastLogin: map['last_login'],
      isActive: map['is_active'] ?? 1,
      passwordResetToken: map['password_reset_token'],
      tokenExpiryTime: map['token_expiry_time'],
      avatar: map['avatar'],
    );
  }

  /// Convert từ User sang Map (để insert/update vào DB)
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'username': username,
      'email': email,
      'password_hash': passwordHash,
      'full_name': fullName,
      'registration_date': registrationDate,
      'last_login': lastLogin,
      'is_active': isActive,
      'password_reset_token': passwordResetToken,
      'token_expiry_time': tokenExpiryTime,
      'avatar': avatar,
    };
  }
}
