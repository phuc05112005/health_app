class Member {
  final String id;
  final int roleId;
  final String? roleName;
  final String email;
  final String password;
  final String givenName;
  final String surname;
  final int isVerified;
  final String? otp;
  final String? avatar;

  Member({
    required this.id,
    required this.roleId,
    required this.roleName,
    required this.email,
    required this.password,
    required this.givenName,
    required this.surname,
    this.isVerified = 1,
    this.otp,
    this.avatar,
  });

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'],
      roleId: map['roleId'],
      roleName: map.containsKey('roleName') ? map['roleName'] : null,
      email: map['email'],
      password: map['password'],
      givenName: map['givenName'],
      surname: map['surname'],
      isVerified: (map['isVerified'] as num?)?.toInt() ?? 1,
      otp: map['otp'],
      avatar: map['avatar'],
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'roleId': roleId,
      'email': email,
      'password': password,
      'givenName': givenName,
      'surname': surname,
      'isVerified': isVerified,
      'otp': otp,
      'avatar': avatar,
    };
  }
}
