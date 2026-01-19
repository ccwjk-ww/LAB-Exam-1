import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/subject.dart';
import '../models/homework.dart';

class SubjectProvider extends ChangeNotifier {
  List<Subject> _subjects = [];
  String _searchQuery = '';

  List<Subject> get subjects {
    if (_searchQuery.isEmpty) {
      return List.from(_subjects);
    }
    return _subjects
        .where((subject) =>
        subject.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  String get searchQuery => _searchQuery;

  SubjectProvider() {
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final subjectsJson = prefs.getString('subjects') ?? '[]';
    final List<dynamic> subjectsList = json.decode(subjectsJson);
    _subjects = subjectsList.map((json) => Subject.fromJson(json)).toList();
    notifyListeners();
  }

  Future<void> _saveSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final subjectsJson =
    json.encode(_subjects.map((s) => s.toJson()).toList());
    await prefs.setString('subjects', subjectsJson);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> addSubject(Subject subject) async {
    _subjects.add(subject);
    await _saveSubjects();
    notifyListeners();
  }

  Future<void> updateSubject(String id, Subject updatedSubject) async {
    final index = _subjects.indexWhere((s) => s.id == id);
    if (index != -1) {
      _subjects[index] = updatedSubject;
      await _saveSubjects();
      notifyListeners();
    }
  }

  Future<void> deleteSubject(String id) async {
    _subjects.removeWhere((s) => s.id == id);
    await _saveSubjects();
    notifyListeners();
  }

  Future<void> addHomework(String subjectId, Homework homework) async {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    subject.homeworks.add(homework);
    await _saveSubjects();
    notifyListeners();
  }

  Future<void> updateHomework(
      String subjectId, String homeworkId, Homework updatedHomework) async {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    final index = subject.homeworks.indexWhere((h) => h.id == homeworkId);
    if (index != -1) {
      subject.homeworks[index] = updatedHomework;
      await _saveSubjects();
      notifyListeners();
    }
  }

  Future<void> deleteHomework(String subjectId, String homeworkId) async {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    subject.homeworks.removeWhere((h) => h.id == homeworkId);
    await _saveSubjects();
    notifyListeners();
  }

  Future<void> reorderSubjects(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = _subjects.removeAt(oldIndex);
    _subjects.insert(newIndex, item);
    await _saveSubjects();
    notifyListeners();
  }

  Future<void> reorderHomeworks(
      String subjectId, int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    final item = subject.homeworks.removeAt(oldIndex);
    subject.homeworks.insert(newIndex, item);
    await _saveSubjects();
    notifyListeners();
  }

  Subject? getSubjectById(String id) {
    try {
      return _subjects.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  Homework? getHomeworkById(String subjectId, String homeworkId) {
    try {
      final subject = _subjects.firstWhere((s) => s.id == subjectId);
      return subject.homeworks.firstWhere((h) => h.id == homeworkId);
    } catch (e) {
      return null;
    }
  }
}