import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SettingsGroup(
              title: 'Autofill',
              children: [
                Obx(() => _ToggleTile(
                      icon: Icons.auto_awesome,
                      iconColor: const Color(0xFF1565C0),
                      title: 'Enable autofill',
                      subtitle: 'Show smart suggestions while typing',
                      value: s.autofillEnabled.value,
                      onChanged: s.setAutofillEnabled,
                    )),
                Obx(() => _ToggleTile(
                      icon: Icons.save_outlined,
                      iconColor: const Color(0xFF2E7D32),
                      title: 'Auto-save form data',
                      subtitle: 'Save filled values for future suggestions',
                      value: s.autoSave.value,
                      onChanged: s.setAutoSave,
                    )),
                Obx(() => _ToggleTile(
                      icon: Icons.trending_up,
                      iconColor: const Color(0xFFE65100),
                      title: 'Rank by frequency',
                      subtitle: 'Most-used values appear first',
                      value: s.rankByFrequency.value,
                      onChanged: s.setRankByFrequency,
                    )),
                Obx(() => _ToggleTile(
                      icon: Icons.access_time,
                      iconColor: const Color(0xFF6A1B9A),
                      title: 'Rank by recency',
                      subtitle: 'Recently used values rank higher',
                      value: s.rankByRecency.value,
                      onChanged: s.setRankByRecency,
                    )),
              ],
            ),
            const SizedBox(height: 14),

            _SettingsGroup(
              title: 'Security & Privacy',
              children: [
                Obx(() => _ToggleTile(
                      icon: Icons.lock_outline,
                      iconColor: const Color(0xFFC62828),
                      title: 'Encrypt sensitive fields',
                      subtitle: 'AES-256 for emails and phone numbers',
                      value: s.encryptSensitive.value,
                      onChanged: s.setEncryptSensitive,
                    )),
                _InfoTile(
                  icon: Icons.cloud_off_outlined,
                  iconColor: Colors.grey.shade600,
                  title: 'Local storage only',
                  subtitle: 'All data stays on your device. No cloud sync.',
                ),
              ],
            ),
            const SizedBox(height: 14),

            _SettingsGroup(
              title: 'Suggestion Limit',
              children: [
                Obx(() => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Max suggestions per field',
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE3F2FD),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('${s.suggestionLimit.value}',
                                    style: const TextStyle(
                                        color: Color(0xFF1565C0),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                              ),
                            ],
                          ),
                          Slider(
                            value: s.suggestionLimit.value.toDouble(),
                            min: 3,
                            max: 10,
                            divisions: 7,
                            activeColor: const Color(0xFF1565C0),
                            onChanged: (v) => s.setSuggestionLimit(v.round()),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
            const SizedBox(height: 14),

            _SettingsGroup(
              title: 'Data Management',
              children: [
                _ButtonTile(
                  icon: Icons.delete_sweep_outlined,
                  iconColor: Colors.orange.shade700,
                  title: 'Reset settings to defaults',
                  onTap: controller.resetSettings,
                ),
                _ButtonTile(
                  icon: Icons.delete_forever_outlined,
                  iconColor: const Color(0xFFC62828),
                  title: 'Clear all saved data',
                  subtitle: 'Permanently deletes all profiles, addresses & history',
                  isDestructive: true,
                  onTap: controller.clearAllData,
                ),
              ],
            ),
            const SizedBox(height: 20),

            Center(
              child: Text(
                'SmartFill v1.0.0 · Built with Flutter & SQLite',
                style: TextStyle(
                    fontSize: 12, color: Colors.grey.shade400),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsGroup({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title.toUpperCase(),
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.8)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: children
                .asMap()
                .entries
                .map((e) => Column(
                      children: [
                        e.value,
                        if (e.key < children.length - 1)
                          Divider(
                              height: 1,
                              indent: 52,
                              color: Colors.grey.shade100),
                      ],
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final Future<void> Function(bool) onChanged;

  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      trailing: Switch.adaptive(
        value: value,
        activeColor: const Color(0xFF1565C0),
        onChanged: onChanged,
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  const _InfoTile(
      {required this.icon,
      required this.iconColor,
      required this.title,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    );
  }
}

class _ButtonTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool isDestructive;
  final VoidCallback onTap;
  const _ButtonTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDestructive ? const Color(0xFFC62828) : null)),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500))
          : null,
      trailing: Icon(Icons.chevron_right,
          color: Colors.grey.shade400, size: 20),
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    );
  }
}
