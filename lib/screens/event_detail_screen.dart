import 'package:flutter/material.dart';
import '../models/event.dart';
import 'package:url_launcher/url_launcher.dart';


class EventDetailScreen extends StatelessWidget {
  final Event event;
  const EventDetailScreen({super.key, required this.event});
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Không mở được link: $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hình ảnh
            if (event.imageFile != null && event.imageFile!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  event.imageFile!,
                  fit: BoxFit.cover,
                ),
              )
            else
              const Center(
                child: Icon(Icons.image_not_supported, size: 100),
              ),
            const SizedBox(height: 16),

            // Thời gian
            Text(
              event.isSingleDay
                  ? "Ngày: ${event.startDate}"
                  : "Từ ${event.startDate} → ${event.endDate}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // Địa điểm
            if (event.locationName != null && event.locationName!.isNotEmpty)
              Text(
                "Địa điểm: ${event.locationName}",
                style: const TextStyle(fontSize: 15),
              ),
            const SizedBox(height: 12),

            // Mô tả đầy đủ
            if (event.descriptionFull != null &&
                event.descriptionFull!.isNotEmpty)
              Text(
                event.descriptionFull!,
                style: const TextStyle(fontSize: 15),
              )
            else
              const Text("Không có mô tả chi tiết."),
            const SizedBox(height: 16),

            if (event.detailLink != null && event.detailLink!.isNotEmpty)
              InkWell(
                onTap: () {
                  _launchURL(event.detailLink!);
                },
                child: Text(
                  "{event.detailLink}",
                  style: const TextStyle(
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),

          ],
        ),
      ),
    );
  }
}
