import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/student_card.dart';
import '../widgets/debouncer.dart';
import 'student_profile_page.dart';

class StudentsListPage extends StatefulWidget {
  const StudentsListPage({super.key});

  @override
  State<StudentsListPage> createState() => _StudentsListPageState();
}

class _StudentsListPageState extends State<StudentsListPage> {
  final TextEditingController searchController = TextEditingController();
  final Debouncer debouncer = Debouncer(milliseconds: 400);

  String query = '';
  String classFilter = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Student Roster', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildSearchBar(),
                const SizedBox(height:12),
                _buildFilterChips(),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("students")
                  .orderBy("name")
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text("No students found."),
                  );
                }

                final docs = snapshot.data!.docs;

                final filtered = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final fullName =
                      "${data['name']} ${data['lastName']}".toLowerCase();
                  final matchesQuery =
                      fullName.contains(query.toLowerCase());
                  final matchesClass =
                      classFilter.isEmpty || data["class"] == classFilter;
                  return matchesQuery && matchesClass;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text("No students match your search."),
                  );
                }

                return LayoutBuilder(builder: (context, constraints) {
                    final crossAxisCount = (constraints.maxWidth / 250).floor().clamp(1, 4); // Calculate columns
                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.8 // Adjust for content
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final s = filtered[i];
                        final data = s.data() as Map<String, dynamic>;
                        return StudentCard(
                          studentId: s.id,
                          name: data['name'],
                          lastName: data['lastName'],
                          studentClass: data['class'],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StudentProfilePage(
                                  studentId: s.id,
                                  name: data['name'],
                                  lastName: data['lastName'],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        debouncer.run(() {
          setState(() => query = value);
        });
      },
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
        hintText: "Search by name...",
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
         enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    // Example classes, you can fetch these dynamically if needed
    final classes = ["1A", "2A", "3A"];
    return SizedBox(
      height: 40,
      child: ListView( 
        scrollDirection: Axis.horizontal,
        children: classes.map((c) => _chip(c)).toList(),
      ),
    );
  }

  Widget _chip(String classValue) {
    final selected = classFilter == classValue;
    return Padding(
      padding: const EdgeInsets.only(right:8.0),
      child: ChoiceChip(
        label: Text(classValue),
        selected: selected,
        onSelected: (isSelected) {
          setState(() {
            classFilter = isSelected ? classValue : '';
          });
        },
        selectedColor: const Color(0xFF1A237E),
        labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
      ),
    );
  }
}
