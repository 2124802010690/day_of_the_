import 'package:flutter/material.dart';
import '../services/db_helper.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../screens/events_by_day_screen.dart';
import '../screens/event_detail_screen.dart';
import '../screens/person_detail_screen.dart';
import '../screens/event_map_screen.dart';
import '../models/user_model.dart';
import '../screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Event>> events;
  late Future<List<Person>> persons;
  final dbHelper = DBHelper();

  @override
  void initState() {
    super.initState();
    events = dbHelper.getEvents();
    persons = dbHelper.getPersons();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime(2100),
          );

          if (picked != null) {
            final selectedMonthDay =
                "${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";

            final allEvents = await dbHelper.getEvents();
            final filtered = allEvents.where((e) {
              final start = DateTime.tryParse(e.startDate);
              final end = e.endDate != null ? DateTime.tryParse(e.endDate!) : null;
              if (start == null) return false;

              final startMD =
                  "${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}";

              if (end != null) {
                final endMD =
                    "${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}";
                return startMD == selectedMonthDay || endMD == selectedMonthDay;
              } else {
                return startMD == selectedMonthDay;
              }
            }).toList();

            if (!mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EventByDayScreen(date: selectedMonthDay, events: filtered),
              ),
            );
          }
        },
        child: const Icon(Icons.calendar_month, color: Colors.white),
      ),

      appBar: AppBar(
        title: const Text("📖 Trang chủ", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.map, color: Colors.white),
            tooltip: "Xem bản đồ sự kiện",
            onPressed: () async {
              final allEvents = await dbHelper.getEvents();
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EventMapScreen(events: allEvents)),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileScreen(user: widget.user)),
                );
              },
              child: CircleAvatar(
                radius: 20,
                backgroundImage: widget.user.avatar != null && widget.user.avatar!.isNotEmpty
                    ? AssetImage(widget.user.avatar!) as ImageProvider
                    : const AssetImage("assets/images_date/avatar.png"),
              ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Danh sách sự kiện ---
            Text("📜 Danh sách sự kiện",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    )),
            const SizedBox(height: 8),

            FutureBuilder<List<Event>>(
              future: events,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Lỗi: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Không có sự kiện nào"));
                }

                final data = snapshot.data!;
                return Column(
                  children: data.map((event) {
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: event.imageFile != null && event.imageFile!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(event.imageFile!, width: 50, fit: BoxFit.cover),
                              )
                            : const Icon(Icons.image_not_supported, color: Colors.grey),
                        title: Text(event.title,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(event.endDate == null
                            ? "Ngày: ${event.startDate}"
                            : "Từ ${event.startDate} → ${event.endDate}"),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 20),
            Divider(color: Colors.blue.shade200, thickness: 1),

            // --- Nhân vật lịch sử ---
            Text("👤 Nhân vật lịch sử",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    )),
            const SizedBox(height: 8),

            FutureBuilder<List<Person>>(
              future: persons,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Lỗi: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Không có nhân vật nào"));
                }

                final people = snapshot.data!;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: 180,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: people.length,
                  itemBuilder: (context, index) {
                    final p = people[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => PersonDetailScreen(person: p)),
                        );
                      },
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundImage: p.imageUrl != null && p.imageUrl!.isNotEmpty
                                  ? AssetImage(p.imageUrl!)
                                  : const AssetImage("assets/images_date/avatar.png"),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              p.fullName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              p.birthDate != null ? "Sinh: ${p.birthDate}" : "Không rõ năm sinh",
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
} 