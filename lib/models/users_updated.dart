enum UserRole {
  user(0),
  admin(1);

  final int value;
  const UserRole(this.value);

  factory UserRole.fromValue(int value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.user,
    );
  }

  String get description {
    switch (this) {
      case UserRole.user:
        return 'User';
      case UserRole.admin:
        return 'Admin';
    }
  }
}

class User {
  int? id;
  String name;
  String lastName;
  String email;
  String password;
  String? phone;
  DateTime dateOfBirth;
  UserRole role;

  User({
    this.id,
    required this.name,
    required this.lastName,
    required this.email,
    required this.password,
    this.phone,
    required this.dateOfBirth,
    this.role = UserRole.user,
  });

  // Convert User instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'lastName': lastName,
      'email': email,
      'password': password,
      'phone': phone,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'role': role.value,
    };
  }

  // Create User instance from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    // Handle both integer and string role values
    dynamic roleValue = json['role'];
    UserRole role;
    
    if (roleValue is int) {
      role = UserRole.fromValue(roleValue);
    } else if (roleValue is String) {
      // Handle string role values like "admin", "user"
      role = roleValue.toLowerCase() == 'admin' ? UserRole.admin : UserRole.user;
    } else {
      // Default to user role if format is unexpected
      role = UserRole.user;
    }
    
    return User(
      id: json['id'] as int?,
      name: json['name'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      phone: json['phone'] as String?,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      role: role,
    );
  }

  // Create a copy of User with some fields changed
  User copyWith({
    int? id,
    String? name,
    String? lastName,
    String? email,
    String? password,
    String? phone,
    DateTime? dateOfBirth,
    UserRole? role,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      role: role ?? this.role,
    );
  }
}
