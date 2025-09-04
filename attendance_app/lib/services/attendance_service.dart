import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class AttendanceRecord {
  final String id;
  final String userId; // Owner of this attendance record
  final String studentName;
  final String? studentId;
  final String? qrData;
  final DateTime timestamp;
  final String status;
  final String? notes;

  AttendanceRecord({
    required this.id,
    required this.userId,
    required this.studentName,
    this.studentId,
    this.qrData,
    required this.timestamp,
    this.status = 'Present',
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'studentName': studentName,
      'studentId': studentId,
      'qrData': qrData,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'],
      userId: json['userId'],
      studentName: json['studentName'],
      studentId: json['studentId'],
      qrData: json['qrData'],
      timestamp: DateTime.parse(json['timestamp']),
      status: json['status'] ?? 'Present',
      notes: json['notes'],
    );
  }

  AttendanceRecord copyWith({
    String? id,
    String? userId,
    String? studentName,
    String? studentId,
    String? qrData,
    DateTime? timestamp,
    String? status,
    String? notes,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      studentName: studentName ?? this.studentName,
      studentId: studentId ?? this.studentId,
      qrData: qrData ?? this.qrData,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

class AttendanceService {
  static const String _storageKey = 'attendance_records';

  // Generate unique ID
  static String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        DateTime.now().microsecond.toString();
  }

  // Save attendance record for a specific user
  static Future<bool> saveAttendance({
    required String userId,
    required String studentName,
    String? studentId,
    String? qrData,
    String? notes,
    String status = 'Present',
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final records = await _getAllAttendanceRecords();

      // Create new attendance record
      final newRecord = AttendanceRecord(
        id: _generateId(),
        userId: userId,
        studentName: studentName,
        studentId: studentId,
        qrData: qrData,
        timestamp: DateTime.now(),
        status: status,
        notes: notes,
      );

      // Add new record
      records.add(newRecord);

      // Convert to JSON and save
      final jsonList = records.map((r) => r.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));

      return true;
    } catch (e) {
      print('Error saving attendance: $e');
      return false;
    }
  }

  // Get all attendance records for a specific user
  static Future<List<AttendanceRecord>> getAttendanceRecords(
      String userId) async {
    try {
      final allRecords = await _getAllAttendanceRecords();
      return allRecords.where((record) => record.userId == userId).toList();
    } catch (e) {
      print('Error getting attendance records: $e');
      return [];
    }
  }

  // Get attendance records for a specific date for a user
  static Future<List<AttendanceRecord>> getAttendanceForDate(
      String userId, DateTime date) async {
    try {
      final records = await getAttendanceRecords(userId);
      final dateString = DateFormat('yyyy-MM-dd').format(date);

      return records.where((record) {
        final recordDateString =
            DateFormat('yyyy-MM-dd').format(record.timestamp);
        return recordDateString == dateString;
      }).toList();
    } catch (e) {
      print('Error getting attendance for date: $e');
      return [];
    }
  }

  // Get attendance records for a specific student
  static Future<List<AttendanceRecord>> getAttendanceForStudent(
      String userId, String studentName) async {
    try {
      final records = await getAttendanceRecords(userId);
      return records
          .where((record) =>
              record.studentName.toLowerCase() == studentName.toLowerCase())
          .toList();
    } catch (e) {
      print('Error getting attendance for student: $e');
      return [];
    }
  }

  // Update attendance record
  static Future<bool> updateAttendanceRecord({
    required String recordId,
    required String userId,
    String? status,
    String? notes,
  }) async {
    try {
      final records = await _getAllAttendanceRecords();
      final recordIndex = records.indexWhere(
          (record) => record.id == recordId && record.userId == userId);

      if (recordIndex != -1) {
        final updatedRecord = records[recordIndex].copyWith(
          status: status,
          notes: notes,
        );

        records[recordIndex] = updatedRecord;
        await _saveAllAttendanceRecords(records);

        return true;
      }

      return false;
    } catch (e) {
      print('Error updating attendance record: $e');
      return false;
    }
  }

  // Delete attendance record
  static Future<bool> deleteAttendanceRecord(
      String recordId, String userId) async {
    try {
      final records = await _getAllAttendanceRecords();
      records.removeWhere(
          (record) => record.id == recordId && record.userId == userId);
      await _saveAllAttendanceRecords(records);

      return true;
    } catch (e) {
      print('Error deleting attendance record: $e');
      return false;
    }
  }

  // Get attendance statistics for a user
  static Future<Map<String, int>> getAttendanceStats(String userId) async {
    try {
      final records = await getAttendanceRecords(userId);
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      final monthlyRecords = records.where((record) {
        return record.timestamp.isAfter(startOfMonth);
      }).toList();

      int present = 0;
      int late = 0;
      int absent = 0;

      for (final record in monthlyRecords) {
        if (record.status == 'Present') {
          present++;
        } else if (record.status == 'Late') {
          late++;
        } else if (record.status == 'Absent') {
          absent++;
        }
      }

      return {
        'present': present,
        'late': late,
        'absent': absent,
        'total': monthlyRecords.length,
      };
    } catch (e) {
      print('Error getting attendance stats: $e');
      return {
        'present': 0,
        'late': 0,
        'absent': 0,
        'total': 0,
      };
    }
  }

  // Get attendance statistics for a specific student
  static Future<Map<String, int>> getStudentAttendanceStats(
      String userId, String studentName) async {
    try {
      final records = await getAttendanceForStudent(userId, studentName);
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      final monthlyRecords = records.where((record) {
        return record.timestamp.isAfter(startOfMonth);
      }).toList();

      int present = 0;
      int late = 0;
      int absent = 0;

      for (final record in monthlyRecords) {
        if (record.status == 'Present') {
          present++;
        } else if (record.status == 'Late') {
          late++;
        } else if (record.status == 'Absent') {
          absent++;
        }
      }

      return {
        'present': present,
        'late': late,
        'absent': absent,
        'total': monthlyRecords.length,
      };
    } catch (e) {
      print('Error getting student attendance stats: $e');
      return {
        'present': 0,
        'late': 0,
        'absent': 0,
        'total': 0,
      };
    }
  }

  // Clear all attendance records for a specific user
  static Future<bool> clearUserRecords(String userId) async {
    try {
      final allRecords = await _getAllAttendanceRecords();
      allRecords.removeWhere((record) => record.userId == userId);
      await _saveAllAttendanceRecords(allRecords);

      return true;
    } catch (e) {
      print('Error clearing user records: $e');
      return false;
    }
  }

  // Export attendance data for a specific user
  static Future<String> exportData(String userId) async {
    try {
      final records = await getAttendanceRecords(userId);
      final jsonList = records.map((r) => r.toJson()).toList();
      return jsonEncode(jsonList);
    } catch (e) {
      print('Error exporting data: $e');
      return '[]';
    }
  }

  // Import attendance data for a specific user
  static Future<bool> importData(String userId, String jsonData) async {
    try {
      final jsonList = jsonDecode(jsonData) as List;
      final records =
          jsonList.map((json) => AttendanceRecord.fromJson(json)).toList();

      // Update user ID for imported records
      for (final record in records) {
        record.copyWith(userId: userId);
      }

      final existingRecords = await _getAllAttendanceRecords();
      existingRecords.addAll(records);
      await _saveAllAttendanceRecords(existingRecords);

      return true;
    } catch (e) {
      print('Error importing data: $e');
      return false;
    }
  }

  // Helper methods
  static Future<List<AttendanceRecord>> _getAllAttendanceRecords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => AttendanceRecord.fromJson(json)).toList();
    } catch (e) {
      print('Error getting all attendance records: $e');
      return [];
    }
  }

  static Future<void> _saveAllAttendanceRecords(
      List<AttendanceRecord> records) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = records.map((r) => r.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving all attendance records: $e');
    }
  }
}
