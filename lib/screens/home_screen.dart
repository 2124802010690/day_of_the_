import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // 🌍 Thêm để tự dịch text
import '../services/db_helper.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../screens/events_by_day_screen.dart';
import '../screens/event_detail_screen.dart';
import '../screens/person_detail_screen.dart';
import '../screens/event_map_screen.dart';
import '../models/user_model.dart';
import '../screens/profile_screen.dart';
import '../screens/favorite_events_screen.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import '../screens/all_persons_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  final User currentUser;

  const HomeScreen({
    super.key,
    required this.user,
    required this.currentUser,
  });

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
    context.locale; // 🌍 rebuild khi ngôn ngữ đổi

    final userName = widget.currentUser.fullName ?? "";

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue.shade900,
        tooltip: tr("view_events_by_day"),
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
              final end =
                  e.endDate != null ? DateTime.tryParse(e.endDate!) : null;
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
                builder: (_) => EventByDayScreen(
                  date: selectedMonthDay,
                  events: filtered,
                  currentUser: widget.currentUser,
                ),
              ),
            );
          }
        },
        child: const Icon(Icons.calendar_month, color: Colors.white),
      ),

      appBar: AppBar(
        title: Text("📖 ${tr('home_title')}",
            style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.map, color: Colors.white),
            tooltip: tr("view_event_map"),
            onPressed: () async {
              final allEvents = await dbHelper.getEvents();
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventMapScreen(
                    events: allEvents,
                    currentUser: widget.currentUser,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.pinkAccent),
            tooltip: tr("favorite_events"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      FavoriteEventsScreen(user: widget.currentUser),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () async {
                final updatedUser = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(user: widget.currentUser),
                  ),
                );
                if (updatedUser != null) {
                  setState(() {
                    widget.currentUser.avatar = updatedUser.avatar;
                  });
                }
              },
              child: CircleAvatar(
                radius: 20,
                backgroundImage: widget.currentUser.avatar != null &&
                        widget.currentUser.avatar!.isNotEmpty
                    ? FileImage(File(widget.currentUser.avatar!))
                    : const AssetImage("assets/images_date/avatar.png")
                        as ImageProvider,
              ),
            ),
          ),
        ],
      ),

      // ------------------- BODY -------------------
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade800,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: widget.currentUser.avatar != null &&
                            widget.currentUser.avatar!.isNotEmpty
                        ? FileImage(File(widget.currentUser.avatar!))
                        : const AssetImage("assets/images_date/avatar.png")
                            as ImageProvider,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr('welcome_user', namedArgs: {'name': userName}),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Sự kiện nổi bật / yêu thích
            FutureBuilder<List<Event>>(
              future: events,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("${tr('error')}: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text(tr("no_events")));
                }

                final allEvents = snapshot.data!;
                final displayEvents = allEvents.take(5).toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(tr("featured_events"),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade800,
                                )),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EventByDayScreen(
                                  date: "Tất cả",
                                  events: allEvents,
                                  currentUser: widget.currentUser,
                                ),
                              ),
                            );
                          },
                          child: Text(tr("see_all")),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: displayEvents.length,
                        itemBuilder: (context, index) {
                          final e = displayEvents[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EventDetailScreen(
                                    event: e,
                                    currentUser: widget.currentUser,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: 260,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16)),
                                    child: e.imageFile != null &&
                                            e.imageFile!.isNotEmpty
                                        ? Image.asset(
                                            e.imageFile!,
                                            height: 110,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            height: 110,
                                            color: Colors.grey.shade200,
                                            child: const Center(
                                              child: Icon(
                                                Icons.image_not_supported,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _formatEventDate(e),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),
            Divider(color: Colors.blue.shade200),

            // 🔹 Nhân vật lịch sử
            FutureBuilder<List<Person>>(
              future: persons,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("${tr('error')}: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text(tr("no_person_found")));
                }

                final people = snapshot.data!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr("historical_figures"),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade800,
                              ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AllPersonsScreen(persons: people),
                              ),
                            );
                          },
                          child: Text(tr("see_all")),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 180,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: people.length > 4 ? 4 : people.length,
                      itemBuilder: (context, index) {
                        final p = people[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PersonDetailScreen(person: p),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 40,
                                  backgroundImage: p.imageUrl != null &&
                                          p.imageUrl!.isNotEmpty
                                      ? AssetImage(p.imageUrl!)
                                      : const AssetImage(
                                          "assets/images_date/avatar.png"),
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
                                  _formatPersonDate(p),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatEventDate(Event e) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    if (e.startDate == null || e.startDate!.isEmpty) {
      return tr("unknown_date");
    }

    final start = DateTime.tryParse(e.startDate!);
    final end = e.endDate != null && e.endDate!.isNotEmpty
        ? DateTime.tryParse(e.endDate!)
        : null;

    if (start == null) return tr("unknown_date");

    return end == null
        ? "📅 ${tr('date')}: ${dateFormat.format(start)}"
        : "📅 ${tr('from')} ${dateFormat.format(start)} → ${dateFormat.format(end)}";
  }

  String _formatPersonDate(Person p) {
    if (p.birthDate == null || p.birthDate!.isEmpty) {
      return tr("unknown_birth_year");
    }
    final birth = DateTime.tryParse(p.birthDate!);
    if (birth == null) return tr("unknown_birth_year");

    final dateFormat = DateFormat('dd/MM/yyyy');
    return "${tr('born')}: ${dateFormat.format(birth)}";
  }
}
