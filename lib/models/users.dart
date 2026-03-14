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
  int points;
  String? imageUrl;

  User({
    this.id,
    required this.name,
    required this.lastName,
    required this.email,
    required this.password,
    this.phone,
    required this.dateOfBirth,
    this.role = UserRole.user,
    this.points = 300,
    this.imageUrl,
  });

  // Convert User instance to JSON
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'Name': name,
      'LastName': lastName,
      'Email': email,
      'Password': password,
      'DateOfBirth': dateOfBirth.toIso8601String(),
      'Role': role.value,
      'Points': points,
    };
    
    // Only include Id if it's not null
    if (id != null) {
      json['Id'] = id;
    }
    
    // Only include Phone if it's not null
    if (phone != null) {
      json['Phone'] = phone;
    }
    
    // Only include ImageUrl if it's not null
    if (imageUrl != null) {
      json['ImageUrl'] = imageUrl;
    }
    
    return json;
  }

  // Create User instance from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    // Handle role value from backend (try both Pascal and camel case)
    UserRole userRole = UserRole.user; // default
    dynamic roleValue = json['Role'] ?? json['role'];
    if (roleValue != null) {
      if (roleValue is int) {
        userRole = UserRole.fromValue(roleValue);
      } else if (roleValue is String) {
        userRole = roleValue.toLowerCase() == 'admin' ? UserRole.admin : UserRole.user;
      }
    }
    
    return User(
      id: (json['Id'] ?? json['id']) as int?,
      name: (json['Name'] ?? json['name']) as String,
      lastName: (json['LastName'] ?? json['lastName']) as String,
      email: (json['Email'] ?? json['email']) as String,
      password: (json['Password'] ?? json['password']) as String,
      phone: (json['Phone'] ?? json['phone']) as String?,
      dateOfBirth: DateTime.parse((json['DateOfBirth'] ?? json['dateOfBirth']) as String),
      role: userRole,
      points: (json['Points'] ?? json['points'] ?? 300) as int,
      imageUrl: (json['ImageUrl'] ?? json['imageUrl']) as String?,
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
    int? points,
    String? imageUrl,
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
      points: points ?? this.points,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}