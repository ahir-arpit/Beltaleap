import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/client_controller.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/utils/app_colours.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/view/calender_view.dart';
import 'package:salon_app/view/client_info.dart';
import 'package:salon_app/view/promote_view.dart';
import 'package:salon_app/view/setting_scrreen.dart';
import 'package:salon_app/view/shop_screen.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/view/add_client.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_view.dart';
import 'package:salon_app/view/home_view.dart'; // adjust path if HomeView lives elsewhere

class ClientsView extends StatefulWidget {
  final int initialSelectedIndex;
  const ClientsView({super.key, this.initialSelectedIndex = 2});

  @override
  State<ClientsView> createState() => _ClientsViewState();
}

class _ClientsViewState extends State<ClientsView> {
  final _searchController = TextEditingController();
  late int _selectedTab;
  String _activeSubTab = 'Clients';

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSelectedIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientController>().loadClients();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _goToAddClient() async {
    final user = context.read<AuthController>().user;
    if (user == null) return;

    final allowed = checkPermission(
      context: context,
      user: user,
      permission: AppPermissions.canAddClient,
      deniedMessage: 'You do not have permission to add clients',
      disabledMessage: 'Adding clients has been disabled',
    );
    if (!allowed) return;

    final added = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddClientScreen()),
    );
    if (added == true && mounted) {
      context.read<ClientController>().loadClients();
    }
  }

  void _editClient(ClientModel client) async {
    final user = context.read<AuthController>().user;
    if (user == null) return;

    final allowed = checkPermission(
      context: context,
      user: user,
      permission: AppPermissions.canEditClient,
      deniedMessage: 'You do not have permission to edit clients',
      disabledMessage: 'Editing clients has been disabled',
    );
    if (!allowed) return;

    // Edit Client navigation / flow
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddClientScreen(client: client),
      ),
    );
    if (updated == true && mounted) {
      context.read<ClientController>().loadClients();
    }
  }

  void _deleteClient(String clientId) {
    final user = context.read<AuthController>().user;
    if (user == null) return;

    final allowed = checkPermission(
      context: context,
      user: user,
      permission: AppPermissions.canDeleteClient,
      deniedMessage: 'You do not have permission to delete clients',
      disabledMessage: 'Deleting clients has been disabled',
    );
    if (!allowed) return;

    // Delete Client confirmation
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Client'),
        content: const Text('Are you sure you want to delete this client?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ClientController>().deleteClient(clientId);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.background,
      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedTab,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeView()),
              );
              break;
            case 1:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canUseCalendarAI,
                  adminControl: AdminControls.calendarAI,
                  deniedMessage: 'You do not have permission to access Calendar AI',
                  disabledMessage: 'Calendar AI features have been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const CalendarView()),
              );
              break;
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ClientsView()),
              );
              break;
            case 3:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canUseAIMentor,
                  adminControl: AdminControls.aiMentor,
                  deniedMessage: 'You do not have permission to use AI Mentor',
                  disabledMessage: 'AI Mentor has been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AiMentorScreen(initialSelectedIndex: 3,)),
              );
              break;
            case 4:
              final user = context.read<AuthController>().user;
              if (user != null) {
                final allowed = checkPermission(
                  context: context,
                  user: user,
                  permission: AppPermissions.canAccessShop,
                  deniedMessage: 'You do not have permission to access the shop',
                  disabledMessage: 'Shop access has been disabled',
                );
                if (!allowed) break;
              }
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => ShopController(),
                    child: const ShopScreen(),
                  ),
                ),
              );
              break;
            case 5:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              break;
          }
        },
      ),
      body: Consumer<ClientController>(
        builder: (context, ctrl, _) {
          final displayedClients = _activeSubTab == 'Referrals'
              ? ctrl.filteredClients
                  .where((c) => c.referrals > 0)
                  .toList()
              : ctrl.filteredClients;

          return RefreshIndicator(
            onRefresh: ctrl.refresh,
            color: AppColors.purple500,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(
                    ctrl: ctrl,
                    searchController: _searchController,
                    onAddClient: _goToAddClient,
                    activeTab: _activeSubTab,
                    onTabChanged: (tab) => setState(() => _activeSubTab = tab),
                  ),
                ),
                if (ctrl.isLoading)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  )
                else if (ctrl.error != null)
                  SliverFillRemaining(
                    child: Center(
                      child: Text(
                        ctrl.error!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                else if (displayedClients.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Text(
                        _activeSubTab == 'Referrals'
                            ? 'No referral clients found'
                            : 'No clients found',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _ClientCard(
                          client: displayedClients[i],
                          index: i,
                          showReferralInfo: _activeSubTab == 'Referrals',
                          onEdit: () => _editClient(displayedClients[i]),
                          onDelete: () => _deleteClient(displayedClients[i].id),
                        ),
                        childCount: displayedClients.length,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final ClientController ctrl;
  final TextEditingController searchController;
  final VoidCallback onAddClient;
  final String activeTab;
  final ValueChanged<String> onTabChanged;

  const _Header({
    required this.ctrl,
    required this.searchController,
    required this.onAddClient,
    required this.activeTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Clients',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  PermissionView(
                    permission: AppPermissions.canPromoteClient,
                    adminControl: AdminControls.promotion,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ActionBtn(
                          icon: Icons.bolt_rounded,
                          label: 'Promote',
                          bgColor: const Color(0xFFEF4444),
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => ChangeNotifierProvider.value(
                                value: context.read<ClientController>(),
                                child: const SelectCustomersBottomSheet(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  _ActionBtn(icon: Icons.add, label: 'Add', onTap: onAddClient),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _TabBtn(
                    label: 'Clients',
                    selected: activeTab == 'Clients',
                    onTap: () => onTabChanged('Clients'),
                  ),
                  const SizedBox(width: 8),
                  _TabBtn(
                    label: 'Referrals',
                    selected: activeTab == 'Referrals',
                    onTap: () => onTabChanged('Referrals'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: ctrl.setSearch,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: activeTab == 'Referrals'
                        ? 'Search referrals...'
                        : 'Search clients...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.white.withOpacity(0.6),
                      size: 18,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'All (${ctrl.allCount})',
                      value: 'All',
                      ctrl: ctrl,
                    ),
                    _FilterChip(
                      label: 'New (${ctrl.newCount})',
                      value: 'New',
                      ctrl: ctrl,
                    ),
                    _FilterChip(
                      label: 'Regular (${ctrl.regularCount})',
                      value: 'Regular',
                      ctrl: ctrl,
                    ),
                    _FilterChip(
                      label: 'VIP (${ctrl.vipCount})',
                      value: 'VIP',
                      ctrl: ctrl,
                    ),
                    _FilterChip(
                      label: 'Inactive (${ctrl.inactiveCount})',
                      value: 'Inactive',
                      ctrl: ctrl,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Action Button ─────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? bgColor;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor ?? Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tab Button ────────────────────────────────────────────────
class _TabBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? AppColors.purple500
                : Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ── Filter Chip ───────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final ClientController ctrl;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    final selected = ctrl.filter == value;
    return GestureDetector(
      onTap: () => ctrl.setFilter(value),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? AppColors.purple500
                : Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

// ── Client Card ───────────────────────────────────────────────
class _ClientCard extends StatelessWidget {
  final ClientModel client;
  final int index;
  final bool showReferralInfo;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _ClientCard({
    required this.client,
    this.index = 0,
    this.showReferralInfo = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (showReferralInfo) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClientInfoScreen(clientId: client.id),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFD946EF),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '#${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      client.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      client.phone,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${client.referrals}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'referrals',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right,
                        size: 14,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ClientInfoScreen(clientId: client.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  client.initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          client.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: client.statusColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          client.displayStatus,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (client.birthday != null &&
                          client.birthday!.month == DateTime.now().month &&
                          client.birthday!.day == DateTime.now().day) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEC4899),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.cake, color: Colors.white, size: 10),
                              SizedBox(width: 3),
                              Text(
                                'Birthday',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (client.anniversary != null &&
                          client.anniversary!.month == DateTime.now().month &&
                          client.anniversary!.day == DateTime.now().day) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF43F5E),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.favorite, color: Colors.white, size: 10),
                              SizedBox(width: 3),
                              Text(
                                'Anniversary',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    client.phone,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 12,
                        color: Colors.white.withOpacity(0.6),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${client.totalVisits}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.currency_rupee,
                        size: 12,
                        color: Colors.white.withOpacity(0.6),
                      ),
                      Text(
                        '${client.totalSpent.toInt()}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                      if (client.lastVisit.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        Text(
                          client.lastVisit,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (showReferralInfo) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.card_giftcard, size: 12, color: Colors.white70),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Referred: ${client.referrals} clients'
                            '${client.referralCode.isNotEmpty ? ' • Code: ${client.referralCode}' : ''}'
                            '${client.referredBy != null && client.referredBy!.isNotEmpty ? ' • Ref By: ${client.referredBy}' : ''}',
                            style: const TextStyle(fontSize: 11, color: Colors.white70),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: Colors.white.withOpacity(0.6),
                size: 18,
              ),
              color: const Color(0xFF1F2937),
              onSelected: (val) {
                if (val == 'edit') {
                  onEdit?.call();
                } else if (val == 'delete') {
                  onDelete?.call();
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 16, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Edit', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 16, color: Colors.redAccent),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.redAccent)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}