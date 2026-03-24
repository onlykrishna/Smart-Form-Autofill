import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_autofill/app/routes/app_routes.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('SmartFill'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () => Get.toNamed(AppRoutes.savedData),
            tooltip: 'Saved Data',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(AppRoutes.settings),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: controller.loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Stats banner ───────────────────────────────────────────
                _StatsBanner(
                  users: controller.stats['users'] ?? 0,
                  autofills: controller.stats['total_autofills'] ?? 0,
                ),
                const SizedBox(height: 24),

                // ── Form templates ─────────────────────────────────────────
                _SectionHeader(
                  title: 'Form Templates',
                  action: null,
                ),
                const SizedBox(height: 12),
                _TemplateGrid(),
                const SizedBox(height: 24),

                // ── Recent profiles ────────────────────────────────────────
                if (controller.recentUsers.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Quick Autofill',
                    action: TextButton(
                      onPressed: () => Get.toNamed(AppRoutes.savedData),
                      child: const Text('See all'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...controller.recentUsers.map(
                    (u) => _QuickFillCard(
                      user: u,
                      onTap: () => controller.quickFillPersonalForm(u),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _StatsBanner extends StatelessWidget {
  final int users;
  final int autofills;
  const _StatsBanner({required this.users, required this.autofills});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SmartFill',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('$users profiles saved · $autofills autofills used',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outlined,
                          size: 12, color: Colors.white70),
                      SizedBox(width: 4),
                      Text('100% local · no cloud',
                          style:
                              TextStyle(color: Colors.white, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.auto_awesome,
              color: Colors.white38, size: 48),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? action;
  const _SectionHeader({required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700)),
        const Spacer(),
        if (action != null) action!,
      ],
    );
  }
}

class _TemplateGrid extends StatelessWidget {
  final _templates = const [
    _Template(
      icon: Icons.person_outline,
      label: 'Personal Info',
      subtitle: '8 smart fields',
      color: Color(0xFF1565C0),
      route: AppRoutes.personalForm,
    ),
    _Template(
      icon: Icons.location_on_outlined,
      label: 'Address',
      subtitle: 'Home / Work / Shipping',
      color: Color(0xFF2E7D32),
      route: AppRoutes.addressForm,
    ),
    _Template(
      icon: Icons.contact_phone_outlined,
      label: 'Contact',
      subtitle: 'Name, email, phone',
      color: Color(0xFFE65100),
      route: AppRoutes.contactForm,
    ),
    _Template(
      icon: Icons.app_registration_outlined,
      label: 'Registration',
      subtitle: 'Username & password',
      color: Color(0xFF6A1B9A),
      route: AppRoutes.personalForm,
    ),
  ];

  const _TemplateGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: _templates
          .map((t) => _TemplateCard(template: t))
          .toList(),
    );
  }
}

class _Template {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final String route;
  const _Template({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.route,
  });
}

class _TemplateCard extends StatelessWidget {
  final _Template template;
  const _TemplateCard({required this.template});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(template.route),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: template.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  Icon(template.icon, color: template.color, size: 22),
            ),
            const Spacer(),
            Text(template.label,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 2),
            Text(template.subtitle,
                style: TextStyle(
                    fontSize: 11, color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }
}

class _QuickFillCard extends StatelessWidget {
  final dynamic user;
  final VoidCallback onTap;
  const _QuickFillCard({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFE3F2FD),
            child: Text(user.initials,
                style: const TextStyle(
                    color: Color(0xFF1565C0),
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.fullName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(user.email,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.auto_awesome, size: 14),
            label: const Text('Fill'),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFE3F2FD),
              foregroundColor: const Color(0xFF1565C0),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }
}
