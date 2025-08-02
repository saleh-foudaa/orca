class User {
  final String id;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String accountType;
  final String status;
  final DateTime createdAt;
  final String username;
  final String? token; // ⚠️ تم جعل التوكن قابلاً للـ null

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.accountType,
    required this.status,
    required this.createdAt,
    required this.username,
    this.token, // ⚠️ تم جعل التوكن اختياريًا في الـ constructor
  });

  factory User.fromJson(Map<String, dynamic> json, String? authToken) {
    return User(
      id: json['_id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      mobileNumber: json['mobileNumber'] as String,
      accountType: json['accountType'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      username: json['username'] as String,
      token: authToken, // ⚠️ تمرير الـ authToken كما هو (يمكن أن يكون null)
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'mobileNumber': mobileNumber,
      'accountType': accountType,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'username': username,
      'token': token, // تضمين التوكن في الـ JSON إذا كان موجوداً
    };
  }
}
