import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:easy_localization/easy_localization.dart';

import '../services/db_helper.dart';
import '../models/user_model.dart';
import 'login_screen.dart';
import 'update_info_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late User _user;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');

    if (userId != null) {
      final dbUser = await DBHelper().getUserById(userId);
      if (dbUser != null) {
        if (!mounted) return;
        setState(() {
          _user = dbUser;
        });
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      _user = widget.user;
    });
  }

  Future<void> _saveUser(User updatedUser) async {
    await DBHelper().updateUser(updatedUser);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = p.basename(pickedFile.path);
      final savedImage =
          await File(pickedFile.path).copy('${appDir.path}/$fileName');

      final updated = User(
        userId: _user.userId,
        username: _user.username,
        email: _user.email,
        passwordHash: _user.passwordHash,
        fullName: _user.fullName,
        registrationDate: _user.registrationDate,
        lastLogin: _user.lastLogin,
        isActive: _user.isActive,
        passwordResetToken: _user.passwordResetToken,
        tokenExpiryTime: _user.tokenExpiryTime,
        avatar: savedImage.path,
      );

      if (!mounted) return;
      setState(() {
        _user = updated;
      });

      await DBHelper().updateUser(updated);
      Navigator.pop(context, updated);
    }
  }

  // ✅ Thêm chức năng đổi ngôn ngữ
Future<void> _changeLanguage() async {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.language, color: Colors.blue),
            title: const Text("Tiếng Việt"),
            onTap: () async {
              await context.setLocale(const Locale('vi'));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('language_switched'))),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.blue),
            title: const Text("English"),
            onTap: () async {
              await context.setLocale(const Locale('en'));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('language_switched'))),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.blue),
            title: const Text("中文"),
            onTap: () async {
              await context.setLocale(const Locale('zh'));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('language_switched'))),
              );
            },
          ),
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF003366),
      appBar: AppBar(
        title: Text(tr('profile_info'),
            style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF003366),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 8,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage:
                          (_user.avatar != null && File(_user.avatar!).existsSync())
                              ? FileImage(File(_user.avatar!))
                              : const AssetImage("assets/images_date/avatar.png")
                                  as ImageProvider,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _user.fullName?.isNotEmpty == true
                        ? _user.fullName!
                        : _user.username,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _user.email,
                    style:
                        const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  _buildInfoRow(Icons.account_circle, tr('fullname'),
                      _user.fullName ?? tr('not_set')),
                  _buildInfoRow(Icons.person, tr('username'), _user.username),
                  _buildInfoRow(Icons.email, "Email", _user.email),
                  const SizedBox(height: 30),
                  _buildActionButtons(context),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      _logout();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                            builder: (context) => const LoginScreen()),
                        (Route<dynamic> route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: Text(tr('logout'),
                        style: const TextStyle(
                            fontSize: 16, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(
          icon: Icons.edit,
          label: tr('update'),
          onPressed: () async {
            final updatedUser = await Navigator.push<User?>(
              context,
              MaterialPageRoute(
                builder: (context) => UpdateInfoScreen(user: _user),
              ),
            );
            if (updatedUser != null) {
              setState(() {
                _user = updatedUser;
              });
              _saveUser(_user);
            }
          },
        ),
        _buildActionButton(
          icon: Icons.lock,
          label: tr('change_password'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    ChangePasswordScreen(userId: _user.userId!),
              ),
            );
          },
        ),
        // 🔹 Thêm nút đổi ngôn ngữ
        _buildActionButton(
          icon: Icons.language,
          label: tr('language'),
          onPressed: _changeLanguage,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0D47A1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white),
          ),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}
