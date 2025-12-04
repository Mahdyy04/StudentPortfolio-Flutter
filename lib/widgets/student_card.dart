import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentCard extends StatefulWidget {
  final String studentId;
  final String name;
  final String lastName;
  final String studentClass;
  final VoidCallback onTap;

  const StudentCard({
    super.key,
    required this.studentId,
    required this.name,
    required this.lastName,
    required this.studentClass,
    required this.onTap,
  });

  @override
  State<StudentCard> createState() => _StudentCardState();
}

class _StudentCardState extends State<StudentCard> {
  Future<Map<String, double>>? _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = _getStudentStats();
  }

  Future<Map<String, double>> _getStudentStats() async {
    // NOTE: This performs 2 reads per student card. 
    // For better performance at scale, these values should be denormalized 
    // onto the student document and updated with Cloud Functions.

    // Calculate average
    final gradeSnap = await FirebaseFirestore.instance
        .collection('students')
        .doc(widget.studentId)
        .collection('grades')
        .get();

    double avg = 0;
    if (gradeSnap.docs.isNotEmpty) {
      double totalPoints = 0;
      int totalCoef = 0;
      for (var doc in gradeSnap.docs) {
        final data = doc.data();
        totalPoints += ((data['value'] ?? 0) as num) * ((data['coef'] ?? 1) as int);
        totalCoef += (data['coef'] ?? 1) as int;
      }
      if (totalCoef > 0) avg = totalPoints / totalCoef;
    }

    // Calculate presence
    final attSnap = await FirebaseFirestore.instance
        .collection('students')
        .doc(widget.studentId)
        .collection('attendance')
        .get();
        
    double rate = 0;
    if (attSnap.docs.isNotEmpty) {
      final presentCount = attSnap.docs.where((d) => (d.data())['present'] == true).length;
      rate = (presentCount / attSnap.docs.length) * 100;
    }

    return {'average': avg, 'presence': rate};
  }

  Color _getGradeColor(num note) {
    if (note >= 15) return Colors.green.shade600;
    if (note >= 10) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  Color _getPresenceColor(num rate) {
    if (rate >= 95) return Colors.green.shade600;
    if (rate >= 90) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shadowColor: Colors.black12,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
               CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFF1A237E).withOpacity(0.1),
                child: Text(
                  "${widget.name.isNotEmpty ? widget.name[0] : ''}${widget.lastName.isNotEmpty ? widget.lastName[0] : ''}",
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E)),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "${widget.name} ${widget.lastName}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                widget.studentClass,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              FutureBuilder<Map<String, double>>(
                future: _statsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: LinearProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.hasError) {
                    return const Text("Stats unavailable", style: TextStyle(fontSize: 12, color: Colors.grey));
                  }

                  final stats = snapshot.data!;
                  final avg = stats['average'] ?? 0;
                  final presence = stats['presence'] ?? 0;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatChip("Moyenne", avg.toStringAsFixed(1), _getGradeColor(avg)),
                      _buildStatChip("Présence", "${presence.toStringAsFixed(0)}%", _getPresenceColor(presence)),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
