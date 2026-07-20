import 'dart:convert';

// ====================================================
// STATIC CONSTANTS
// ====================================================

class UserRoles {
  static const String student = 'student';
  static const String admin = 'admin';
  static const String shopOwner = 'shop_owner';
  static const String guest = 'guest';
}

// ====================================================
// CLASS
// ====================================================

/// A production-ready immutable model representing a user in the KSCOS system.
class UserModel {
  // Fields
  final String id;
  final String studentId;
  final String rollNumber;
  final String registerNumber;
  final String name;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String department;
  final String section;
  final String batch;
  final int year;
  final String role;
  final String gender;
  final String profileImage;
  final String coverImage;
  final String bio;
  final String address;
  final double walletBalance;
  final int rewardPoints;
  final bool isVerified;
  final bool isActive;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic> preferences;
  final Map<String, dynamic> settings;
  final List<String> favoriteProducts;
  final List<String> favoriteShops;
  final List<String> recentSearches;

  // Static Constants accessors
  static const String studentRole = UserRoles.student;
  static const String adminRole = UserRoles.admin;
  static const String shopOwnerRole = UserRoles.shopOwner;
  static const String guestRole = UserRoles.guest;

  // ====================================================
  // CONSTRUCTORS
  // ====================================================

  const UserModel({
    required this.id,
    required this.studentId,
    required this.rollNumber,
    required this.registerNumber,
    required this.name,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.department,
    required this.section,
    required this.batch,
    required this.year,
    required this.role,
    required this.gender,
    required this.profileImage,
    required this.coverImage,
    required this.bio,
    required this.address,
    required this.walletBalance,
    required this.rewardPoints,
    required this.isVerified,
    required this.isActive,
    required this.isEmailVerified,
    required this.isPhoneVerified,
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.createdAt,
    required this.updatedAt,
    this.lastLoginAt,
    required this.preferences,
    required this.settings,
    required this.favoriteProducts,
    required this.favoriteShops,
    required this.recentSearches,
  });

  factory UserModel.empty() {
    final now = DateTime.now();
    return UserModel(
      id: '',
      studentId: '',
      rollNumber: '',
      registerNumber: '',
      name: '',
      firstName: '',
      lastName: '',
      email: '',
      phone: '',
      department: '',
      section: '',
      batch: '',
      year: 0,
      role: guestRole,
      gender: '',
      profileImage: '',
      coverImage: '',
      bio: '',
      address: '',
      walletBalance: 0.0,
      rewardPoints: 0,
      isVerified: false,
      isActive: true,
      isEmailVerified: false,
      isPhoneVerified: false,
      notificationsEnabled: true,
      darkModeEnabled: false,
      createdAt: now,
      updatedAt: now,
      lastLoginAt: null,
      preferences: {},
      settings: {},
      favoriteProducts: [],
      favoriteShops: [],
      recentSearches: [],
    );
  }

  factory UserModel.guest() {
    return UserModel.empty().copyWith(role: guestRole);
  }

  factory UserModel.student({
    required String id,
    required String email,
    required String studentId,
  }) {
    return UserModel.empty().copyWith(
      id: id,
      email: email,
      studentId: studentId,
      role: studentRole,
    );
  }

  factory UserModel.admin({
    required String id,
    required String email,
  }) {
    return UserModel.empty().copyWith(
      id: id,
      email: email,
      role: adminRole,
      isVerified: true,
    );
  }

  factory UserModel.shopOwner({
    required String id,
    required String email,
  }) {
    return UserModel.empty().copyWith(
      id: id,
      email: email,
      role: shopOwnerRole,
    );
  }

  // ====================================================
  // SERIALIZATION
  // ====================================================

  UserModel copyWith({
    String? id,
    String? studentId,
    String? rollNumber,
    String? registerNumber,
    String? name,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? department,
    String? section,
    String? batch,
    int? year,
    String? role,
    String? gender,
    String? profileImage,
    String? coverImage,
    String? bio,
    String? address,
    double? walletBalance,
    int? rewardPoints,
    bool? isVerified,
    bool? isActive,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? notificationsEnabled,
    bool? darkModeEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? preferences,
    Map<String, dynamic>? settings,
    List<String>? favoriteProducts,
    List<String>? favoriteShops,
    List<String>? recentSearches,
  }) {
    return UserModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      rollNumber: rollNumber ?? this.rollNumber,
      registerNumber: registerNumber ?? this.registerNumber,
      name: name ?? this.name,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      section: section ?? this.section,
      batch: batch ?? this.batch,
      year: year ?? this.year,
      role: role ?? this.role,
      gender: gender ?? this.gender,
      profileImage: profileImage ?? this.profileImage,
      coverImage: coverImage ?? this.coverImage,
      bio: bio ?? this.bio,
      address: address ?? this.address,
      walletBalance: walletBalance ?? this.walletBalance,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      preferences: preferences ?? this.preferences,
      settings: settings ?? this.settings,
      favoriteProducts: favoriteProducts ?? this.favoriteProducts,
      favoriteShops: favoriteShops ?? this.favoriteShops,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'rollNumber': rollNumber,
      'registerNumber': registerNumber,
      'name': name,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'department': department,
      'section': section,
      'batch': batch,
      'year': year,
      'role': role,
      'gender': gender,
      'profileImage': profileImage,
      'coverImage': coverImage,
      'bio': bio,
      'address': address,
      'walletBalance': walletBalance,
      'rewardPoints': rewardPoints,
      'isVerified': isVerified,
      'isActive': isActive,
      'isEmailVerified': isEmailVerified,
      'isPhoneVerified': isPhoneVerified,
      'notificationsEnabled': notificationsEnabled,
      'darkModeEnabled': darkModeEnabled,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'preferences': preferences,
      'settings': settings,
      'favoriteProducts': favoriteProducts,
      'favoriteShops': favoriteShops,
      'recentSearches': recentSearches,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? '',
      rollNumber: map['rollNumber'] ?? '',
      registerNumber: map['registerNumber'] ?? '',
      name: map['name'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      department: map['department'] ?? '',
      section: map['section'] ?? '',
      batch: map['batch'] ?? '',
      year: (map['year'] ?? 0) as int,
      role: map['role'] ?? guestRole,
      gender: map['gender'] ?? '',
      profileImage: map['profileImage'] ?? '',
      coverImage: map['coverImage'] ?? '',
      bio: map['bio'] ?? '',
      address: map['address'] ?? '',
      walletBalance: (map['walletBalance'] ?? 0.0).toDouble(),
      rewardPoints: (map['rewardPoints'] ?? 0) as int,
      isVerified: map['isVerified'] ?? false,
      isActive: map['isActive'] ?? true,
      isEmailVerified: map['isEmailVerified'] ?? false,
      isPhoneVerified: map['isPhoneVerified'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      darkModeEnabled: map['darkModeEnabled'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
      lastLoginAt: map['lastLoginAt'] != null
          ? DateTime.parse(map['lastLoginAt'])
          : null,
      preferences: Map<String, dynamic>.from(map['preferences'] ?? {}),
      settings: Map<String, dynamic>.from(map['settings'] ?? {}),
      favoriteProducts: List<String>.from(map['favoriteProducts'] ?? []),
      favoriteShops: List<String>.from(map['favoriteShops'] ?? []),
      recentSearches: List<String>.from(map['recentSearches'] ?? []),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source));

  // ====================================================
  // HELPER GETTERS
  // ====================================================

  String get displayName => name.isNotEmpty ? name : '$firstName $lastName'.trim();

  String get fullDisplayName {
    final combined = '$firstName $lastName'.trim();
    return combined.isNotEmpty ? combined : (name.isNotEmpty ? name : 'User');
  }

  String get initials {
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    } else if (name.isNotEmpty) {
      final parts = name.split(' ');
      if (parts.length > 1) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return name[0].toUpperCase();
    }
    return 'U';
  }

  String get profileImageOrPlaceholder => profileImage.isNotEmpty
      ? profileImage
      : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(fullDisplayName)}&background=random';

  String get coverImageOrPlaceholder => coverImage.isNotEmpty
      ? coverImage
      : 'https://via.placeholder.com/800x200?text=KSCOS';

  bool get isStudent => role == studentRole;
  bool get isAdmin => role == adminRole;
  bool get isShopOwner => role == shopOwnerRole;
  bool get isGuest => role == guestRole;

  bool get hasProfileImage => profileImage.isNotEmpty;
  bool get hasCoverImage => coverImage.isNotEmpty;
  bool get hasWallet => walletBalance > 0;
  bool get hasRewards => rewardPoints > 0;
  bool get isPremium => rewardPoints >= 1000;

  String get formattedDepartment => department.toUpperCase();
  String get formattedBatch => batch.isNotEmpty ? 'Batch $batch' : '';
  String get formattedRole => role.replaceAll('_', ' ').toUpperCase();

  bool get isProfileCompleted =>
      name.isNotEmpty &&
      email.isNotEmpty &&
      (isStudent ? studentId.isNotEmpty : true);

  bool get isContactCompleted => email.isNotEmpty && phone.isNotEmpty;
  bool get hasNotificationsEnabled => notificationsEnabled;

  // ====================================================
  // VALIDATION HELPERS
  // ====================================================

  bool get hasValidEmail {
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  bool get hasValidPhone {
    final phoneRegex = RegExp(r'^\+?[0-9]{10,12}$');
    return phoneRegex.hasMatch(phone);
  }

  bool get hasValidStudentId {
    if (!isStudent) return true;
    return studentId.isNotEmpty && studentId.length >= 5;
  }

  bool get hasMinimumProfileData =>
      firstName.isNotEmpty && lastName.isNotEmpty && email.isNotEmpty;

  // ====================================================
  // UTILITY METHODS
  // ====================================================

  Map<String, dynamic> toFirestore() => toMap();

  static UserModel fromFirestore(Map<String, dynamic> data, String docId) {
    final map = Map<String, dynamic>.from(data);
    map['id'] = docId;
    return UserModel.fromMap(map);
  }

  UserModel merge(UserModel other) {
    return copyWith(
      name: other.name.isNotEmpty ? other.name : name,
      firstName: other.firstName.isNotEmpty ? other.firstName : firstName,
      lastName: other.lastName.isNotEmpty ? other.lastName : lastName,
      phone: other.phone.isNotEmpty ? other.phone : phone,
      profileImage: other.profileImage.isNotEmpty ? other.profileImage : profileImage,
      updatedAt: DateTime.now(),
    );
  }

  UserModel updateLastLogin() {
    final now = DateTime.now();
    return copyWith(lastLoginAt: now, updatedAt: now);
  }

  UserModel clearRecentSearches() {
    return copyWith(recentSearches: [], updatedAt: DateTime.now());
  }

  UserModel addRecentSearch(String query) {
    if (query.isEmpty) return this;
    final updated = List<String>.from(recentSearches);
    updated.remove(query);
    updated.insert(0, query);
    if (updated.length > 10) updated.removeLast();
    return copyWith(recentSearches: updated, updatedAt: DateTime.now());
  }

  UserModel addFavoriteProduct(String productId) {
    if (favoriteProducts.contains(productId)) return this;
    return copyWith(
      favoriteProducts: [...favoriteProducts, productId],
      updatedAt: DateTime.now(),
    );
  }

  UserModel removeFavoriteProduct(String productId) {
    return copyWith(
      favoriteProducts: favoriteProducts.where((id) => id != productId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  UserModel addFavoriteShop(String shopId) {
    if (favoriteShops.contains(shopId)) return this;
    return copyWith(
      favoriteShops: [...favoriteShops, shopId],
      updatedAt: DateTime.now(),
    );
  }

  UserModel removeFavoriteShop(String shopId) {
    return copyWith(
      favoriteShops: favoriteShops.where((id) => id != shopId).toList(),
      updatedAt: DateTime.now(),
    );
  }

  UserModel toggleNotification() {
    return copyWith(
      notificationsEnabled: !notificationsEnabled,
      updatedAt: DateTime.now(),
    );
  }

  UserModel toggleDarkMode() {
    return copyWith(
      darkModeEnabled: !darkModeEnabled,
      updatedAt: DateTime.now(),
    );
  }

  // ====================================================
  // PRIVATE HELPERS
  // ====================================================

  // Private helpers would go here if logic was shared between methods
  // Given the simplicity of the logic, most is inline for performance.

  // ====================================================
  // OVERRIDES
  // ====================================================

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id && other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => id.hashCode ^ updatedAt.hashCode;
}
