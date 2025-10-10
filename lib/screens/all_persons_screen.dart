import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/person.dart';
import 'person_detail_screen.dart';

class AllPersonsScreen extends StatefulWidget {
  final List<Person> persons;

  const AllPersonsScreen({super.key, required this.persons});

  @override
  State<AllPersonsScreen> createState() => _AllPersonsScreenState();
}

class _AllPersonsScreenState extends State<AllPersonsScreen> {
  late List<Person> _filteredPersons;
  bool _isSearching = false;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _filteredPersons = widget.persons;
  }

  /// Hàm lọc danh sách theo từ khoá
  void _filterPersons(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredPersons = widget.persons;
      } else {
        _filteredPersons = widget.persons
            .where((p) =>
                p.fullName.toLowerCase().contains(query.toLowerCase().trim()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // ⚡ Buộc rebuild khi đổi ngôn ngữ

    return Scaffold(
      appBar: AppBar(
        title: !_isSearching
            ? Text(tr('all_historical_figures'))
            : TextField(
                autofocus: true,
                onChanged: _filterPersons,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: tr('search_person'),
                  hintStyle: const TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
              ),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = "";
                  _filteredPersons = widget.persons;
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: _filteredPersons.isEmpty
          ? Center(
              child: Text(
                tr('no_person_found'),
                style: const TextStyle(fontSize: 16),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 190,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _filteredPersons.length,
                itemBuilder: (context, index) {
                  final person = _filteredPersons[index];
                  return _buildPersonCard(context, person);
                },
              ),
            ),
    );
  }

  /// 🔹 Widget hiển thị mỗi nhân vật
  Widget _buildPersonCard(BuildContext context, Person person) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PersonDetailScreen(person: person),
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
              backgroundImage: person.imageUrl != null &&
                      person.imageUrl!.isNotEmpty
                  ? AssetImage(person.imageUrl!)
                  : const AssetImage("assets/images_date/avatar.png"),
            ),
            const SizedBox(height: 10),
            Text(
              person.fullName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              _getBirthDateText(person, dateFormat),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Hiển thị ngày sinh (đa ngôn ngữ)
  String _getBirthDateText(Person person, DateFormat dateFormat) {
    if (person.birthDate == null || person.birthDate!.isEmpty) {
      return tr('unknown_birth_year');
    }

    final birth = DateTime.tryParse(person.birthDate!);
    if (birth == null) return tr('unknown_birth_year');

    return "${tr('born')}: ${dateFormat.format(birth)}";
  }
}
