import 'package:cloud_firestore/cloud_firestore.dart';

/// [UserRole] defines the access levels within the KSCOS ecosystem.
enum UserRole {
  student,
  shopOwner,
  admin;

  /// Converts a [String] to a [UserRole]. Defaults to [student] if no match is found.
  static UserRole fromString(String role) {
    return UserRole.values.firstWhere(
      (e) => e.name.toLowerCase() == role.toLowerCase(),
      orElse: () => UserRole.student,
    );
  }

  /// Converts the [UserRole] enum to a Firestore-friendly [String].
  String toMapString() => name;
}

/// [UserModel] represents a production-level User entity for the KIOT Smart Campus Ordering System.
/// 
/// This model is designed to be immutable and compatible with Firebase Firestore,
/// following Clean Architecture principles.
class UserModel {
  // Basic Information
  final String uid;
  final String name;
  final String email;

  // Student Information (Campus Specific)
  final String registerNumber;
  final String department;
  final String year;

  // Role Information
  final UserRole role;

  // Profile Information
  final String? profileImage;
  final String? phoneNumber;

  // Account Status
  final bool isActive;
  final bool isEmailVerified;

  // Time Information
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Production-level immutable constructor
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.registerNumber,
    required this.department,
    required this.year,
    required this.role,
    this.profileImage,
    this.phoneNumber,
    this.isActive = true,
    this.isEmailVerified = false,
    required this.createdAt,
    this.updatedAt,
  });

  /// Factory constructor to create a [UserModel] from a Firestore [DocumentSnapshot].
  /// 
  /// Handles potential null values and type conversions from Firestore [Timestamp].
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};
    
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      registerNumber: data['registerNumber'] ?? '',
      department: data['department'] ?? '',
      year: data['year'] ?? '',
      role: UserRole.fromString(data['role'] ?? 'student'),
      profileImage: data['profileImage'],
      phoneNumber: data['phoneNumber'],
      isActive: data['isActive'] ?? true,
      isEmailVerified: data['isEmailVerified'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Converts the [UserModel] into a [Map] for Firestore storage.
  /// 
  /// Uses [FieldValue.serverTimestamp()] for [updatedAt] when writing to the database
  /// to ensure consistent server-side timing.
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'registerNumber': registerNumber,
      'department': department,
      'year': year,
      'role': role.toMapString(),
      'profileImage': profileImage,
      'phoneNumber': phoneNumber,
      'isActive': isActive,
      'isEmailVerified': isEmailVerified,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
    };
  }

  /// Creates a copy of the current [UserModel] with updated fields.
  /// 
  /// Useful for state management (e.g., Bloc, Provider) and partial updates.
  UserModel copyWith({
    String? name,
    String? email,
    String? registerNumber,
    String? department,
    String? year,
    UserRole? role,
    String? profileImage,
    String? phoneNumber,
    bool? isActive,
    bool? isEmailVerified,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      registerNumber: registerNumber ?? this.registerNumber,
      department: department ?? this.department,
      year: year ?? this.year,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isActive: isActive ?? this.isActive,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // --- Helper Methods ---

  /// Returns the role as a formatted string.
  String roleToString() => role.toMapString();

  /// Validates if the user has a specific role.
  bool hasRole(UserRole roleToCheck) => role == roleToCheck;

  /// Convenience getters for role checking.
  bool get isStudent => role == UserRole.student;
  bool get isShopOwner => role == UserRole.shopOwner;
  bool get isAdmin => role == UserRole.admin;

  /// Check if the profile is complete enough for campus transactions.
  bool get isProfileComplete => 
      name.isNotEmpty && 
      registerNumber.isNotEmpty && 
      department.isNotEmpty && 
      phoneNumber != null;

  // --- Future Ready Fields (Placeholders) ---
  // List<String>? favoriteShops;
  // List<String>? orderHistoryRefs;
  // Map<String, dynamic>? aiPreferences;
  // String? studentIdCardUrl;
  // Map<String, dynamic>? attendanceData;
}
