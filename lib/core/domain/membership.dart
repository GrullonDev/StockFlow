enum MemberRole { owner, admin, operator_ }

class Membership {
  const Membership({
    required this.uid,
    required this.businessId,
    required this.role,
    required this.createdAt,
  });

  final String uid;
  final String businessId;
  final MemberRole role;
  final DateTime createdAt;

  factory Membership.fromJson(Map<String, dynamic> json) => Membership(
    uid: json['uid'] as String,
    businessId: json['businessId'] as String,
    role: MemberRole.values.firstWhere((e) => e.name == json['role']),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'businessId': businessId,
    'role': role.name,
    'createdAt': createdAt.toIso8601String(),
  };
}
