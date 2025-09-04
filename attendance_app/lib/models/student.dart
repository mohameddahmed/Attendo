class Student {
  final String id;
  final String userId; // Owner of this student record
  final String name;
  final String? studentId;
  final String? email;
  final String? phone;
  final String? department;
  final String? course;
  final DateTime createdAt;
  final bool isActive;

  Student({
    required this.id,
    required this.userId,
    required this.name,
    this.studentId,
    this.email,
    this.phone,
    this.department,
    this.course,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'studentId': studentId,
      'email': email,
      'phone': phone,
      'department': department,
      'course': course,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      userId: json['userId'],
      name: json['name'],
      studentId: json['studentId'],
      email: json['email'],
      phone: json['phone'],
      department: json['department'],
      course: json['course'],
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'] ?? true,
    );
  }

  Student copyWith({
    String? id,
    String? userId,
    String? name,
    String? studentId,
    String? email,
    String? phone,
    String? department,
    String? course,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Student(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      course: course ?? this.course,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'Student(id: $id, name: $name, studentId: $studentId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Student && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

