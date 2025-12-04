import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class StudentProfilePage extends StatefulWidget {
  final String studentId;
  final String name;
  final String lastName;

  const StudentProfilePage({
    super.key,
    required this.studentId,
    required this.name,
    required this.lastName,
  });

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatValue(dynamic value) {
    if (value is Timestamp) {
      return DateFormat('MMM dd, yyyy').format(value.toDate());
    }
    return value.toString();
  }

  Color _getGradeColor(num note) {
    if (note >= 15) return const Color(0xFF34C759); // System Green
    if (note >= 10) return const Color(0xFFFF9500); // System Orange
    return const Color(0xFFFF3B30); // System Red
  }

  Color _getPresenceColor(num rate) {
    if (rate >= 95) return const Color(0xFF34C759);
    if (rate >= 90) return const Color(0xFFFF9500);
    return const Color(0xFFFF3B30);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7), // Modern, light grey background
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text("Student Profile",
            style:
                TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildModernStudentHeaderCard(),
          // Modern TabBar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: const Color(0xFF1A237E), // System Blue
              unselectedLabelColor: Colors.grey[500],
              indicator: const UnderlineTabIndicator(
                borderSide: BorderSide(color: Color(0xFF1A237E), width: 3),
                insets: EdgeInsets.symmetric(horizontal: 16.0),
              ),
              tabs: const [
                Tab(text: "Grades"),
                Tab(text: "Attendance"),
                Tab(text: "Projects"),
                Tab(text: "Skills"),
                Tab(text: "AI Advice"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildNotesTab(),
                _buildAttendanceTab(),
                _buildProjectsTab(),
                _buildSkillsTab(),
                _buildAIAdviceTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernStudentHeaderCard() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .snapshots(),
      builder: (context, studentSnap) {
        if (!studentSnap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(20.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final studentData = studentSnap.data!.data() as Map<String, dynamic>;

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor:
                            const Color(0xFF1A237E).withOpacity(0.1),
                        child: Text(
                          "${widget.name.isNotEmpty ? widget.name[0] : ''}${widget.lastName.isNotEmpty ? widget.lastName[0] : ''}",
                          style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E)),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${widget.name} ${widget.lastName}",
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Icon(Icons.email_outlined,
                                    color: Colors.grey[600], size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    studentData['email'] ?? 'N/A',
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[700]),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                   Builder(builder: (context) {
                    final double width = constraints.maxWidth;
                    int crossAxisCount;
                    double childAspectRatio;

                    if (width > 900) {
                      crossAxisCount = 4;
                      childAspectRatio = 3;
                    } else if (width > 550) {
                      crossAxisCount = 2;
                      childAspectRatio = 3;
                    } else {
                      crossAxisCount = 2;
                      childAspectRatio = 2.5;
                    }

                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: childAspectRatio,
                      children: [
                        _buildInfoGridItem("Group", studentData['class'] ?? 'N/A',
                            icon: Icons.group_outlined),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('students')
                              .doc(widget.studentId)
                              .collection('grades')
                              .snapshots(),
                          builder: (context, gradeSnap) {
                            if (!gradeSnap.hasData)
                              return _buildInfoGridItem("Average", "...",
                                  icon: Icons.grade_outlined);
                            final docs = gradeSnap.data!.docs;
                            if (docs.isEmpty)
                              return _buildInfoGridItem("Average", "N/A",
                                  icon: Icons.grade_outlined);
                            double totalPoints = 0;
                            int totalCoef = 0;
                            for (var doc in docs) {
                              final data = doc.data() as Map<String, dynamic>;
                              totalPoints += ((data['value'] ?? 0) as num) *
                                  ((data['coef'] ?? 1) as int);
                              totalCoef += (data['coef'] ?? 1) as int;
                            }
                            final avg =
                                totalCoef > 0 ? (totalPoints / totalCoef) : 0;
                            return _buildInfoGridItem(
                                "Average", avg.toStringAsFixed(1),
                                color: _getGradeColor(avg),
                                icon: Icons.grade_outlined);
                          },
                        ),
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('students')
                              .doc(widget.studentId)
                              .collection('attendance')
                              .snapshots(),
                          builder: (context, attSnap) {
                            if (!attSnap.hasData)
                              return _buildInfoGridItem("Presence", "...",
                                  icon: Icons.check_circle_outline);
                            final docs = attSnap.data!.docs;
                            if (docs.isEmpty)
                              return _buildInfoGridItem("Presence", "N/A",
                                  icon: Icons.check_circle_outline);

                            final presentCount = docs
                                .where((d) =>
                                    (d.data() as Map<String, dynamic>)['present'] ==
                                    true)
                                .length;
                            final rate = docs.isNotEmpty
                                ? (presentCount / docs.length) * 100
                                : 0;
                            return _buildInfoGridItem(
                                "Presence", "${rate.toStringAsFixed(0)}%",
                                color: _getPresenceColor(rate),
                                icon: Icons.check_circle_outline);
                          },
                        ),
                        _buildInfoGridItem("Student ID", widget.studentId,
                            isSelectable: true, icon: Icons.perm_identity),
                      ],
                    );
                  })
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildInfoGridItem(String title, String value,
      {Color? color, bool isSelectable = false, required IconData icon}) {
    Widget valueWidget;
    if (isSelectable) {
      valueWidget = SelectableText(
        value,
        style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color ?? Colors.black87),
        textAlign: TextAlign.start,
      );
    } else {
      valueWidget = FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        child: Text(
          value,
          style: TextStyle(
              fontWeight: FontWeight.bold, color: color ?? Colors.black87),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600),
              ),
              Icon(icon, color: Colors.grey[500], size: 18),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: valueWidget,
          ),
        ],
      ),
    );
  }

  Widget _buildTabContainer(Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: child,
    );
  }

  Widget _buildNotesTab() {
    return _buildTabContainer(
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('students')
            .doc(widget.studentId)
            .collection('grades')
            .snapshots(),
        builder: (context, gradeSnap) {
          if (gradeSnap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!gradeSnap.hasData || gradeSnap.data!.docs.isEmpty)
            return const Center(child: Text("No grades available."));

          final gradeDocs = gradeSnap.data!.docs;

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gradeDocs.length,
            itemBuilder: (context, index) {
              final doc = gradeDocs[index];
              final data = doc.data() as Map<String, dynamic>;
              final subject = data['subject'] ?? 'N/A';
              final note = (data['value'] ?? 0) as num;
              final coef = (data['coef'] ?? 1) as int;

              return Card(
                color: Colors.white,
                elevation: 1,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(subject,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Coefficient: $coef"),
                  trailing: Text("$note/20",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _getGradeColor(note),
                          fontSize: 16)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAttendanceTab() {
    return _buildTabContainer(
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('students')
            .doc(widget.studentId)
            .collection('attendance')
            .snapshots(),
        builder: (context, attSnap) {
          if (attSnap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!attSnap.hasData || attSnap.data!.docs.isEmpty)
            return const Center(child: Text("No attendance records."));

          final docs = attSnap.data!.docs;
          final absences = docs
              .where((d) => (d.data() as Map<String, dynamic>)['present'] == false)
              .length;
          final delays = docs
              .where((d) => (d.data() as Map<String, dynamic>)['retard'] == true)
              .length;

          return Column(
            children: [
              Card(
                  color: Colors.white,
                  elevation: 1,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                      title: const Text("Absences"),
                      trailing: Text(absences.toString(),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red)))),
              Card(
                  color: Colors.white,
                  elevation: 1,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                      title: const Text("Retards"),
                      trailing: Text(delays.toString(),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange)))),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProjectsTab() {
    return _buildTabContainer(
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('students')
            .doc(widget.studentId)
            .collection('projects')
            .snapshots(),
        builder: (context, projSnap) {
          if (projSnap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!projSnap.hasData || projSnap.data!.docs.isEmpty)
            return const Center(child: Text("No projects available."));

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: projSnap.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = projSnap.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final title = data['title'] ?? 'N/A';
              final description = data['description'] ?? '';
              final note = data['note'];

              return Card(
                  color: Colors.white,
                  elevation: 1,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child: Text(title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Color(0xFF1A237E)))),
                            if (note != null)
                              Text("$note/20",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _getGradeColor(note as num),
                                      fontSize: 16)),
                          ],
                        ),
                        if (description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(description,
                              style: TextStyle(color: Colors.grey[700])),
                        ]
                      ],
                    ),
                  ));
            },
          );
        },
      ),
    );
  }

  Widget _buildSkillsTab() {
    return _buildTabContainer(
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('students')
            .doc(widget.studentId)
            .collection('skills')
            .snapshots(),
        builder: (context, skillSnap) {
          if (skillSnap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!skillSnap.hasData || skillSnap.data!.docs.isEmpty)
            return const Center(child: Text("No skills listed."));

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: skillSnap.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = skillSnap.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final name = data['name'] ?? 'N/A';
              final level = (data['level'] ?? 0) as int;

              return Card(
                  color: Colors.white,
                  elevation: 1,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(name,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return Icon(
                          index < level ? Icons.star : Icons.star_border,
                          color: Colors.orange,
                          size: 20,
                        );
                      }),
                    ),
                  ));
            },
          );
        },
      ),
    );
  }

  Widget _buildAIAdviceTab() {
    return _buildTabContainer(FutureBuilder<String>(
      future: _generateAIAdvice(),
      builder: (context, adviceSnapshot) {
        if (adviceSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (adviceSnapshot.hasError) {
          return Card(
            elevation: 1,
            shadowColor: Colors.red[100],
            color: Colors.red[50],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[700]),
                  const SizedBox(width: 12),
                  Expanded(
                      child: SelectableText(
                          "Could not load AI advice: ${adviceSnapshot.error}",
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          );
        }
        if (!adviceSnapshot.hasData || adviceSnapshot.data!.isEmpty) {
          return const Center(child: Text("No AI advice available."));
        }

        return Card(
          elevation: 1,
          shadowColor: Colors.blue[100],
          color: Colors.blue[50],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.blue.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.star, color: Color(0xFF1A237E), size: 20),
                    SizedBox(width: 8),
                    Text("Recommandations IA",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1A237E))),
                  ],
                ),
                const SizedBox(height: 12),
                Text(adviceSnapshot.data!,
                    style: const TextStyle(fontSize: 15, height: 1.5)),
              ],
            ),
          ),
        );
      },
    ));
  }

  Future<Map<String, dynamic>> _fetchStudentData() async {
    final studentDoc = await FirebaseFirestore.instance
        .collection("students")
        .doc(widget.studentId)
        .get();
    final studentInfo = studentDoc.data() ?? {};

    final subCollections = ["grades", "attendance", "projects", "skills"];
    final Map<String, List<Map<String, dynamic>>> allData = {};

    for (var col in subCollections) {
      final snapshot = await FirebaseFirestore.instance
          .collection("students")
          .doc(widget.studentId)
          .collection(col)
          .get();
      allData[col] = snapshot.docs.map((d) => d.data()).toList();
    }

    return {
      'info': studentInfo,
      ...allData,
    };
  }

  Object? _jsonEncoder(dynamic item) {
    if (item is Timestamp) {
      return item.toDate().toIso8601String();
    }
    return item;
  }

  Future<String> _generateAIAdvice() async {
    final studentData = await _fetchStudentData();

    const apiKey = 'AIzaSyDjjEzOl100jEKG_63LIT6lFWNGxm5RGZo';
    const apiUrl =
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

    final prompt = '''
You are an educational advisor. Based on the following student data, provide SHORT and actionable advice (3-4 sentences max) to help them improve in French:

Student Info: ${jsonEncode(studentData['info'], toEncodable: _jsonEncoder)}
Grades: ${jsonEncode(studentData['grades'], toEncodable: _jsonEncoder)}
Attendance: ${jsonEncode(studentData['attendance'], toEncodable: _jsonEncoder)}
Projects: ${jsonEncode(studentData['projects'], toEncodable: _jsonEncoder)}
Skills: ${jsonEncode(studentData['skills'], toEncodable: _jsonEncoder)}

Provide concise, encouraging advice focusing on areas of improvement.
''';

    try {
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [{'text': prompt}]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text =
            data?['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
        return text?.trim() ?? "";
      } else {
        throw Exception('API Error: ${response.statusCode}. ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to generate advice: $e');
    }
  }
}
