// lib/screens/staff/division_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:form_creator/models/division_model.dart';

class DivisionDetailScreen extends StatelessWidget {
  final Division division;

  const DivisionDetailScreen({super.key, required this.division});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${division.schoolName ?? 'N/A'} - ${division.className ?? 'N/A'} - Division ${division.name}'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Division: ${division.name}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text('Class: ${division.className ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
            Text('School: ${division.schoolName ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            const Text(
              'Students will be listed here...',
              style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic, color: Colors.grey),
            ),
            // Here we will add sections for Students
          ],
        ),
      ),
    );
  }
}