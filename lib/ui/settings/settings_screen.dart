import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/source_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _refreshRadio() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final registry = ref.watch(sourceRegistryProvider);
    final storage = ref.watch(storageProvider);
    final stations = storage.getRadioStations();

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Ваши API-ключи (хранятся только на устройстве)',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          _credTile(context, 'SoundCloud client_id', 'soundcloud_client_id',
              'из soundcloud.com/you/apps'),
          _credTile(context, 'Spotify access token', 'spotify_access_token',
              'из developer.spotify.com/dashboard'),
          _credTile(context, 'YouTube Data API key', 'youtube_api_key',
              'Google Cloud Console → YouTube Data API v3'),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Источники музыки',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ...registry.sources.map(
            (s) => ListTile(
              leading: Icon(
                s.isConfigured ? Icons.cloud_done : Icons.cloud_off,
                color: s.isConfigured ? Colors.green : Colors.orange,
              ),
              title: Text(s.displayName),
              subtitle: Text(s.isConfigured ? s.description : 'Не настроен — задайте ключ через --dart-define'),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Text('Интернет-радио',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _addStation(context),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _refreshRadio,
                ),
              ],
            ),
          ),
          if (stations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Добавьте радиостанцию по прямому URL потока (mp3/aac).'),
            )
          else
            ...stations.map(
              (s) => ListTile(
                leading: const Icon(Icons.radio),
                title: Text(s.title),
                subtitle: Text(s.streamUrl ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await storage.removeRadioStation(s.id);
                    setState(() {});
                  },
                ),
              ),
            ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Aurora Music 1.0.0\nЛокальное воспроизведение и онлайн-источники '
              'через их официальные API. Ключи задаются через --dart-define и не хранятся в коде.',
              style: TextStyle(color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }

  Widget _credTile(
      BuildContext context, String label, String key, String hint) {
    final storage = ref.watch(storageProvider);
    final current = storage.getCredential(key);
    return ListTile(
      leading: Icon(
        current != null && current.isNotEmpty ? Icons.vpn_key : Icons.vpn_key_off,
        color: current != null && current.isNotEmpty ? Colors.green : Colors.orange,
      ),
      title: Text(label),
      subtitle: Text(current != null && current.isNotEmpty
          ? 'Задан (${current.length} симв.)'
          : 'Не задан — $hint'),
      trailing: const Icon(Icons.edit),
      onTap: () => _editCred(context, label, key),
    );
  }

  void _editCred(BuildContext context, String label, String key) {
    final storage = ref.read(storageProvider);
    final controller = TextEditingController(text: storage.getCredential(key) ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Вставьте ключ/токен'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              await storage.setCredential(key, controller.text);
              if (context.mounted) Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _addStation(BuildContext context) {
    final nameController = TextEditingController();
    final urlController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новая радиостанция'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: 'Название'),
            ),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(hintText: 'URL потока (mp3/aac)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final url = urlController.text.trim();
              if (name.isEmpty || url.isEmpty) return;
              await ref
                  .read(storageProvider)
                  .addRadioStation(name: name, url: url);
              if (context.mounted) Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }
}
