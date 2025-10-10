import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // 🌍 Đa ngôn ngữ
import '../models/event.dart';
import '../models/user_model.dart';
import 'event_detail_screen.dart';
import 'package:intl/intl.dart';

class EventByDayScreen extends StatelessWidget {
  final String date;
  final List<Event> events;
  final User currentUser;

  const EventByDayScreen({
    super.key,
    required this.date,
    required this.events,
    required this.currentUser,
  });

  /// 🌍 Hàm định dạng ngày theo cấu trúc riêng của từng ngôn ngữ
  String _formatLocalizedDate(String date) {
    try {
      DateTime parsed;
      if (date.contains('-') && date.length == 5) {
        // Dạng "02-22"
        final parts = date.split('-');
        parsed = DateTime(DateTime.now().year, int.parse(parts[0]), int.parse(parts[1]));
      } else {
        parsed = DateTime.parse(date);
      }

      final day = parsed.day.toString();
      final month = parsed.month.toString();

      // Sử dụng mẫu trong file dịch: "ngày {day} tháng {month}" / "{month}月{day}日" / "{month}/{day}"
      return tr('date_format', namedArgs: {'day': day, 'month': month});
    } catch (e) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // ✅ buộc rebuild khi đổi ngôn ngữ

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        title: Text(
          "${tr('events_on_day')} ${_formatLocalizedDate(date)}",
        ),
      ),
      body: events.isEmpty
          ? Center(
              child: Text(
                tr('no_events_today'),
                style: const TextStyle(fontSize: 16),
              ),
            )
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(
                            event: e,
                            currentUser: currentUser,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🖼 Ảnh sự kiện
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

                          // 🏷️ Tiêu đề sự kiện
                          Text(
                            e.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          // 📅 Ngày bắt đầu - kết thúc
                          Text(
                            () {
                              final dateFormat = DateFormat('dd/MM/yyyy');
                              final start = DateTime.tryParse(e.startDate ?? '');
                              final end = e.endDate != null ? DateTime.tryParse(e.endDate!) : null;

                              if (start == null) return tr('unknown_date');

                              if (e.isSingleDay || end == null) {
                                return "📅 ${dateFormat.format(start)}";
                              } else {
                                return "📅 ${dateFormat.format(start)} → ${dateFormat.format(end)}";
                              }
                            }(),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          // 📍 Địa điểm
                          if (e.locationName != null && e.locationName!.isNotEmpty)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on,
                                    color: Colors.redAccent, size: 20),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    e.locationName!,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          const SizedBox(height: 6),

                          // 📝 Mô tả
                          if (e.descriptionFull != null && e.descriptionFull!.isNotEmpty)
                            Text(
                              e.descriptionFull!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            )
                          else
                            Text(tr('no_description')),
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
