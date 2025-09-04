import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';

class StudentService {
  static const String _studentsKey = 'students';

  // Generate unique ID
  static String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(9999).toString();
  }

  // Add a new student for a specific user
  static Future<bool> addStudent({
    required String userId,
    required String name,
    String? studentId,
    String? email,
    String? phone,
    String? department,
    String? course,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final students = await _getAllStudents();

      // Check if student with same name already exists for this user
      if (students.any((student) =>
          student.userId == userId &&
          student.name.toLowerCase() == name.toLowerCase())) {
        return false; // Student already exists
      }

      // Create new student
      final newStudent = Student(
        id: _generateId(),
        userId: userId,
        name: name,
        studentId: studentId,
        email: email,
        phone: phone,
        department: department,
        course: course,
        createdAt: DateTime.now(),
        isActive: true,
      );

      // Add to students list
      students.add(newStudent);
      await _saveAllStudents(students);

      return true;
    } catch (e) {
      print('Error adding student: $e');
      return false;
    }
  }

  // Get all students for a specific user
  static Future<List<Student>> getStudentsForUser(String userId) async {
    try {
      final allStudents = await _getAllStudents();
      return allStudents
          .where((student) => student.userId == userId && student.isActive)
          .toList();
    } catch (e) {
      print('Error getting students for user: $e');
      return [];
    }
  }

  // Get a specific student by ID
  static Future<Student?> getStudentById(
      String studentId, String userId) async {
    try {
      final students = await getStudentsForUser(userId);
      return students.firstWhere(
        (student) => student.id == studentId,
        orElse: () => throw Exception('Student not found'),
      );
    } catch (e) {
      print('Error getting student by ID: $e');
      return null;
    }
  }

  // Update student information
  static Future<bool> updateStudent({
    required String studentId,
    required String userId,
    String? name,
    String? studentIdNumber,
    String? email,
    String? phone,
    String? department,
    String? course,
  }) async {
    try {
      final students = await _getAllStudents();
      final studentIndex = students.indexWhere(
          (student) => student.id == studentId && student.userId == userId);

      if (studentIndex != -1) {
        final updatedStudent = students[studentIndex].copyWith(
          name: name,
          studentId: studentIdNumber,
          email: email,
          phone: phone,
          department: department,
          course: course,
        );

        students[studentIndex] = updatedStudent;
        await _saveAllStudents(students);

        return true;
      }

      return false;
    } catch (e) {
      print('Error updating student: $e');
      return false;
    }
  }

  // Delete a student (soft delete by setting isActive to false)
  static Future<bool> deleteStudent(String studentId, String userId) async {
    try {
      final students = await _getAllStudents();
      final studentIndex = students.indexWhere(
          (student) => student.id == studentId && student.userId == userId);

      if (studentIndex != -1) {
        final updatedStudent = students[studentIndex].copyWith(
          isActive: false,
        );

        students[studentIndex] = updatedStudent;
        await _saveAllStudents(students);

        return true;
      }

      return false;
    } catch (e) {
      print('Error deleting student: $e');
      return false;
    }
  }

  // Search students by name for a specific user
  static Future<List<Student>> searchStudents(
      String userId, String query) async {
    try {
      final students = await getStudentsForUser(userId);
      if (query.isEmpty) return students;

      return students
          .where((student) =>
              student.name.toLowerCase().contains(query.toLowerCase()) ||
              (student.studentId?.toLowerCase().contains(query.toLowerCase()) ??
                  false) ||
              (student.email?.toLowerCase().contains(query.toLowerCase()) ??
                  false))
          .toList();
    } catch (e) {
      print('Error searching students: $e');
      return [];
    }
  }

  // Get student statistics for a user
  static Future<Map<String, int>> getStudentStats(String userId) async {
    try {
      final students = await getStudentsForUser(userId);
      final totalStudents = students.length;

      // Count by department
      final departmentCounts = <String, int>{};
      for (final student in students) {
        final dept = student.department ?? 'Unknown';
        departmentCounts[dept] = (departmentCounts[dept] ?? 0) + 1;
      }

      // Count by course
      final courseCounts = <String, int>{};
      for (final student in students) {
        final course = student.course ?? 'Unknown';
        courseCounts[course] = (courseCounts[course] ?? 0) + 1;
      }

      return {
        'total': totalStudents,
        'departments': departmentCounts.length,
        'courses': courseCounts.length,
      };
    } catch (e) {
      print('Error getting student stats: $e');
      return {
        'total': 0,
        'departments': 0,
        'courses': 0,
      };
    }
  }

  // Export students data for a specific user
  static Future<String> exportStudentsData(String userId) async {
    try {
      final students = await getStudentsForUser(userId);
      final jsonList = students.map((s) => s.toJson()).toList();
      return jsonEncode(jsonList);
    } catch (e) {
      print('Error exporting students data: $e');
      return '[]';
    }
  }

  // Import students data for a specific user
  static Future<bool> importStudentsData(String userId, String jsonData) async {
    try {
      final jsonList = jsonDecode(jsonData) as List;
      final importedStudents =
          jsonList.map((json) => Student.fromJson(json)).toList();

      // Update user ID for imported students
      for (final student in importedStudents) {
        student.copyWith(userId: userId);
      }

      final existingStudents = await _getAllStudents();
      existingStudents.addAll(importedStudents);
      await _saveAllStudents(existingStudents);

      return true;
    } catch (e) {
      print('Error importing students data: $e');
      return false;
    }
  }

  // Helper methods
  static Future<List<Student>> _getAllStudents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentsJson = prefs.getString(_studentsKey);
      if (studentsJson != null) {
        final List<dynamic> jsonList = jsonDecode(studentsJson);
        return jsonList.map((json) => Student.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting all students: $e');
      return [];
    }
  }

  static Future<void> _saveAllStudents(List<Student> students) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = students.map((student) => student.toJson()).toList();
      await prefs.setString(_studentsKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving all students: $e');
    }
  }
}

