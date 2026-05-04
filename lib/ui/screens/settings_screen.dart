import 'package:flutter/material.dart';

/// Settings screen for game options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: const [
          SwitchListTile(
            title: Text('Ses Efektleri'),
            subtitle: Text('Kart oynama sesleri'),
            value: true,
            onChanged: null, // TODO: Wire to settings provider
          ),
          SwitchListTile(
            title: Text('Animasyonlar'),
            subtitle: Text('Kart hareket animasyonları'),
            value: true,
            onChanged: null,
          ),
          ListTile(
            title: Text('AI Hızı'),
            subtitle: Text('Yapay zeka hamle gecikmesi'),
            trailing: Text('600ms'),
          ),
          AboutListTile(
            icon: Icon(Icons.info),
            applicationName: 'Batak',
            applicationVersion: '1.0.0',
            applicationLegalese: 'İhaleli Eşli Batak',
          ),
        ],
      ),
    );
  }
}
