// lib/screens/staff/class_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:form_creator/models/class_model.dart';
import 'package:form_creator/models/division_model.dart'; // Import Division model
import 'package:form_creator/providers/division_provider.dart'; // Import DivisionProvider
import 'package:form_creator/screens/staff/division_detail_screen.dart';// Import SchoolClass model

class ClassDetailScreen extends StatelessWidget {
  final SchoolClass schoolClass;

  const ClassDetailScreen({super.key, required this.schoolClass});

  void _showAddEditDivisionDialog(BuildContext context, int schoolId, int classId, {Division? division}) {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController _nameController = TextEditingController(text: division?.name ?? '');

    final divisionProvider = Provider.of<DivisionProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(division == null ? 'Add New Division' : 'Edit Division'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Division Name (e.g., A, B, C)'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter division name';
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
              onPressed: divisionProvider.isLoading
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        final newDivision = Division(
                          id: division?.id ?? 0,
                          name: _nameController.text,
                          school: schoolId,
                          classObj: classId,
                          schoolName: '', // Not needed for sending
                          className: '', // Not needed for sending
                        );

                        bool success;
                        if (division == null) {
                          success = await divisionProvider.addDivision(newDivision);
                        } else {
                          success = await divisionProvider.updateDivision(newDivision);
                        }

                        if (dialogContext.mounted) {
                          if (success) {
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text('${division == null ? 'Added' : 'Updated'} division successfully!')),
                            );
                          } else {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text(divisionProvider.errorMessage ?? 'Operation failed!')),
                            );
                          }
                        }
                      }
                    },
              child: divisionProvider.isLoading
                  ? const CircularProgressIndicator()
                  : Text(division == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${schoolClass.schoolName ?? 'N/A'} - Class ${schoolClass.name}'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditDivisionDialog(context, schoolClass.school, schoolClass.id),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => Provider.of<DivisionProvider>(context, listen: false)
                .fetchDivisions(schoolId: schoolClass.school, classId: schoolClass.id),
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
                  'Class: ${schoolClass.name}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text('School: ${schoolClass.schoolName ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: Consumer<DivisionProvider>(
              builder: (context, divisionProvider, child) {
                // Fetch divisions if not already loaded for this class
                if (!divisionProvider.isLoading && divisionProvider.divisions.isEmpty && divisionProvider.errorMessage == null) {
                   WidgetsBinding.instance.addPostFrameCallback((_) {
                     divisionProvider.fetchDivisions(schoolId: schoolClass.school, classId: schoolClass.id);
                   });
                }

                if (divisionProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (divisionProvider.errorMessage != null) {
                  return Center(
                    child: Text('Error: ${divisionProvider.errorMessage}'),
                  );
                } else if (divisionProvider.divisions.isEmpty) {
                  return const Center(
                    child: Text(
                      'No divisions found for this class. Add a new division to get started!',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  );
                } else {
                  return ListView.builder(
                    itemCount: divisionProvider.divisions.length,
                    itemBuilder: (context, index) {
                      final division = divisionProvider.divisions[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        elevation: 3,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: const Icon(Icons.grid_on, color: Colors.purple, size: 40),
                          title: Text(
                            'Division: ${division.name}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Text('Class: ${division.className ?? 'N/A'} - School: ${division.schoolName ?? 'N/A'}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _showAddEditDivisionDialog(context, schoolClass.school, schoolClass.id, division: division),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Confirm Delete'),
                                      content: Text('Are you sure you want to delete Division ${division.name}?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                                        ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    final divisionProviderForDelete = Provider.of<DivisionProvider>(context, listen: false);
                                    final success = await divisionProviderForDelete.deleteDivision(division.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(success ? 'Division deleted!' : divisionProviderForDelete.errorMessage ?? 'Delete failed!')),
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                         onTap: () {
                              // Navigate to Division Details screen (for Students)
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ChangeNotifierProvider(
                                    // Provide DivisionProvider initialized with schoolId and classId
                                    create: (_) => DivisionProvider(
                                      schoolId: division.school,
                                      classId: division.classObj,
                                    ),
                                    child: DivisionDetailScreen(division: division),
                                  ),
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