import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/controller/client_controller.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/view/promote_message.dart';

class SelectCustomersBottomSheet extends StatefulWidget {
  const SelectCustomersBottomSheet({super.key});

  @override
  State<SelectCustomersBottomSheet> createState() =>
      _SelectCustomersBottomSheetState();
}

class _SelectCustomersBottomSheetState
    extends State<SelectCustomersBottomSheet> {
  final Set<String> _selectedIds = {};
  String _activeFilter = 'All';

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<ClientController>().loadClients();
    });
  }

  static const _filters = ['All', 'Vip', 'Regular', 'New', 'Inactive'];
  static const _purple = Color(0xFF752FED);
  static const _deepPurple = Color(0xFF9125BF);

  List<ClientModel> _getFiltered(List<ClientModel> all) {
    if (_activeFilter == 'All') return all;
    return all
        .where(
          (c) => c.displayStatus.toLowerCase() == _activeFilter.toLowerCase(),
        )
        .toList();
  }

  void _toggle(String id) => setState(() {
    _selectedIds.contains(id) ? _selectedIds.remove(id) : _selectedIds.add(id);
  });

  void _toggleAll(List<ClientModel> filtered) => setState(() {
    final allSelected = filtered.every((c) => _selectedIds.contains(c.id));
    for (final c in filtered) {
      allSelected ? _selectedIds.remove(c.id) : _selectedIds.add(c.id);
    }
  });

  Color _avatarColor(String name) {
    const colors = [
      Color(0xFFE53935),
      Color(0xFF8E24AA),
      Color(0xFF1E88E5),
      Color(0xFF43A047),
      Color(0xFFFB8C00),
      Color(0xFF00ACC1),
    ];
    return colors[name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    // ✅ FIX 1: DraggableScrollableSheet
    //    - Provides Material context so InkWell won't throw error
    //    - Handles height automatically without overflow
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollController) {
        return Consumer<ClientController>(
          builder: (context, controller, __) {
            final filtered = _getFiltered(controller.clients);
            final allSelected =
                filtered.isNotEmpty &&
                filtered.every((c) => _selectedIds.contains(c.id));

            // ✅ FIX 2: Material instead of Container
            //    InkWell requires a Material ancestor
            return Material(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: Column(
                // ✅ FIX 3: mainAxisSize.max — bounded height
                mainAxisSize: MainAxisSize.max,
                children: [
                  _buildDragHandle(),
                  _buildHeader(context),
                  _buildFilterRow(),
                  const Divider(height: 1),
                  _buildSelectAllRow(filtered, allSelected),
                  const Divider(height: 1),

                  // ✅ FIX 4: Expanded instead of Flexible
                  //    Takes remaining space in Column
                  Expanded(
                    child: controller.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(color: _purple),
                          )
                        : filtered.isEmpty
                        ? _buildEmpty()
                        : ListView.separated(
                            // ✅ FIX 5: Use DraggableScrollableSheet's
                            //    scrollController
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1, indent: 72),
                            itemBuilder: (_, i) =>
                                _buildClientTile(filtered[i]),
                          ),
                  ),

                  _buildContinueButton(filtered),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDragHandle() => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
  );

  Widget _buildHeader(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Color(0xFF25D366),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.message_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'Select Customers',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey[100],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildFilterRow() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((f) {
          final selected = _activeFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _activeFilter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(colors: [_purple, _deepPurple])
                      : null,
                  color: selected ? null : Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : Colors.grey[700],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ),
  );

  Widget _buildSelectAllRow(List<ClientModel> filtered, bool allSelected) =>
      InkWell(
        onTap: () => _toggleAll(filtered),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: allSelected ? _purple : Colors.grey[400]!,
                    width: 2,
                  ),
                  color: allSelected ? _purple : Colors.transparent,
                ),
                child: allSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
              const SizedBox(width: 12),
              Text(
                'Select All (${filtered.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _purple,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _selectedIds.isEmpty
                      ? Colors.grey[100]
                      : _purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_selectedIds.length} selected',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _selectedIds.isEmpty ? Colors.grey[500] : _purple,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildClientTile(ClientModel client) {
    final isSelected = _selectedIds.contains(client.id);
    return InkWell(
      onTap: () => _toggle(client.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _purple : Colors.grey[300]!,
                  width: 2,
                ),
                color: isSelected ? _purple : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: 12),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _avatarColor(client.name),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  client.initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    client.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    client.phone,
                    style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            _buildTypeBadge(client.displayStatus),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    Color bg;
    Color text;
    switch (type.toLowerCase()) {
      case 'vip':
        bg = const Color(0xFFFFF3E0);
        text = const Color(0xFFE65100);
        break;
      case 'regular':
        bg = const Color(0xFFE8F5E9);
        text = const Color(0xFF2E7D32);
        break;
      case 'inactive':
        bg = const Color(0xFFFFEBEE);
        text = const Color(0xFFC62828);
        break;
      default:
        bg = const Color(0xFFEDE7F6);
        text = _purple;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        type,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.people_outline_rounded, size: 48, color: Colors.grey[300]),
        const SizedBox(height: 12),
        Text(
          'No customers found',
          style: TextStyle(fontSize: 14, color: Colors.grey[400]),
        ),
      ],
    ),
  );

  Widget _buildContinueButton(List<ClientModel> filtered) {
    final count = _selectedIds.length;
    final isEnabled = count > 0;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isEnabled
              ? () {
                  final selected = filtered
                      .where((c) => _selectedIds.contains(c.id))
                      .toList();
                  Navigator.pop(context, selected);
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isEnabled ? _purple : Colors.grey[200],
            foregroundColor: isEnabled ? Colors.white : Colors.grey[400],
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: ElevatedButton(
            onPressed: isEnabled
                ? () {
                    final user = context.read<AuthController>().user;
                    if (user == null) return;
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canPromoteClient,
                      adminControl: AdminControls.promotion,
                      deniedMessage: 'You do not have permission to send promotional messages',
                      disabledMessage: 'Promotional features have been disabled',
                    );
                    if (!allowed) return;

                    final selected = filtered
                        .where((c) => _selectedIds.contains(c.id))
                        .toList();

                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PromoteMessageScreen(selectedClients: selected),
                      ),
                    );
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF752FED),
              disabledBackgroundColor: const Color(0xFF752FED),
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white70,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              isEnabled
                  ? 'Continue ($count selected)'
                  : 'Continue (0 selected)',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
