import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/db_helper.dart';
import '../models/user_model.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

String hashPassword(String password) {
  final bytes = utf8.encode(password);
  final digest = sha256.convert(bytes);
  return digest.toString();
}

enum AlphaOption { both, lowercase, uppercase }
enum NonAlphaOption { both, numbers, symbols }

class ChangePasswordScreen extends StatefulWidget {
  final int userId;
  const ChangePasswordScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  double _passwordStrength = 0.0;
  String _passwordStrengthLabel = "very_weak".tr();

  String _message = '';
  bool _isSuccess = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _newPasswordController.addListener(() {
      _checkPasswordStrength(_newPasswordController.text);
    });
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _generatePassword({
    int length = 12,
    AlphaOption alpha = AlphaOption.both,
    NonAlphaOption nonAlpha = NonAlphaOption.both,
  }) {
    const lower = 'abcdefghijklmnopqrstuvwxyz';
    const upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const numbers = '0123456789';
    const symbols = '!@#\$%^&*()_-+=<>?';

    String pool = '';
    if (alpha == AlphaOption.both) {
      pool += lower + upper;
    } else if (alpha == AlphaOption.lowercase) {
      pool += lower;
    } else {
      pool += upper;
    }

    if (nonAlpha == NonAlphaOption.both) {
      pool += numbers + symbols;
    } else if (nonAlpha == NonAlphaOption.numbers) {
      pool += numbers;
    } else {
      pool += symbols;
    }

    final rand = Random.secure();
    return List.generate(length, (index) => pool[rand.nextInt(pool.length)]).join();
  }

  void _checkPasswordStrength(String password) {
    double strength = 0;

    if (password.isEmpty) {
      strength = 0;
      _passwordStrengthLabel = tr('very_weak');
    } else {
      if (password.length >= 8) strength += 0.25;
      if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.25;
      if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.25;
      if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.25;

      if (strength <= 0.25) {
        _passwordStrengthLabel = tr('very_weak');
      } else if (strength <= 0.5) {
        _passwordStrengthLabel = tr('weak');
      } else if (strength <= 0.75) {
        _passwordStrengthLabel = tr('medium');
      } else {
        _passwordStrengthLabel = tr('strong');
      }
    }

    setState(() {
      _passwordStrength = strength;
    });
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _message = '';
    });

    final oldPass = _currentPasswordController.text.trim();
    final newPass = _newPasswordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (newPass != confirm) {
      setState(() {
        _isLoading = false;
        _message = tr('password_mismatch');
        _isSuccess = false;
      });
      return;
    }

    final oldPassHash = hashPassword(oldPass);
    final db = DBHelper();
    final user = await db.getUserById(widget.userId);

    if (user == null) {
      setState(() {
        _isLoading = false;
        _message = tr('user_not_found');
        _isSuccess = false;
      });
      return;
    }

    if (user.passwordHash != oldPassHash) {
      setState(() {
        _isLoading = false;
        _message = tr('incorrect_current_password');
        _isSuccess = false;
      });
      return;
    }

    final newPassHash = hashPassword(newPass);
    final result = await db.updateUserPassword(widget.userId, newPassHash);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result > 0) {
      setState(() {
        _message = tr('password_change_success');
        _isSuccess = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('password_change_success'))),
      );

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context);
      });
    } else {
      setState(() {
        _message = tr('password_change_error');
        _isSuccess = false;
      });
    }
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hintKey,
    bool obscureText, {
    required VoidCallback onToggle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock, color: Colors.grey),
          hintText: tr(hintKey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          suffixIcon: IconButton(
            icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility),
            onPressed: onToggle,
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return tr('enter_field', args: [tr(hintKey)]);
          }
          if (hintKey == 'confirm_new_password' && value != _newPasswordController.text) {
            return tr('password_mismatch');
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF003366),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Positioned(
            top: MediaQuery.of(context).size.height * 0.05,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const Icon(Icons.lock, color: Colors.white, size: 80),
                const SizedBox(height: 10),
                Text(
                  tr('change_password'),
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30.0),
                  topRight: Radius.circular(30.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        tr('update_password'),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF003366)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      _buildTextField(_currentPasswordController, 'current_password', _obscureCurrent,
                          onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent)),
                      const SizedBox(height: 20),
                      _buildTextField(_newPasswordController, 'new_password', _obscureNew,
                          onToggle: () => setState(() => _obscureNew = !_obscureNew)),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: _passwordStrength,
                        backgroundColor: Colors.grey[300],
                        color: _passwordStrength >= 0.75
                            ? Colors.green
                            : _passwordStrength >= 0.5
                                ? Colors.orange
                                : Colors.red,
                        minHeight: 6,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${tr('strength')}: $_passwordStrengthLabel",
                        style: TextStyle(
                          color: _passwordStrength >= 0.75
                              ? Colors.green
                              : _passwordStrength >= 0.5
                                  ? Colors.orange
                                  : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(_confirmPasswordController, 'confirm_new_password', _obscureConfirm,
                          onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm)),
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _changePassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF003366),
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(tr('change_password_button'),
                                style: const TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(height: 20),
                      if (_message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            _message,
                            style: TextStyle(color: _isSuccess ? Colors.green : Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
