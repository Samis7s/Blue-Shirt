class PlayerRegistrationData {
  final String role;
  final String email;
  final String password;
  final String fullName;
  final String civilId;
  final String phone;
  final String gender;
  final String birthDate;
  final String ageGroup;
  final bool isMinor;
  final String nationality;
  final String education;
  final String workplace;
  final Map<String, String> contactInfo;
  final Map<String, dynamic> sportInfo;
  final Map<String, dynamic> healthInfo;
  final Map<String, dynamic> travelInfo;
  final bool dataDeclarationAccepted;

  const PlayerRegistrationData({
    required this.role,
    required this.email,
    required this.password,
    required this.fullName,
    required this.civilId,
    required this.phone,
    required this.gender,
    required this.birthDate,
    required this.ageGroup,
    required this.isMinor,
    required this.nationality,
    required this.education,
    required this.workplace,
    required this.contactInfo,
    required this.sportInfo,
    required this.healthInfo,
    required this.travelInfo,
    required this.dataDeclarationAccepted,
  });

  Map<String, dynamic> toUserDocument() {
    return {
      'displayName': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'status': 'pending',
    };
  }

  Map<String, dynamic> toRoleDocument(
    String uid, {
    Map<String, dynamic>? documents,
  }) {
    return {
      'uid': uid,
      'fullName': fullName,
      'civilId': civilId,
      'phone': phone,
      'email': email,
      'role': role,
      'gender': gender,
      'birthDate': birthDate,
      'ageGroup': ageGroup,
      'isMinor': isMinor,
      'nationality': nationality,
      'education': education,
      'workplace': workplace,
      'contactInfo': contactInfo,
      'sportInfo': sportInfo,
      if (healthInfo.isNotEmpty) 'healthInfo': healthInfo,
      'travelInfo': travelInfo,
      'documents': documents ?? const <String, dynamic>{},
      'dataDeclarationAccepted': dataDeclarationAccepted,
      'status': 'pending_review',
    };
  }

  Map<String, dynamic> toRequestSummary() {
    return {
      'fullName': fullName,
      'civilId': civilId,
      'phone': phone,
      'email': email,
      'sportType': sportInfo['sportType']?.toString() ?? '',
      'federationName': sportInfo['federationName']?.toString() ?? '',
      'clubName': sportInfo['clubName']?.toString() ?? '',
    };
  }
}
