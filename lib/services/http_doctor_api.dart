import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:medibook/contract/services.dart';
import 'package:http/http.dart' as http;
import 'package:medibook/models/doctor.dart';
import 'package:flutter/material.dart';

class HttpDoctorApi implements DoctorApi{
  final http.Client client;

  HttpDoctorApi({http.Client? client})
      : client = client ?? http.Client();

  @override
  Future<List<Doctor>> fetchDoctors() async{
    final response = await client.get(
      Uri.parse('https://api.npoint.io/d5efefdc4ac87721263d'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load doctors');
    }

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map((json) => Doctor.fromJson(json))
        .toList();

  }

}
