import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // 🌍 thêm để hỗ trợ đa ngôn ngữ
import '../models/event.dart';
import '../models/user_model.dart';
import '../services/db_helper.dart';
import 'event_detail_screen.dart';
import 'package:intl/intl.dart';

class FavoriteEventsScreen extends StatefulWidget {
  final User user;

  const FavoriteEventsScreen({super.key, required this.user});

  @override
  State<FavoriteEventsScreen> createState() => _FavoriteEventsScreenState();
}

class _FavoriteEventsScreenState extends State<FavoriteEventsScreen> {
  final dbHelper = DBHelper();
  List<Event> favoriteEvents = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // 🔹 Hàm định dạng ngày tháng sang dd/MM/yyyy
  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return '...';
    }
    final date = DateTime.tryParse(dateString);
    if (date == null) {
      return dateString; // fallback nếu parse lỗi
    }
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // 🔹 Lấy danh sách sự kiện yêu thích
  Future<void> _loadFavorites() async {
    final favs = await dbHelper.getFavoriteEvents(widget.user.userId!);
    if (!mounted) return;
    setState(() {
      favoriteEvents = favs;
      isLoading = false;
    });
  }

  // 🔹 Làm mới danh sách
  Future<void> _refresh() async {
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // ✅ để rebuild khi ngôn ngữ thay đổi

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('favorite_events_title')), // 🌍 dịch tự động
        backgroundColor: Colors.pinkAccent,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favoriteEvents.isEmpty
              ? Center(
                  child: Text(
                    tr('no_favorite_events'),
                    style: const TextStyle(fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: favoriteEvents.length,
                    itemBuilder: (context, index) {
                      final e = favoriteEvents[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: ListTile(
                          leading: e.imageFile != null && e.imageFile!.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    e.imageFile!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(Icons.image_not_supported, size: 50),
                          title: Text(
                            e.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            e.isSingleDay
                                ? "${tr('day')}: ${_formatDate(e.startDate)}"
                                : "${tr('from')} ${_formatDate(e.startDate)} → ${_formatDate(e.endDate)}",
                            style: const TextStyle(fontSize: 13),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EventDetailScreen(
                                  event: e,
                                  currentUser: widget.user,
                                ),
                              ),
                            );
                            _refresh(); // refresh lại khi quay lại
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
