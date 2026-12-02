import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/user_settings.dart';
import 'package:southsea_cinema/repositories/user_settings_repository.dart';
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
  final _repository = UserSettingsRepository();

  UserSettings _settings = UserSettings();

  bool _receiveNewsletter = false;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _loadFailed = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
      _message = '';
    });

    try {
      final settings = await _repository.loadSettings();

      if (!mounted) {
        return;
      }

      setState(() {
        _settings = settings;
        _nameController.text = settings.name;
        _addressController.text = settings.address;
        _emailController.text = settings.email;
        _patronNumberController.text = settings.patronNumber;
        _receiveNewsletter = settings.receiveNewsletter;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
        _loadFailed = true;
        _message = 'Could not load your settings. Please try again.';
      });
    }
  }

  Future<void> _saveSettings() async {
    if (_isSaving) {
      return;
    }

    final settings = UserSettings(
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      email: _emailController.text.trim(),
      patronNumber: _patronNumberController.text.trim(),
      receiveNewsletter: _receiveNewsletter,
    );

    setState(() {
      _isSaving = true;
      _message = 'Saving settings...';
    });

    try {
      await _repository.saveSettings(settings);

      if (!mounted) {
        return;
      }

      setState(() {
        _settings = settings;
        _isSaving = false;
        _message = 'Settings saved for ${settings.name}';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isSaving = false;
        _message = 'Could not save your settings. Please try again.';
      });
    }
  }

  void _cancelChanges() {
    if (_isSaving) {
      return;
    }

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
    Widget content;

    if (_isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_loadFailed) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_message),
              const SizedBox(height: 20),
              PrimaryButton(label: 'TRY AGAIN', onPressed: _loadSettings),
            ],
          ),
        ),
      );
    } else {
      content = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nameController,
            readOnly: _isSaving,
            decoration: const InputDecoration(
              labelText: 'Full name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _addressController,
            readOnly: _isSaving,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _emailController,
            readOnly: _isSaving,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _patronNumberController,
            readOnly: _isSaving,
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
            onChanged: _isSaving
                ? null
                : (bool value) {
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
                onPressed: _isSaving ? null : _cancelChanges,
                child: const Text('CANCEL'),
              ),
              PrimaryButton(
                label: 'SAVE SETTINGS',
                onPressed: _isSaving ? null : _saveSettings,
              ),
            ],
          ),
          if (_message.isNotEmpty) ...[
            const SizedBox(height: 20),
            Semantics(liveRegion: true, child: Text(_message)),
          ],
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Settings')),
      drawer: const NavDrawer(),
      body: content,
    );
  }
}
