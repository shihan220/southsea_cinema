import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/user_settings.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() {
    return _SettingsViewState();
  }
}

class _SettingsViewState extends State<SettingsView> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _patronNumberController = TextEditingController();

  final _settings = UserSettings();

  bool _receiveNewsletter = false;
  String _message = '';

  void _saveSettings() {
    setState(() {
      _settings.name = _nameController.text.trim();
      _settings.address = _addressController.text.trim();
      _settings.email = _emailController.text.trim();
      _settings.patronNumber = _patronNumberController.text.trim();
      _settings.receiveNewsletter = _receiveNewsletter;

      _message = 'Settings saved for ${_settings.name}';
    });
  }

  void _cancelChanges() {
    setState(() {
      _nameController.text = _settings.name;
      _addressController.text = _settings.address;
      _emailController.text = _settings.email;
      _patronNumberController.text = _settings.patronNumber;
      _receiveNewsletter = _settings.receiveNewsletter;
      _message = '';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _patronNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Settings'),
      ),
      drawer: const NavDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _addressController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _patronNumberController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Patron Number',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          SwitchListTile(
            title: const Text('Receive newsletter and offers'),
            value: _receiveNewsletter,
            onChanged: (bool value) {
              setState(() {
                _receiveNewsletter = value;
              });
            },
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: cinemaSurface,
                  foregroundColor: cinemaFontWhite,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: _cancelChanges,
                child: const Text('CANCEL'),
              ),
              PrimaryButton(
                label: 'SAVE SETTINGS',
                onPressed: _saveSettings,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(_message),
        ],
      ),
    );
  }
}
