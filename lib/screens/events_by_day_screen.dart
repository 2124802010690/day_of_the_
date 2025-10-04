import 'package:flutter/material.dart';
import '../models/event.dart';
import 'event_detail_screen.dart';

class EventByDayScreen extends StatelessWidget {
  final String date;
  final List<Event> events;

  const EventByDayScreen({
    super.key,
    required this.date,
    required this.events,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Sự kiện ngày $date")),
      body: events.isEmpty
          ? const Center(child: Text("Không có sự kiện trong ngày này"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final e = events[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      // Bấm vào thì mở chi tiết
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(event: e),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hình ảnh
                          if (e.imageFile != null && e.imageFile!.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                e.imageFile!,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            )
                          else
                            const Center(
                              child: Icon(Icons.image_not_supported, size: 100),
                            ),
                          const SizedBox(height: 10),

                          // Tiêu đề
                          Text(
                            e.title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),

                          // Thời gian
                          Text(
                            e.isSingleDay
                                ? "Ngày: ${e.startDate}"
                                : "Từ ${e.startDate} → ${e.endDate ?? '...'}",
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),

                          // Địa điểm
                          if (e.locationName != null &&
                              e.locationName!.isNotEmpty)
                            Text("Địa điểm: ${e.locationName}"),

                          const SizedBox(height: 6),

                          // Mô tả ngắn
                          if (e.descriptionFull != null &&
                              e.descriptionFull!.isNotEmpty)
                            Text(
                              e.descriptionFull!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            )
                          else
                            const Text("Không có mô tả chi tiết."),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
