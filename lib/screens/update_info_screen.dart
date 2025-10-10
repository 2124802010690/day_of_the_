import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart'; // 🌍 Thêm để hỗ trợ đa ngôn ngữ
import '../models/user_model.dart';

class UpdateInfoScreen extends StatefulWidget {
  final User user;
  const UpdateInfoScreen({super.key, required this.user});

  @override
  State<UpdateInfoScreen> createState() => _UpdateInfoScreenState();
}

class _UpdateInfoScreenState extends State<UpdateInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _usernameController;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.user.fullName ?? '');
    _usernameController = TextEditingController(text: widget.user.username);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _updateUser() {
    if (_formKey.currentState!.validate()) {
      final updatedUser = User(
        userId: widget.user.userId,
        username: _usernameController.text,
        email: widget.user.email,
        passwordHash: widget.user.passwordHash,
        fullName: _fullNameController.text,
        registrationDate: widget.user.registrationDate,
        lastLogin: widget.user.lastLogin,
        isActive: widget.user.isActive,
        passwordResetToken: widget.user.passwordResetToken,
        tokenExpiryTime: widget.user.tokenExpiryTime,
        avatar: widget.user.avatar,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('info_updated'))), // 🌍 tự dịch
      );

      Navigator.pop(context, updatedUser); // ✅ trả về User
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // ✅ để rebuild UI khi ngôn ngữ thay đổi

    return Scaffold(
      backgroundColor: const Color(0xFF003366),
      appBar: AppBar(
        title: Text(
          tr('update_info_title'),
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF003366),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tr('personal_info'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D47A1),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                        _usernameController, tr('username'), Icons.person),
                    const SizedBox(height: 16),
                    _buildTextField(
                        _fullNameController, tr('fullname'), Icons.badge),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D47A1),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _updateUser,
                      child: Text(
                        tr('save_changes'),
                        style:
                            const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF0D47A1)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return tr('enter_field', args: [label]); // 🌍 tự dịch
        }
        return null;
      },
    );
  }
}
