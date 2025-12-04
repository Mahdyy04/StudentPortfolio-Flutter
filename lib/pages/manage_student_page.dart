import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ManageStudentPage extends StatefulWidget {
  final String studentId;

  const ManageStudentPage({super.key, required this.studentId});

  @override
  State<ManageStudentPage> createState() => _ManageStudentPageState();
}

class _ManageStudentPageState extends State<ManageStudentPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Student'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      backgroundColor: const Color(0xFFF2F2F7),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Grades', () => _showGradeDialog()),
            _buildGradesSection(),
            const SizedBox(height: 24),
            _buildSectionHeader('Projects', () => _showProjectDialog()),
            _buildProjectsSection(),
            const SizedBox(height: 24),
            _buildSectionHeader('Skills', () => _showSkillDialog()),
            _buildSkillsSection(),
            const SizedBox(height: 24),
            _buildSectionHeader('Attendance', () => _showAttendanceDialog()),
            _buildAttendanceSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onAdd) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        IconButton(
          icon: const Icon(Icons.add_circle, color: Color(0xFF1A237E)),
          onPressed: onAdd,
        ),
      ],
    );
  }

  // Grades Section
  Widget _buildGradesSection() {
    return _buildCollectionSection('grades', (doc) {
      final data = doc.data() as Map<String, dynamic>;
      return ListTile(
        title: Text(data['subject'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text('Coefficient: ${data['coef'] ?? 1}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${data['value'] ?? 0}/20', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.edit, size: 20, color: Colors.blueGrey),
              onPressed: () => _showGradeDialog(grade: doc),
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
              onPressed: () => _deleteDocument('grades', doc.id),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _showGradeDialog({DocumentSnapshot? grade}) async {
    final formKey = GlobalKey<FormState>();
    final subjectController = TextEditingController();
    final valueController = TextEditingController();
    final coefController = TextEditingController();

    if (grade != null) {
      final data = grade.data() as Map<String, dynamic>;
      subjectController.text = data['subject'] ?? '';
      valueController.text = data['value']?.toString() ?? '';
      coefController.text = data['coef']?.toString() ?? '';
    }

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(grade == null ? 'Add Grade' : 'Edit Grade'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: subjectController,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  validator: (value) => value!.isEmpty ? 'Required field' : null,
                ),
                TextFormField(
                  controller: valueController,
                  decoration: const InputDecoration(labelText: 'Grade'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty ? 'Required field' : null,
                ),
                TextFormField(
                  controller: coefController,
                  decoration: const InputDecoration(labelText: 'Coefficient'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty ? 'Required field' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => _saveDocument('grades', formKey, {
                'subject': subjectController.text,
                'value': num.tryParse(valueController.text) ?? 0,
                'coef': int.tryParse(coefController.text) ?? 1,
              }, docId: grade?.id),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Projects Section
  Widget _buildProjectsSection() {
    return _buildCollectionSection('projects', (doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ListTile(
            title: Text(data['title'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text(data['description'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (data['note'] != null)
                  Text('${data['note']}/20', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20, color: Colors.blueGrey),
                  onPressed: () => _showProjectDialog(project: doc),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
                  onPressed: () => _deleteDocument('projects', doc.id),
                ),
              ],
            ),
          );
    });
  }

  Future<void> _showProjectDialog({DocumentSnapshot? project}) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final noteController = TextEditingController();

    if (project != null) {
      final data = project.data() as Map<String, dynamic>;
      titleController.text = data['title'] ?? '';
      descriptionController.text = data['description'] ?? '';
      noteController.text = data['note']?.toString() ?? '';
    }

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(project == null ? 'Add Project' : 'Edit Project'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) => value!.isEmpty ? 'Required field' : null,
                ),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextFormField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Note (optional)'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => _saveDocument('projects', formKey, {
                'title': titleController.text,
                'description': descriptionController.text,
                'note': noteController.text.isNotEmpty ? num.tryParse(noteController.text) : null,
              }, docId: project?.id),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Skills Section
  Widget _buildSkillsSection() {
    return _buildCollectionSection('skills', (doc) {
      final data = doc.data() as Map<String, dynamic>;
      final level = (data['level'] ?? 0) as int;
      return ListTile(
        title: Text(data['name'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...List.generate(5, (index) => Icon(index < level ? Icons.star : Icons.star_border, color: Colors.orange, size: 20)),
            IconButton(
              icon: const Icon(Icons.edit, size: 20, color: Colors.blueGrey),
              onPressed: () => _showSkillDialog(skill: doc),
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
              onPressed: () => _deleteDocument('skills', doc.id),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _showSkillDialog({DocumentSnapshot? skill}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    int currentLevel = 3;

    if (skill != null) {
      final data = skill.data() as Map<String, dynamic>;
      nameController.text = data['name'] ?? '';
      currentLevel = (data['level'] ?? 3) as int;
    }

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(skill == null ? 'Add Skill' : 'Edit Skill'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Skill Name'),
                      validator: (value) => value!.isEmpty ? 'Required field' : null,
                    ),
                    const SizedBox(height: 16),
                    const Text('Level'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(index < currentLevel ? Icons.star : Icons.star_border, color: Colors.orange),
                          onPressed: () => setState(() => currentLevel = index + 1),
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => _saveDocument('skills', formKey, {
                'name': nameController.text,
                'level': currentLevel,
              }, docId: skill?.id),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
  
  // Attendance Section
  Widget _buildAttendanceSection() {
    return _buildCollectionSection('attendance', (doc) {
        final data = doc.data() as Map<String, dynamic>;
        final date = (data['date'] as Timestamp?)?.toDate();
        final formattedDate = date != null ? DateFormat.yMMMd().format(date) : 'N/A';
        final present = data['present'] as bool?;
        final isLate = data['retard'] as bool? ?? false;
        
        String status;
        Color statusColor;
        if (present == true) {
          status = isLate ? 'Late' : 'Present';
          statusColor = isLate ? Colors.orange : Colors.green;
        } else {
          status = 'Absent';
          statusColor = Colors.red;
        }

        return ListTile(
          title: Text(formattedDate, style: const TextStyle(fontWeight: FontWeight.w500)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
                onPressed: () => _deleteDocument('attendance', doc.id),
              ),
            ],
          ),
        );
    });
  }

  Future<void> _showAttendanceDialog() async {
    final formKey = GlobalKey<FormState>();
    DateTime selectedDate = DateTime.now();
    bool isPresent = true;
    bool isLate = false;

    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
              title: const Text('Add Attendance'),
              content: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Date: ${DateFormat.yMMMd().format(selectedDate)}'),
                            IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                      context: context,
                                      initialDate: selectedDate,
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime.now());
                                  if (picked != null && picked != selectedDate) {
                                    setState(() => selectedDate = picked);
                                  }
                                })
                          ],
                        ),
                        DropdownButtonFormField<bool>(
                          value: isPresent,
                          items: const [
                            DropdownMenuItem(value: true, child: Text('Present')),
                            DropdownMenuItem(value: false, child: Text('Absent')),
                          ],
                          onChanged: (value) => setState(() => isPresent = value!),
                          decoration: const InputDecoration(labelText: 'Status'),
                        ),
                        if (isPresent)
                          SwitchListTile(
                            title: const Text('Late'),
                            value: isLate,
                            onChanged: (value) => setState(() => isLate = value),
                          )
                      ],
                    ),
                  );
                },
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () => _saveDocument('attendance', formKey, {
                    'date': Timestamp.fromDate(selectedDate),
                    'present': isPresent,
                    'retard': isPresent ? isLate : false,
                  }),
                  child: const Text('Save'),
                ),
              ]);
        });
  }

  // Generic Build Section Method
  Widget _buildCollectionSection(String collectionName, Widget Function(DocumentSnapshot) tileBuilder) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .collection(collectionName)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('No items found in $collectionName.'),
          ));
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.symmetric(vertical: 6.0),
              child: tileBuilder(doc),
            );
          },
        );
      },
    );
  }

  // Generic Save/Update Method
  Future<void> _saveDocument(String collection, GlobalKey<FormState> formKey, Map<String, dynamic> data, {String? docId}) async {
      if (formKey.currentState?.validate() ?? false) {
        try {
          final collectionRef = FirebaseFirestore.instance.collection('students').doc(widget.studentId).collection(collection);
          if (docId == null) {
            await collectionRef.add(data);
          } else {
            await collectionRef.doc(docId).update(data);
          }
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved successfully!'), backgroundColor: Colors.green),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
  }

  // Generic delete method
  Future<void> _deleteDocument(String collection, String docId) async {
    // ... (logic from previous step, unchanged)
  }
}
