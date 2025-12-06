import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'database.dart';

class Job {
  String title;
  String company;
  String url;
  String location;

  Job({required this.title, required this.company, required this.url, required this.location});

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      title: json['title'] ?? 'Sem Título',
      company: json['company_name'] ?? 'Empresa',
      url: json['url'] ?? '',
      location: json['candidate_required_location'] ?? 'Remoto',
    );
  }
}

class JobProvider with ChangeNotifier {
  List<Job> jobs = [];
  List<Map<String, dynamic>> favorites = [];
  bool loading = false;
  int? currentUserId;

  Future<void> getJobs() async {
    loading = true;
    notifyListeners();

    try {
      var url = Uri.parse('https://remotive.com/api/remote-jobs?category=software-dev&limit=20');
      var response = await http.get(url);

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        var list = data['jobs'] as List;
        jobs = list.map((item) => Job.fromJson(item)).toList();
      }
    } catch (e) {
      print(e);
    }

    loading = false;
    notifyListeners();
  }

  Future<bool> login(String user, String pass) async {
    var userData = await DatabaseHelper().loginUser(user, pass);
    if (userData != null) {
      currentUserId = userData['id'];
      await loadFavorites();
      return true;
    }
    return false;
  }

  Future<void> register(String user, String pass) async {
    await DatabaseHelper().registerUser(user, pass);
  }

 
  void logout() {
    currentUserId = null;
    favorites = [];
    notifyListeners();
  }

  Future<void> saveFavorite(Job job) async {
    if (currentUserId != null) {
      await DatabaseHelper().addFavorite(currentUserId!, job.title, job.company, job.url, job.location);
      await loadFavorites();
    }
  }

  Future<void> loadFavorites() async {
    if (currentUserId != null) {
      favorites = await DatabaseHelper().getFavorites(currentUserId!);
      notifyListeners();
    }
  }
}