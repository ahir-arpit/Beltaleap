import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/admin_users_controller.dart';
import '../model/admin_user_model.dart';
import '../model/admin_user_action_models.dart';
import '../widgets/admin_bottom_navigation.dart';
import 'admin_dashboard_screen.dart';
import 'admin_salons_screen.dart';
import 'subscription_payments_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminUsersController>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AdminUsersController()..fetchUsers(),
      child: Consumer<AdminUsersController>(
        builder: (context, controller, child) {
          return Scaffold(
            backgroundColor: const Color(0xFF9333EA), // Brand Purple Background
            extendBody: true,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: const Color(0xFF9333EA),
              elevation: 0,
              centerTitle: true,
              title: const Text(
                'Users Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () => controller.fetchUsers(),
                  tooltip: 'Refresh Users',
                ),
              ],
            ),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // 0. TOP STATS CARDS (Web Dashboard Header matching Screenshot 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 600;
                        if (isWide) {
                          return Row(
                            children: [
                              Expanded(
                                child: _buildWebStatCard(
                                  'TOTAL USERS',
                                  '${controller.totalCount}',
                                  const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildWebStatCard(
                                  'OWNERS',
                                  '${controller.ownerCount}',
                                  const Color(0xFF9333EA),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildWebStatCard(
                                  'TEAM',
                                  '${controller.teamCount}',
                                  const Color(0xFF2563EB),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildWebStatCard(
                                  'ACTIVE',
                                  controller.activePercentage,
                                  const Color(0xFF16A34A),
                                ),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildWebStatCard(
                                    'TOTAL USERS',
                                    '${controller.totalCount}',
                                    const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildWebStatCard(
                                    'OWNERS',
                                    '${controller.ownerCount}',
                                    const Color(0xFF9333EA),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildWebStatCard(
                                    'TEAM',
                                    '${controller.teamCount}',
                                    const Color(0xFF2563EB),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildWebStatCard(
                                    'ACTIVE',
                                    controller.activePercentage,
                                    const Color(0xFF16A34A),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  // 1. FILTER & CONTROLS HEADER CARD
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search + Sort Row
                        Row(
                          children: [
                            // Search TextField
                            Expanded(
                              child: Container(
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (val) =>
                                      controller.setSearchText(val),
                                  style: const TextStyle(fontSize: 13),
                                  decoration: InputDecoration(
                                    hintText: 'Search by name, email, phone...',
                                    hintStyle: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      size: 18,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    suffixIcon:
                                        _searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.clear,
                                              size: 16,
                                            ),
                                            onPressed: () {
                                              _searchController.clear();
                                              controller.setSearchText('');
                                            },
                                          )
                                        : null,
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Sort Dropdown
                            Container(
                              height: 42,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: controller.selectedSort,
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 18,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'Newest',
                                      child: Text('Newest'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Oldest',
                                      child: Text('Oldest'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'Subscription',
                                      child: Text('Subscription'),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null)
                                      controller.setSortOption(val);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Role Filters + View Mode Toggle Row
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                label: 'Owner ${controller.ownerCount}',
                                isSelected: controller.selectedRole == 'Owner',
                                onTap: () => controller.setRoleFilter(
                                  controller.selectedRole == 'Owner'
                                      ? 'All'
                                      : 'Owner',
                                ),
                              ),
                              const SizedBox(width: 6),
                              _buildFilterChip(
                                label: 'Team ${controller.teamCount}',
                                isSelected: controller.selectedRole == 'Team',
                                onTap: () => controller.setRoleFilter(
                                  controller.selectedRole == 'Team'
                                      ? 'All'
                                      : 'Team',
                                ),
                              ),
                              const SizedBox(width: 6),
                              _buildFilterChip(
                                label: 'All ${controller.totalCount}',
                                isSelected: controller.selectedRole == 'All',
                                onTap: () => controller.setRoleFilter('All'),
                              ),
                              const SizedBox(width: 6),
                              _buildStatBadge(
                                label: 'Active ${controller.activePercentage}',
                              ),

                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 2. USERS CONTENT AREA
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        child: controller.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF9333EA),
                                ),
                              )
                            : controller.error != null
                            ? _buildErrorView(context, controller)
                            : controller.filteredUsers.isEmpty
                            ? _buildEmptyView()
                            : controller.isGridView
                            ? _buildGridView(context, controller)
                            : _buildTableView(context, controller),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: AdminBottomNav(
              selectedIndex: 1,
              onTap: (index) {
                if (index == 0) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminDashboardScreen(),
                    ),
                  );
                } else if (index == 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminSalonsScreen(),
                    ),
                  );
                } else if (index == 3) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SubscriptionPaymentsScreen(),
                    ),
                  );
                } else if (index != 1) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Module opening soon...'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildWebStatCard(String title, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // Filter Chip Widget
  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF9333EA) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // Stat Badge Widget (Active %)
  Widget _buildStatBadge({required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }

  // Table View Component
  Widget _buildTableView(
    BuildContext context,
    AdminUsersController controller,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 100),
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - 32,
          ),
          child: DataTable(
            headingRowHeight: 46,
            dataRowMinHeight: 64,
            dataRowMaxHeight: 74,
            horizontalMargin: 20,
            columnSpacing: 28,
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
            columns: const [
              DataColumn(
                label: Text(
                  'USER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'CONTACT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'ROLE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'SUBSCRIPTION',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'STATUS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              DataColumn(
                label: Text(
                  'ACTIONS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
            rows: controller.filteredUsers.map((user) {
              return DataRow(
                cells: [
                  // USER
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildUserAvatar(user),
                        const SizedBox(width: 10),
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // CONTACT
                  DataCell(
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.email.isNotEmpty ? user.email : 'N/A',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                          ),
                        ),
                        if (user.phone.isNotEmpty)
                          Text(
                            user.phone,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // ROLE
                  DataCell(_buildRoleBadge(user.role)),

                  // SUBSCRIPTION
                  DataCell(
                    _buildSubscriptionBadge(user.subscription, role: user.role),
                  ),

                  // STATUS
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: user.isActive
                                ? const Color(0xFF10B981)
                                : Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          user.isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: user.isActive
                                ? const Color(0xFF10B981)
                                : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ACTIONS
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_shouldShowSubscriptionIcons(user.role)) ...[
                          _buildSmallIconButton(
                            icon: Icons.assignment_outlined,
                            color: const Color(0xFF16A34A),
                            bgColor: const Color(0xFFF0FDF4),
                            onTap: () => _showUserActionModal(
                              context,
                              user,
                              'Subscription History',
                            ),
                          ),
                          const SizedBox(width: 4),
                          _buildSmallIconButton(
                            icon: Icons.credit_card_outlined,
                            color: const Color(0xFF0284C7),
                            bgColor: const Color(0xFFF0F9FF),
                            onTap: () => _showUserActionModal(
                              context,
                              user,
                              'Payment History',
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        _buildSmallIconButton(
                          icon: Icons.settings_outlined,
                          color: const Color(0xFF9333EA),
                          bgColor: const Color(0xFFFAF5FF),
                          onTap: () => _showUserActionModal(
                            context,
                            user,
                            'User Controls',
                          ),
                        ),
                        const SizedBox(width: 4),
                        _buildSmallIconButton(
                          icon: Icons.check_outlined,
                          color: const Color(0xFF16A34A),
                          bgColor: const Color(0xFFF0FDF4),
                          onTap: () => controller.toggleUserStatus(user.id),
                        ),
                        const SizedBox(width: 4),
                        _buildSmallIconButton(
                          icon: Icons.edit_note_outlined,
                          color: const Color(0xFF2563EB),
                          bgColor: const Color(0xFFEFF6FF),
                          onTap: () =>
                              _showUserActionModal(context, user, 'Edit User'),
                        ),
                        const SizedBox(width: 4),
                        _buildSmallIconButton(
                          icon: Icons.delete_outline,
                          color: const Color(0xFFDC2626),
                          bgColor: const Color(0xFFFEF2F2),
                          onTap: () => _showUserActionModal(
                            context,
                            user,
                            'Delete User',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // Grid Card View Component (Matching Screenshot 1 exactly)
  Widget _buildGridView(BuildContext context, AdminUsersController controller) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 2 : 1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 220,
          ),
          itemCount: controller.filteredUsers.length,
          itemBuilder: (context, index) {
            final user = controller.filteredUsers[index];
            return _buildUserGridCard(context, controller, user);
          },
        );
      },
    );
  }

  // Card View Widget matching Screenshot 1 exactly
  Widget _buildUserGridCard(
    BuildContext context,
    AdminUsersController controller,
    AdminUserModel user,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Row: Avatar + Name & Role (Left) & Active Status (Right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserAvatar(user),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildRoleBadge(user.role),
                  ],
                ),
              ),
              // Status on top right matching Screenshot 1
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: user.isActive
                          ? const Color(0xFF10B981)
                          : Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    user.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: user.isActive
                          ? const Color(0xFF10B981)
                          : Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Contact Details: Email & Phone
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (user.email.isNotEmpty)
                Text(
                  user.email,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              if (user.phone.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  user.phone,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ],
          ),

          // Divider + Row of 6 Icon Buttons (Screenshot 1)
          Column(
            children: [
              const Divider(color: Color(0xFFF1F5F9), height: 1, thickness: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_shouldShowSubscriptionIcons(user.role)) ...[
                    // 1. Subscription History (Green Clipboard)
                    _buildSmallIconButton(
                      icon: Icons.assignment_outlined,
                      color: const Color(0xFF16A34A),
                      bgColor: const Color(0xFFF0FDF4),
                      onTap: () => _showUserActionModal(
                        context,
                        user,
                        'Subscription History',
                      ),
                    ),
                    const SizedBox(width: 6),
                    // 2. Payment History (Blue Credit Card)
                    _buildSmallIconButton(
                      icon: Icons.credit_card_outlined,
                      color: const Color(0xFF0284C7),
                      bgColor: const Color(0xFFF0F9FF),
                      onTap: () =>
                          _showUserActionModal(context, user, 'Payment History'),
                    ),
                    const SizedBox(width: 6),
                  ],
                  // 3. User Controls (Purple Gear)
                  _buildSmallIconButton(
                    icon: Icons.settings_outlined,
                    color: const Color(0xFF9333EA),
                    bgColor: const Color(0xFFFAF5FF),
                    onTap: () =>
                        _showUserActionModal(context, user, 'User Controls'),
                  ),
                  const SizedBox(width: 6),
                  // 4. Toggle Status (Green Checkmark)
                  _buildSmallIconButton(
                    icon: Icons.check_outlined,
                    color: const Color(0xFF16A34A),
                    bgColor: const Color(0xFFF0FDF4),
                    onTap: () => controller.toggleUserStatus(user.id),
                  ),
                  const SizedBox(width: 6),
                  // 5. Edit User (Blue Pencil)
                  _buildSmallIconButton(
                    icon: Icons.edit_note_outlined,
                    color: const Color(0xFF2563EB),
                    bgColor: const Color(0xFFEFF6FF),
                    onTap: () =>
                        _showUserActionModal(context, user, 'Edit User'),
                  ),
                  const SizedBox(width: 6),
                  // 6. Delete User (Red Trash)
                  _buildSmallIconButton(
                    icon: Icons.delete_outline,
                    color: const Color(0xFFDC2626),
                    bgColor: const Color(0xFFFEF2F2),
                    onTap: () =>
                        _showUserActionModal(context, user, 'Delete User'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _shouldShowSubscriptionIcons(String role) {
    final r = role.trim().toLowerCase();
    if (r == 'salesperson' ||
        r == 'company_agent' ||
        r == 'support_team' ||
        r.contains('sales') ||
        r.contains('agent') ||
        r.contains('support')) {
      return false;
    }
    return true;
  }

  // Small Icon Action Button Helper
  Widget _buildSmallIconButton({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  // User Avatar (Image or Initials)
  Widget _buildUserAvatar(AdminUserModel user) {
    if (user.avatar != null &&
        user.avatar!.isNotEmpty &&
        (user.avatar!.startsWith('http://') ||
            user.avatar!.startsWith('https://'))) {
      return CircleAvatar(
        radius: 18,
        backgroundImage: NetworkImage(user.avatar!),
        backgroundColor: const Color(0xFFF3E8FF),
      );
    }
    return _buildInitialsAvatar(user.name);
  }

  // Initials Avatar
  Widget _buildInitialsAvatar(String name) {
    final initials = name.trim().isNotEmpty
        ? name
              .trim()
              .split(' ')
              .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
              .take(2)
              .join()
        : '?';

    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: Color(0xFFF3E8FF),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF9333EA),
          ),
        ),
      ),
    );
  }

  // Role Badge
  Widget _buildRoleBadge(String role) {
    final cleanRole = role.trim().toLowerCase();
    Color bg = const Color(0xFFF1F5F9);
    Color fg = const Color(0xFF475569);

    if (cleanRole == 'owner') {
      bg = const Color(0xFFF3E8FF);
      fg = const Color(0xFF9333EA);
    } else if (cleanRole == 'staff') {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF16A34A);
    } else if (cleanRole == 'manager') {
      bg = const Color(0xFFE0F2FE);
      fg = const Color(0xFF0284C7);
    } else if (cleanRole.contains('agent') || cleanRole.contains('company')) {
      bg = const Color(0xFFE0F2FE);
      fg = const Color(0xFF0284C7);
    } else if (cleanRole.contains('support')) {
      bg = const Color(0xFFCCFBF1);
      fg = const Color(0xFF0D9488);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        role.isNotEmpty ? role : 'User',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }

  // Subscription Badge
  Widget _buildSubscriptionBadge(String? subscription, {String? role}) {
    final cleanRole = role?.trim().toLowerCase() ?? '';
    final isOwner = cleanRole == 'owner';

    if (!isOwner &&
        (subscription == null || subscription.isEmpty || subscription == '-')) {
      return Container(
        width: 28,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFE0F2FE),
          borderRadius: BorderRadius.circular(11),
        ),
        child: const Text(
          '-',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0284C7),
          ),
        ),
      );
    }

    final hasSub =
        subscription != null && subscription.isNotEmpty && subscription != '-';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Text(
        hasSub ? subscription : 'No Subscription',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2563EB),
        ),
      ),
    );
  }

  // Modal Router for User Actions
  void _showUserActionModal(
    BuildContext context,
    AdminUserModel user,
    String action,
  ) {
    final cleanAction = action.trim().toLowerCase();

    if (cleanAction.contains('subscription')) {
      _showSubscriptionHistoryModal(context, user);
    } else if (cleanAction.contains('payment')) {
      _showPaymentHistoryModal(context, user);
    } else if (cleanAction.contains('control')) {
      _showAdminControlsModal(context, user);
    } else if (cleanAction.contains('deactivate') ||
        cleanAction.contains('activate')) {
      _handleToggleUserStatus(context, user);
    } else if (cleanAction.contains('edit')) {
      _showEditUserModal(context, user);
    } else if (cleanAction.contains('delete')) {
      _showDeleteUserConfirmationDialog(context, user);
    }
  }

  // 1. Subscription History Modal
  void _showSubscriptionHistoryModal(
    BuildContext context,
    AdminUserModel user,
  ) {
    final controller = context.read<AdminUsersController>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<SubscriptionHistoryResponse>(
          future: controller.getSubscriptionHistory(user.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF9333EA)),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Unable to load subscription history.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }

            final res = snapshot.data;
            final subscriptions = res?.subscriptions ?? [];
            final summary = res?.summary;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long,
                      color: Color(0xFF10B981),
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Subscription History (${user.name})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(),
                if (summary != null)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryStat(
                          'Total Revenue',
                          '₹${summary.totalRevenue}',
                        ),
                        _buildSummaryStat(
                          'Discount',
                          '₹${summary.totalDiscount}',
                        ),
                        _buildSummaryStat(
                          'Total Profit',
                          '₹${summary.totalProfit}',
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: subscriptions.isEmpty
                      ? const Center(
                          child: Text(
                            'No subscription history records found',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : ListView.builder(
                          itemCount: subscriptions.length,
                          itemBuilder: (ctx, i) {
                            final sub = subscriptions[i];
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFDCFCE7),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.card_membership,
                                      color: Color(0xFF16A34A),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sub.plan,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${sub.startDate} to ${sub.endDate}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${sub.amount}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              sub.status.toLowerCase() ==
                                                  'active'
                                              ? const Color(0xFFDCFCE7)
                                              : const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          sub.status.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                sub.status.toLowerCase() ==
                                                    'active'
                                                ? const Color(0xFF16A34A)
                                                : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // 2. Payment History Modal
  void _showPaymentHistoryModal(BuildContext context, AdminUserModel user) {
    final controller = context.read<AdminUsersController>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<PaymentHistoryResponse>(
          future: controller.getPaymentHistory(user.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF9333EA)),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Unable to load payment history.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }

            final res = snapshot.data;
            final payments = res?.payments ?? [];
            final summary = res?.summary;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.credit_card,
                      color: Color(0xFF0284C7),
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Payment History (${user.name})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(),
                if (summary != null)
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBAE6FD)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryStat(
                          'Total Revenue',
                          '₹${summary.totalRevenue}',
                        ),
                        _buildSummaryStat(
                          'Discount',
                          '₹${summary.totalDiscount}',
                        ),
                        _buildSummaryStat(
                          'Total Profit',
                          '₹${summary.totalProfit}',
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: payments.isEmpty
                      ? const Center(
                          child: Text(
                            'No payment records found',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : ListView.builder(
                          itemCount: payments.length,
                          itemBuilder: (ctx, i) {
                            final pay = payments[i];
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFE0F2FE),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.payment,
                                      color: Color(0xFF0284C7),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          pay.plan,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          pay.paymentDate,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${pay.amount}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              pay.status.toLowerCase() ==
                                                  'completed'
                                              ? const Color(0xFFDCFCE7)
                                              : const Color(0xFFFFFBEB),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          pay.status.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                pay.status.toLowerCase() ==
                                                    'completed'
                                                ? const Color(0xFF16A34A)
                                                : const Color(0xFFD97706),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  // 3. Controls Modal
  void _showAdminControlsModal(BuildContext context, AdminUserModel user) {
    final controller = context.read<AdminUsersController>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _AdminControlsModalView(controller: controller, user: user);
      },
    );
  }

  // 4. Deactivate / Activate Action
  void _handleToggleUserStatus(
    BuildContext context,
    AdminUserModel user,
  ) async {
    final isDeactivating = user.isActive;
    final actionLabel = isDeactivating ? 'Deactivate' : 'Activate';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm $actionLabel'),
        content: Text(
          isDeactivating
              ? "Are you sure you want to deactivate '${user.name}'? They won't be able to log in until reactivated."
              : "Are you sure you want to activate '${user.name}'?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: isDeactivating ? Colors.orange : Colors.green,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (!context.mounted) return;
    final controller = context.read<AdminUsersController>();
    final newStatus = await controller.toggleUserStatus(user.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'User activated successfully'
                : 'User deactivated successfully',
          ),
          backgroundColor: newStatus ? Colors.green : Colors.orange,
        ),
      );
    }
  }

  // 5. Edit User Modal
  void _showEditUserModal(BuildContext context, AdminUserModel user) {
    final controller = context.read<AdminUsersController>();
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    final phoneCtrl = TextEditingController(text: user.phone);
    final passwordCtrl = TextEditingController();
    bool isActive = user.isActive;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        children: [
                          const Text('✏️', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          const Text(
                            'Edit User',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF172033),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xFF64748B),
                            ),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 1. Name Field
                      const Row(
                        children: [
                          Icon(
                            Icons.person,
                            size: 14,
                            color: Color(0xFF4F46E5),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Name',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1B4B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: TextField(
                          controller: nameCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Email Field
                      const Row(
                        children: [
                          Icon(Icons.email, size: 14, color: Color(0xFF4F46E5)),
                          SizedBox(width: 6),
                          Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1B4B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: TextField(
                          controller: emailCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 3. New Password (Optional) Field
                      const Row(
                        children: [
                          Icon(Icons.lock, size: 14, color: Color(0xFF4F46E5)),
                          SizedBox(width: 6),
                          Text(
                            'New Password (Optional)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1B4B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: TextField(
                          controller: passwordCtrl,
                          obscureText: true,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Leave empty to keep current password',
                            hintStyle: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF94A3B8),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 4. Phone Field
                      const Row(
                        children: [
                          Icon(Icons.phone, size: 14, color: Color(0xFF4F46E5)),
                          SizedBox(width: 6),
                          Text(
                            'Phone',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E1B4B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: TextField(
                          controller: phoneCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 5. Active Checkbox Tile
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F3FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: isActive,
                              activeColor: const Color(0xFF9333EA),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => isActive = val);
                                }
                              },
                            ),
                            const Text(
                              '✓ Active',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E1B4B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Bottom Action Buttons
                      Row(
                        children: [
                          // Cancel Button
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Update Button
                          Expanded(
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF9333EA),
                                    Color(0xFFA855F7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF9333EA,
                                    ).withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  final success = await controller.updateUser(
                                    userId: user.id,
                                    name: nameCtrl.text.trim(),
                                    email: emailCtrl.text.trim(),
                                    phone: phoneCtrl.text.trim(),
                                    password:
                                        passwordCtrl.text.trim().isNotEmpty
                                        ? passwordCtrl.text.trim()
                                        : null,
                                    isActive: isActive,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          success
                                              ? 'User updated successfully'
                                              : 'Failed to update user',
                                        ),
                                        backgroundColor: success
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    );
                                  }
                                },
                                child: const Text(
                                  '✓ Update',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 6. Delete Confirmation Dialog
  void _showDeleteUserConfirmationDialog(
    BuildContext context,
    AdminUserModel user,
  ) {
    final controller = context.read<AdminUsersController>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Confirm Delete'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete user "${user.name}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await controller.deleteUser(user.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'User deleted successfully'
                          : 'Failed to delete user',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Empty View
  Widget _buildEmptyView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 48, color: Color(0xFFCBD5E1)),
          SizedBox(height: 12),
          Text(
            'No users found',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try adjusting your search or role filters',
            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  // Error View
  Widget _buildErrorView(
    BuildContext context,
    AdminUsersController controller,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              controller.error ?? 'Failed to load users',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => controller.fetchUsers(),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9333EA),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminControlsModalView extends StatefulWidget {
  final AdminUsersController controller;
  final AdminUserModel user;

  const _AdminControlsModalView({required this.controller, required this.user});

  @override
  State<_AdminControlsModalView> createState() =>
      _AdminControlsModalViewState();
}

class _AdminControlsModalViewState extends State<_AdminControlsModalView> {
  AdminControlsModel? _controls;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadControls();
  }

  Future<void> _loadControls() async {
    try {
      final res = await widget.controller.getAdminControls(widget.user.id);
      if (mounted) {
        setState(() {
          _controls = res;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.settings, color: Color(0xFF9333EA), size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Admin Controls (${widget.user.name})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(30.0),
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF9333EA)),
                ),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(
                  child: Text(
                    'Failed to load controls: $_error',
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ),
              )
            else if (_controls != null) ...[
              SwitchListTile(
                title: const Text(
                  'AI Mentor',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: _controls!.aiMentor,
                activeColor: const Color(0xFF9333EA),
                onChanged: (val) => setState(
                  () => _controls = _controls!.copyWith(aiMentor: val),
                ),
              ),
              SwitchListTile(
                title: const Text(
                  'Calendar AI',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: _controls!.calendarAI,
                activeColor: const Color(0xFF9333EA),
                onChanged: (val) => setState(
                  () => _controls = _controls!.copyWith(calendarAI: val),
                ),
              ),
              SwitchListTile(
                title: const Text(
                  'Staff Management',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: _controls!.staffManagement,
                activeColor: const Color(0xFF9333EA),
                onChanged: (val) => setState(
                  () => _controls = _controls!.copyWith(staffManagement: val),
                ),
              ),
              SwitchListTile(
                title: const Text(
                  'Promotion',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: _controls!.promotion,
                activeColor: const Color(0xFF9333EA),
                onChanged: (val) => setState(
                  () => _controls = _controls!.copyWith(promotion: val),
                ),
              ),
              SwitchListTile(
                title: const Text(
                  'Can Create Invoice',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: _controls!.canCreateInvoice,
                activeColor: const Color(0xFF9333EA),
                onChanged: (val) => setState(
                  () => _controls = _controls!.copyWith(canCreateInvoice: val),
                ),
              ),
              SwitchListTile(
                title: const Text(
                  'Can View Invoice',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: _controls!.canViewInvoice,
                activeColor: const Color(0xFF9333EA),
                onChanged: (val) => setState(
                  () => _controls = _controls!.copyWith(canViewInvoice: val),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9333EA),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSaving
                      ? null
                      : () async {
                          setState(() => _isSaving = true);
                          final success = await widget.controller
                              .updateAdminControls(widget.user.id, _controls!);
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Admin controls saved successfully'
                                      : 'Failed to save admin controls',
                                ),
                                backgroundColor: success
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            );
                          }
                        },
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Save Controls',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
