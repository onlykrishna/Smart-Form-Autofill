import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/saved_data_controller.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/address_model.dart';

class SavedDataView extends GetView<SavedDataController> {
  const SavedDataView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text('Saved Data'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(text: 'Profiles'),
              Tab(text: 'Addresses'),
              Tab(text: 'Statistics'),
            ],
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: TextField(
                  controller: controller.searchController,
                  decoration: InputDecoration(
                    hintText: 'Search saved entries...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: Obx(() =>
                        controller.searchQuery.value.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  controller.searchController.clear();
                                },
                                splashRadius: 16,
                              )
                            : const SizedBox.shrink()),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            BorderSide(color: Colors.grey.shade300)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            BorderSide(color: Colors.grey.shade300)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: Color(0xFF1565C0), width: 2)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _ProfilesTab(controller: controller),
                    _AddressesTab(controller: controller),
                    _StatsTab(controller: controller),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// ── Profiles Tab ──────────────────────────────────────────────────────────────
class _ProfilesTab extends StatelessWidget {
  final SavedDataController controller;
  const _ProfilesTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final users = controller.filteredUsers;
      if (users.isEmpty) {
        return const _EmptyState(
            icon: Icons.person_off_outlined,
            label: 'No profiles saved yet');
      }
      return RefreshIndicator(
        onRefresh: controller.loadAll,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          itemCount: users.length,
          itemBuilder: (_, i) => _ProfileCard(
            user: users[i],
            onAutofill: () => controller.autofillFromUser(users[i]),
            onEdit: () => controller.editUser(users[i]),
            onDelete: () => _confirmDelete(context, () {
              controller.deleteUser(users[i].id!);
            }),
          ),
        ),
      );
    });
  }
}

class _ProfileCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onAutofill;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProfileCard({
    required this.user,
    required this.onAutofill,
    required this.onEdit,
    required this.onDelete,
  });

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFE3F2FD),
                child: Text(user.initials,
                    style: const TextStyle(
                        color: Color(0xFF1565C0),
                        fontWeight: FontWeight.w700,
                        fontSize: 14)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(user.email,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('${user.usageCount}x used',
                    style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF1565C0),
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (user.phone.isNotEmpty) _Chip(user.phone),
              if (user.occupation != null && user.occupation!.isNotEmpty)
                _Chip(user.occupation!),
              if (user.organization != null && user.organization!.isNotEmpty)
                _Chip(user.organization!),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionBtn(
                  label: 'Autofill',
                  icon: Icons.auto_awesome,
                  color: const Color(0xFF1565C0),
                  onTap: onAutofill),
              const SizedBox(width: 8),
              _ActionBtn(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  color: Colors.grey.shade700,
                  onTap: onEdit),
              const SizedBox(width: 8),
              _ActionBtn(
                  label: 'Delete',
                  icon: Icons.delete_outline,
                  color: const Color(0xFFC62828),
                  onTap: onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Addresses Tab ────────────────────────────────────────────────────────────
class _AddressesTab extends StatelessWidget {
  final SavedDataController controller;
  const _AddressesTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final addrs = controller.filteredAddresses;
      if (addrs.isEmpty) {
        return const _EmptyState(
            icon: Icons.location_off_outlined,
            label: 'No addresses saved yet');
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        itemCount: addrs.length,
        itemBuilder: (_, i) => _AddressCard(
          address: addrs[i],
          onEdit: () => controller.editAddress(addrs[i]),
          onDelete: () => _confirmDelete(context, () {
            controller.deleteAddress(addrs[i].id!);
          }),
        ),
      );
    });
  }
}

class _AddressCard extends StatelessWidget {
  final AddressModel address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AddressCard(
      {required this.address, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final typeColors = {
      'home': const Color(0xFF1565C0),
      'work': const Color(0xFF2E7D32),
      'shipping': const Color(0xFFE65100),
      'billing': const Color(0xFF6A1B9A),
    };
    final color = typeColors[address.addressType] ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.location_on_outlined,
                    color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(address.addressLine1,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(address.shortAddress,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(
                    address.addressType[0].toUpperCase() +
                        address.addressType.substring(1),
                    style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ActionBtn(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  color: Colors.grey.shade700,
                  onTap: onEdit),
              const SizedBox(width: 8),
              _ActionBtn(
                  label: 'Delete',
                  icon: Icons.delete_outline,
                  color: const Color(0xFFC62828),
                  onTap: onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Statistics Tab ───────────────────────────────────────────────────────────
class _StatsTab extends StatelessWidget {
  final SavedDataController controller;
  const _StatsTab({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        children: [
          Obx(() => GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.6,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  _StatCard(
                      label: 'Profiles saved',
                      value: '${controller.stats['users'] ?? 0}',
                      icon: Icons.person_outline,
                      color: const Color(0xFF1565C0)),
                  _StatCard(
                      label: 'Addresses',
                      value: '${controller.stats['addresses'] ?? 0}',
                      icon: Icons.location_on_outlined,
                      color: const Color(0xFF2E7D32)),
                  _StatCard(
                      label: 'Total autofills',
                      value: '${controller.stats['total_autofills'] ?? 0}',
                      icon: Icons.auto_awesome,
                      color: const Color(0xFFE65100)),
                  _StatCard(
                      label: 'History entries',
                      value: '${controller.stats['history_entries'] ?? 0}',
                      icon: Icons.history,
                      color: const Color(0xFF6A1B9A)),
                ],
              )),
          const SizedBox(height: 16),

          // Field usage breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('FIELD USAGE FREQUENCY',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey,
                        letterSpacing: 0.8)),
                const SizedBox(height: 14),
                Obx(() {
                  final entries = controller.usageStats.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value));
                  if (entries.isEmpty) {
                    return const Text('No usage data yet',
                        style: TextStyle(color: Colors.grey));
                  }
                  final max =
                      entries.isNotEmpty ? entries.first.value : 1;
                  return Column(
                    children: entries
                        .take(8)
                        .map((e) => _UsageBar(
                              field: e.key,
                              count: e.value,
                              maxCount: max,
                            ))
                        .toList(),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Clear history button
          OutlinedButton.icon(
            onPressed: controller.clearHistory,
            icon: const Icon(Icons.delete_sweep_outlined, size: 18),
            label: const Text('Clear suggestion history'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageBar extends StatelessWidget {
  final String field;
  final int count;
  final int maxCount;
  const _UsageBar(
      {required this.field, required this.count, required this.maxCount});

  @override
  Widget build(BuildContext context) {
    final pct = maxCount > 0 ? count / maxCount : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(field,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 6,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation(Color(0xFF1565C0)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text('$count',
              style:
                  const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────
void _confirmDelete(BuildContext context, VoidCallback onConfirm) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Confirm Delete'),
      content: const Text('This entry will be permanently removed.'),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(label,
          style:
              TextStyle(fontSize: 11, color: Colors.grey.shade700)),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.label,
      required this.icon,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: color)),
              Text(label,
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey.shade500)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String label;
  const _EmptyState({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(label,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
        ],
      ),
    );
  }
}
