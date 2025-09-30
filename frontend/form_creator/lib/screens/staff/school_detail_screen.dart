// lib/screens/staff/school_detail_screen.dart
// ENSURE THIS IS A StatelessWidget AND NO initState/didChangeDependencies methods ARE PRESENT

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:form_creator/models/school_model.dart';
import 'package:form_creator/models/class_model.dart';
import 'package:form_creator/providers/class_provider.dart';
import 'package:form_creator/screens/staff/class_detail_screen.dart';

class SchoolDetailScreen extends StatelessWidget { // <--- THIS MUST BE StatelessWidget
  final School school;

  const SchoolDetailScreen({super.key, required this.school});

  // There should be NO initState() or didChangeDependencies() methods in this class or its State class.
  // As this is a StatelessWidget, it doesn't have a State object, so these methods are impossible here.

  void _showAddEditClassDialog(BuildContext context, int schoolId, {SchoolClass? schoolClass}) {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController _nameController = TextEditingController(text: schoolClass?.name ?? '');

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        print('TRACE: Building Add/Edit Class Dialog.');
        final classProvider = Provider.of<ClassProvider>(dialogContext, listen: false); // Correct usage
        print('TRACE: ClassProvider successfully accessed within dialog context for dialog.');

        return AlertDialog(
          title: Text(schoolClass == null ? 'Add New Class' : 'Edit Class'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Class Name (e.g., 1, 10, LKG)'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter class name';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: classProvider.isLoading
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        final newClass = SchoolClass(
                          id: schoolClass?.id ?? 0,
                          name: _nameController.text,
                          school: schoolId,
                          schoolName: '',
                        );

                        bool success;
                        if (schoolClass == null) {
                          success = await classProvider.addClass(newClass);
                        } else {
                          success = await classProvider.updateClass(newClass);
                        }

                        if (dialogContext.mounted) {
                          if (success) {
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text('${schoolClass == null ? 'Added' : 'Updated'} class successfully!')),
                            );
                          } else {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text(classProvider.errorMessage ?? 'Operation failed!')),
                            );
                          }
                        }
                      }
                    },
              child: classProvider.isLoading
                  ? const CircularProgressIndicator()
                  : Text(schoolClass == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    print('TRACE: SchoolDetailScreen build method called.'); // Renamed trace
    return Scaffold(
      appBar: AppBar(
        title: Text('${school.name} - Classes'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditClassDialog(context, school.id),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              print('TRACE: Refresh button pressed. Fetching classes.');
              Provider.of<ClassProvider>(context, listen: false).fetchClasses(school.id);
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'School: ${school.name}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                if (school.address != null && school.address!.isNotEmpty)
                  Text('Address: ${school.address}', style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: Consumer<ClassProvider>(
              builder: (context, classProvider, child) {
                print('TRACE: Consumer<ClassProvider> builder called. IsLoading: ${classProvider.isLoading}, Classes count: ${classProvider.classes.length}');

                if (classProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (classProvider.errorMessage != null) {
                  return Center(
                    child: Text('Error: ${classProvider.errorMessage}'),
                  );
                } else if (classProvider.classes.isEmpty) {
                  return const Center(
                    child: Text(
                      'No classes found for this school. Add a new class to get started!',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  );
                } else {
                  return ListView.builder(
                    itemCount: classProvider.classes.length,
                    itemBuilder: (context, index) {
                      final schoolClass = classProvider.classes[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        elevation: 3,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: const Icon(Icons.class_, color: Colors.indigo, size: 40),
                          title: Text(
                            'Class: ${schoolClass.name}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Text('School: ${schoolClass.schoolName ?? 'N/A'}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _showAddEditClassDialog(context, school.id, schoolClass: schoolClass),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Confirm Delete'),
                                      content: Text('Are you sure you want to delete Class ${schoolClass.name}?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                                        ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    final classProviderForDelete = Provider.of<ClassProvider>(context, listen: false);
                                    final success = await classProviderForDelete.deleteClass(schoolClass.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(success ? 'Class deleted!' : classProviderForDelete.errorMessage ?? 'Delete failed!')),
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            print('TRACE: Tapped Class ${schoolClass.name}. Navigating to ClassDetailScreen.');
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ClassDetailScreen(schoolClass: schoolClass),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}