import 'package:flutter/foundation.dart';

class Users{
  String? uid;
  String? mood;

  Users({required this.uid, required this.mood});

  factory Users.fromJson(Map<String, dynamic> json) {
    return Users(
      uid: json['uid'],
      mood: json['mood'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'mood': mood,
    };
  }
}