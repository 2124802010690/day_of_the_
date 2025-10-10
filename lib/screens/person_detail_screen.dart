import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // 🌍 Thêm để hỗ trợ đổi ngôn ngữ
import '../models/person.dart';
import 'package:intl/intl.dart';

class PersonDetailScreen extends StatelessWidget {
  final Person person;
  const PersonDetailScreen({super.key, required this.person});

  // 🔹 Hàm định dạng ngày tháng
  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return tr('unknown_date'); // 🌍 Tự dịch
    }
    final date = DateTime.tryParse(dateString);
    if (date == null) return dateString;
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // 🌍 Tự rebuild khi đổi ngôn ngữ

    final formattedBirthDate = _formatDate(person.birthDate);
    final formattedDeathDate = _formatDate(person.deathDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        title: Text(person.fullName),
        backgroundColor: Colors.teal,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh đại diện
            if (person.imageUrl != null && person.imageUrl!.isNotEmpty)
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      person.imageUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Thông tin cơ bản
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (person.birthDate != null)
                      Row(
                        children: [
                          const Icon(Icons.cake, color: Colors.teal),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "${tr('born')}: $formattedBirthDate - ${person.birthPlace ?? tr('unknown_place')}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    if (person.deathDate != null)
                      Row(
                        children: [
                          const Icon(Icons.airline_seat_flat,
                              color: Colors.redAccent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "${tr('died')}: $formattedDeathDate - ${person.deathPlace ?? tr('unknown_place')}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    if (person.nationality != null)
                      Row(
                        children: [
                          const Icon(Icons.flag, color: Colors.orangeAccent),
                          const SizedBox(width: 8),
                          Text(
                            "${tr('nationality')}: ${person.nationality}",
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Tiểu sử
            Text(
              "📖 ${tr('biography')}",
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              person.biography ?? tr('no_info'),
              textAlign: TextAlign.justify,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),

            const SizedBox(height: 20),
            const Divider(),

            // Tác phẩm tiêu biểu
            if (person.notableWorks != null && person.notableWorks!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "🎨 ${tr('notable_works')}",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    person.notableWorks!,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
