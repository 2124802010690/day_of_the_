import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart'; // 🌍 thêm để hỗ trợ đổi ngôn ngữ
import '../models/event.dart';
import '../models/user_model.dart';
import '../models/person.dart';
import '../services/db_helper.dart';
import '../screens/event_map_screen.dart';
import '../screens/person_detail_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;
  final User currentUser;

  const EventDetailScreen({
    super.key,
    required this.event,
    required this.currentUser,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final dbHelper = DBHelper();
  bool isFavorite = false;
  late Future<List<Person>> _peopleFuture;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
    _peopleFuture = dbHelper.getPeopleByEventId(widget.event.eventId!);
  }

  Future<void> _checkFavorite() async {
    final fav = await dbHelper.isFavorite(
      widget.currentUser.userId!,
      widget.event.eventId!,
    );
    if (!mounted) return;
    setState(() => isFavorite = fav);
  }

  Future<void> _toggleFavorite() async {
    if (isFavorite) {
      await dbHelper.removeFavorite(
        widget.currentUser.userId!,
        widget.event.eventId!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('removed_from_favorites'))),
      );
    } else {
      await dbHelper.addFavorite(
        widget.currentUser.userId!,
        widget.event.eventId!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('added_to_favorites'))),
      );
    }
    setState(() => isFavorite = !isFavorite);
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('cannot_open_link'))),
      );
    }
  }

  void _openEventOnMap() {
    if (widget.event.latitude != null && widget.event.longitude != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EventMapScreen(
            events: [widget.event],
            currentUser: widget.currentUser,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('no_map_location'))),
      );
    }
  }

  /// 🔹 Danh sách nhân vật liên quan (tự dịch)
  Widget _buildPeopleList() {
    context.locale; // ✅ để widget rebuild khi đổi ngôn ngữ
    return FutureBuilder<List<Person>>(
      future: _peopleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Text("${tr('error_loading_people')}: ${snapshot.error}");
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final people = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "👤 ${tr('related_people')}",
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue),
            ),
            const SizedBox(height: 8),
            ...people.map((p) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                      ? ClipOval(
                          child: Image.asset(
                            p.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.person, color: Colors.blue),
                          ),
                        )
                      : const Icon(Icons.person, color: Colors.blue),
                ),
                title: Text(
                  p.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: p.role != null
                    ? Text("${tr('role')}: ${p.role!}",
                        style: TextStyle(color: Colors.grey.shade600))
                    : null,
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PersonDetailScreen(person: p),
                    ),
                  );
                },
              );
            }).toList(),
            const Divider(height: 24),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // ✅ để tự dịch khi đổi ngôn ngữ
    final event = widget.event;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          event.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.blue.shade900,
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : Colors.white,
            ),
            tooltip:
                isFavorite ? tr('remove_favorite') : tr('add_to_favorite'),
            onPressed: _toggleFavorite,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        onPressed: _openEventOnMap,
        icon: const Icon(Icons.map),
        label: Text(tr('view_on_map')),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.imageFile != null && event.imageFile!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  event.imageFile!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Icon(Icons.image_not_supported,
                      size: 100, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 16),
            _buildPeopleList(),
            Text(
              _formatDate(event),
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 8),
            if (event.locationName != null && event.locationName!.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.location_on,
                      color: Colors.redAccent, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      event.locationName!,
                      style:
                          const TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Text(
              (event.descriptionFull != null &&
                      event.descriptionFull!.isNotEmpty)
                  ? event.descriptionFull!
                  : tr('no_description'),
              style: const TextStyle(
                  fontSize: 15, height: 1.5, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            if (event.detailLink != null && event.detailLink!.isNotEmpty)
              Center(
                child: ElevatedButton.icon(
                  onPressed: () => _launchURL(event.detailLink!),
                  icon: const Icon(Icons.link),
                  label: Text(tr('open_detail_link')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  String _formatDate(Event event) {
    if (event.startDate == null || event.startDate!.isEmpty) {
      return "📅 ${tr('unknown_date')}";
    }

    final start = DateTime.tryParse(event.startDate!);
    final end = event.endDate != null && event.endDate!.isNotEmpty
        ? DateTime.tryParse(event.endDate!)
        : null;

    if (start == null) return "📅 ${tr('unknown_date')}";

    final dateFormat = DateFormat('dd/MM/yyyy');
    return end == null
        ? "📅 ${dateFormat.format(start)}"
        : "📅 ${dateFormat.format(start)} → ${dateFormat.format(end)}";
  }
}
