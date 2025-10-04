import 'package:flutter/material.dart';
import '../models/person.dart';
import 'package:url_launcher/url_launcher.dart';

class PersonDetailScreen extends StatelessWidget {
  final Person person;
  const PersonDetailScreen({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(person.fullName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (person.imageUrl != null && person.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(person.imageUrl!, fit: BoxFit.cover),
              ),
            const SizedBox(height: 16),

            if (person.birthDate != null)
              Text("Sinh: ${person.birthDate} - ${person.birthPlace ?? ''}"),
            if (person.deathDate != null)
              Text("Mất: ${person.deathDate} - ${person.deathPlace ?? ''}"),
            if (person.nationality != null)
              Text("Quốc tịch: ${person.nationality}"),
            const SizedBox(height: 12),

            const Text("Tiểu sử", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(person.biography ?? "Không có thông tin"),
            const SizedBox(height: 12),

            if (person.notableWorks != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Tác phẩm tiêu biểu", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(person.notableWorks!),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
