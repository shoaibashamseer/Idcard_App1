// lib/screens/staff/schools_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:form_creator/models/school_model.dart';
import 'package:form_creator/providers/school_provider.dart';
import 'package:form_creator/screens/staff/school_detail_screen.dart';
import 'package:form_creator/providers/class_provider.dart'; // Ensure this import is here

class SchoolsScreen extends StatelessWidget {
  const SchoolsScreen({super.key});

  void _showAddEditSchoolDialog(BuildContext context, {School? school}) {
    final _formKey = GlobalKey<FormState>();
    final TextEditingController _nameController = TextEditingController(text: school?.name ?? '');
    final TextEditingController _addressController = TextEditingController(text: school?.address ?? '');
    final TextEditingController _contactPersonController = TextEditingController(text: school?.contactPerson ?? '');
    final TextEditingController _phoneController = TextEditingController(text: school?.phoneNumber ?? '');
    final TextEditingController _emailController = TextEditingController(text: school?.email ?? '');

    // Get the SchoolProvider instance from the context where the dialog is initiated.
    final schoolProvider = Provider.of<SchoolProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(school == null ? 'Add New School' : 'Edit School'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'School Name'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter school name';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                  ),
                  TextFormField(
                    controller: _contactPersonController,
                    decoration: const InputDecoration(labelText: 'Contact Person'),
                  ),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Phone Number'),
                    keyboardType: TextInputType.phone,
                  ),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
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
              onPressed: schoolProvider.isLoading
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        final newSchool = School(
                          id: school?.id ?? 0,
                          name: _nameController.text,
                          address: _addressController.text.isEmpty ? null : _addressController.text,
                          contactPerson: _contactPersonController.text.isEmpty ? null : _contactPersonController.text,
                          phoneNumber: _phoneController.text.isEmpty ? null : _phoneController.text,
                          email: _emailController.text.isEmpty ? null : _emailController.text,
                        );

                        bool success;
                        if (school == null) {
                          success = await schoolProvider.addSchool(newSchool);
                        } else {
                          success = await schoolProvider.updateSchool(newSchool);
                        }

                        if (dialogContext.mounted) {
                          if (success) {
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text('${school == null ? 'Added' : 'Updated'} school successfully!')),
                            );
                          } else {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text(schoolProvider.errorMessage ?? 'Operation failed!')),
                            );
                          }
                        }
                      }
                    },
              child: schoolProvider.isLoading
                  ? const CircularProgressIndicator()
                  : Text(school == null ? 'Add' : 'Save'),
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
        title: const Text('Manage Schools'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEditSchoolDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => Provider.of<SchoolProvider>(context, listen: false).fetchSchools(),
          ),
        ],
      ),
      body: Consumer<SchoolProvider>(
        builder: (context, schoolProvider, child) {
          if (schoolProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (schoolProvider.errorMessage != null) {
            return Center(
              child: Text('Error: ${schoolProvider.errorMessage}'),
            );
          } else if (schoolProvider.schools.isEmpty) {
            return const Center(
              child: Text(
                'No schools found. Add a new school to get started!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            );
          } else {
            return ListView.builder(
              itemCount: schoolProvider.schools.length,
              itemBuilder: (context, index) {
                final school = schoolProvider.schools[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const Icon(Icons.school, color: Colors.blueGrey, size: 40),
                    title: Text(
                      school.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (school.address != null && school.address!.isNotEmpty)
                          Text('Address: ${school.address}'),
                        if (school.contactPerson != null && school.contactPerson!.isNotEmpty)
                          Text('Contact: ${school.contactPerson}'),
                        if (school.phoneNumber != null && school.phoneNumber!.isNotEmpty)
                          Text('Phone: ${school.phoneNumber}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showAddEditSchoolDialog(context, school: school),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Confirm Delete'),
                                content: Text('Are you sure you want to delete ${school.name}?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                                  ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              final schoolProviderForDelete = Provider.of<SchoolProvider>(context, listen: false);
                              final success = await schoolProviderForDelete.deleteSchool(school.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(success ? 'School deleted!' : schoolProviderForDelete.errorMessage ?? 'Delete failed!')),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      print('TRACE: Tapped school ${school.name} (ID: ${school.id}). Navigating to SchoolDetailScreen.');
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            print('TRACE: Building ChangeNotifierProvider for ClassProvider with schoolId: ${school.id}');
                            return ChangeNotifierProvider(
                              key: ValueKey('class_provider_${school.id}'), // <--- KEEP THIS KEY
                              create: (_) {
                                print('TRACE: Calling ClassProvider.create callback for schoolId: ${school.id}');
                                return ClassProvider(schoolId: school.id); // This constructor now initiates fetch
                              },
                              child: SchoolDetailScreen(school: school),
                            );
                          },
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
    );
  }
}