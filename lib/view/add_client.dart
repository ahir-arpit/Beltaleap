import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../controller/client_controller.dart';
import '../model/client_model.dart';
import '../services/api_services.dart';
import '../utils/app_colours.dart';

class AddClientScreen extends StatefulWidget {
  final ClientModel? client;
  const AddClientScreen({super.key, this.client});

  @override
  State<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends State<AddClientScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _customerType = 'new';
  String _skinType = '';
  String _hairType = '';
  String _referredBy = '';
  String _assignedTo = '';
  DateTime? _birthday;
  DateTime? _anniversary;
  bool _isLoading = false;

  List<Map<String, String>> _staffList = [];

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<ClientController>().loadClients();
      try {
        final emps = await ApiService.fetchEmployees();
        if (mounted) {
          setState(() {
            _staffList = emps
                .map((e) {
                  final map = Map<String, dynamic>.from(e as Map);
                  final id = map['_id']?.toString() ?? map['id']?.toString() ?? '';
                  final rawName = map['name']?.toString() ?? map['fullName']?.toString() ?? 'Staff';

                  String role = '';
                  final staffType = map['staffType']?.toString().trim();
                  final roleName = map['roleName']?.toString().trim();
                  final position = map['position']?.toString().trim();
                  final designation = map['designation']?.toString().trim();
                  final roleField = map['role']?.toString().trim();

                  if (staffType != null && staffType.isNotEmpty && staffType.toLowerCase() != 'null') {
                    role = staffType;
                  } else if (roleName != null && roleName.isNotEmpty && roleName.toLowerCase() != 'null') {
                    role = roleName;
                  } else if (position != null && position.isNotEmpty && position.toLowerCase() != 'null') {
                    role = position;
                  } else if (designation != null && designation.isNotEmpty && designation.toLowerCase() != 'null') {
                    role = designation;
                  } else if (roleField != null && roleField.isNotEmpty && roleField.toLowerCase() != 'null') {
                    role = roleField;
                  }

                  final displayName = role.isNotEmpty ? '$rawName ($role)' : rawName;
                  return {
                    'id': id,
                    'name': displayName,
                  };
                })
                .where((e) => e['id']!.isNotEmpty)
                .toList();
          });
        }
      } catch (_) {}
    });

    if (widget.client != null) {
      final c = widget.client!;
      _nameCtrl.text = c.name;
      _phoneCtrl.text = c.phone;
      _emailCtrl.text = c.email;
      _notesCtrl.text = c.notes;
      _customerType =
          c.customerType.isNotEmpty ? c.customerType.toLowerCase() : 'new';
      _skinType = _matchOption(c.skinType, [
        '',
        'Normal',
        'Dry',
        'Oily',
        'Combination',
        'Sensitive'
      ]);
      _hairType = _matchOption(
          c.hairType, ['', 'Straight', 'Wavy', 'Curly', 'Coily']);
      _referredBy = c.referredBy ?? '';
      _assignedTo = c.assignedTo ?? '';
      _birthday = c.birthday;
      _anniversary = c.anniversary;
    }
  }

  String _matchOption(String val, List<String> options) {
    if (val.trim().isEmpty) return '';
    for (final opt in options) {
      if (opt.toLowerCase() == val.trim().toLowerCase()) return opt;
    }
    return '';
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isBirthday) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.purple500,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isBirthday) {
          _birthday = picked;
        } else {
          _anniversary = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      if (widget.client != null) {
        await context.read<ClientController>().updateClient(
              id: widget.client!.id,
              name: _nameCtrl.text.trim(),
              phone: _phoneCtrl.text.trim(),
              email: _emailCtrl.text.trim(),
              customerType: _customerType,
              skinType: _skinType,
              hairType: _hairType,
              referredBy: _referredBy,
              assignedTo: _assignedTo,
              birthday: _birthday,
              anniversary: _anniversary,
              notes: _notesCtrl.text.trim(),
            );
      } else {
        await context.read<ClientController>().addClient(
              name: _nameCtrl.text.trim(),
              phone: _phoneCtrl.text.trim(),
              email: _emailCtrl.text.trim(),
              customerType: _customerType,
              skinType: _skinType,
              hairType: _hairType,
              referredBy: _referredBy,
              assignedTo: _assignedTo,
              birthday: _birthday,
              anniversary: _anniversary,
              notes: _notesCtrl.text.trim(),
            );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.client != null
                  ? 'Client updated successfully'
                  : 'Client added successfully',
            ),
            backgroundColor: const Color(0xFF16A34A),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save client: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────
            SliverToBoxAdapter(child: _buildHeader()),

            // ── Form ────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _sectionLabel('Basic Info'),
                        const SizedBox(height: 12),
                        _buildField(
                          controller: _nameCtrl,
                          label: 'Name *',
                          hint: 'Enter client name',
                          icon: Icons.person_outline_rounded,
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Name required' : null,
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          controller: _phoneCtrl,
                          label: 'Phone *',
                          hint: '+91 98765 43210',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Phone required' : null,
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          controller: _emailCtrl,
                          label: 'Email',
                          hint: 'email@example.com',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 24),
                        _sectionLabel('Customer Type'),
                        const SizedBox(height: 12),
                        _buildTypeSelector(),
                        const SizedBox(height: 16),
                        _buildAssignToDropdown(),
                        const SizedBox(height: 24),
                        _sectionLabel('Personal Details'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateField(
                                label: 'Birthday',
                                icon: Icons.cake_outlined,
                                date: _birthday,
                                onTap: () => _pickDate(true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDateField(
                                label: 'Anniversary',
                                icon: Icons.favorite_outline_rounded,
                                date: _anniversary,
                                onTap: () => _pickDate(false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdown(
                                label: 'Skin Type',
                                icon: Icons.face_outlined,
                                value: _skinType,
                                items: const [
                                  '',
                                  'Normal',
                                  'Dry',
                                  'Oily',
                                  'Combination',
                                  'Sensitive'
                                ],
                                onChanged: (v) => setState(() => _skinType = v ?? ''),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDropdown(
                                label: 'Hair Type',
                                icon: Icons.waves_rounded,
                                value: _hairType,
                                items: const [
                                  '',
                                  'Straight',
                                  'Wavy',
                                  'Curly',
                                  'Coily'
                                ],
                                onChanged: (v) => setState(() => _hairType = v ?? ''),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _sectionLabel('Referral'),
                        const SizedBox(height: 12),
                        _buildReferredByDropdown(),
                        const SizedBox(height: 24),
                        _sectionLabel('Notes'),
                        const SizedBox(height: 12),
                        _buildField(
                          controller: _notesCtrl,
                          label: 'Notes',
                          hint: 'Add any special notes about the client...',
                          icon: Icons.notes_rounded,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 28),
                        _buildActionButtons(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.client != null ? 'Edit Client' : 'Add New Client',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.client != null
                        ? 'Update client details'
                        : 'Fill in client details',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section Label ───────────────────────────────────────────
  Widget _sectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.playfairDisplay(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ── Text Field ──────────────────────────────────────────────
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13),
            prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.6), size: 20),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
          ),
        ),
      ],
    );
  }

  // ── Customer Type Selector ──────────────────────────────────
  Widget _buildTypeSelector() {
    final types = [
      {'value': 'new', 'label': 'New', 'icon': Icons.fiber_new_rounded},
      {'value': 'regular', 'label': 'Regular', 'icon': Icons.repeat_rounded},
      {'value': 'vip', 'label': 'VIP', 'icon': Icons.star_rounded},
      {'value': 'inactive', 'label': 'Inactive', 'icon': Icons.pause_circle_outline_rounded},
    ];

    return Row(
      children: types.map((t) {
        final selected = _customerType == t['value'];
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _customerType = t['value'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? Colors.white : Colors.white.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    t['icon'] as IconData,
                    color: selected ? AppColors.purple500 : Colors.white.withOpacity(0.7),
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t['label'] as String,
                    style: TextStyle(
                      color: selected ? AppColors.purple500 : Colors.white.withOpacity(0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Assign To Dropdown ──────────────────────────────────────
  Widget _buildAssignToDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assign To',
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _assignedTo.isEmpty ? null : _assignedTo,
          dropdownColor: const Color(0xFF5B21B6),
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              color: Colors.white.withOpacity(0.6)),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.assignment_ind_outlined,
                color: Colors.white.withOpacity(0.6), size: 18),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white, width: 1.5),
            ),
          ),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Unassigned', style: TextStyle(color: Colors.white70)),
            ),
            ..._staffList.map((staff) {
              return DropdownMenuItem<String>(
                value: staff['id'],
                child: Text(
                  staff['name'] ?? '',
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }),
          ],
          onChanged: (val) {
            setState(() {
              _assignedTo = val ?? '';
            });
          },
        ),
      ],
    );
  }

  // ── Referred By Dropdown ───────────────────────────────────
  Widget _buildReferredByDropdown() {
    final clientCtrl = context.watch<ClientController>();
    final allClients = clientCtrl.clients
        .where((c) => widget.client == null || c.id != widget.client!.id)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Referred By',
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _referredBy.isEmpty ? null : _referredBy,
          dropdownColor: const Color(0xFF5B21B6),
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              color: Colors.white.withOpacity(0.6)),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.people_outline_rounded,
                color: Colors.white.withOpacity(0.6), size: 18),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white, width: 1.5),
            ),
          ),
          items: [
            const DropdownMenuItem<String>(
              value: null,
              child: Text('Not referred', style: TextStyle(color: Colors.white70)),
            ),
            ...allClients.map((c) {
              final refCode = c.referralCode.trim();
              final hasRefCode = refCode.isNotEmpty && refCode.toLowerCase() != 'null';
              final label = hasRefCode ? '${c.name} ($refCode)' : c.name;
              return DropdownMenuItem<String>(
                value: c.id,
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }),
          ],
          onChanged: (val) {
            setState(() {
              _referredBy = val ?? '';
            });
          },
        ),
      ],
    );
  }

  // ── Date Field ──────────────────────────────────────────────
  Widget _buildDateField({
    required String label,
    required IconData icon,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    final display = date != null
        ? '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}'
        : 'dd-mm-yyyy';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white.withOpacity(0.6), size: 18),
                const SizedBox(width: 8),
                Text(
                  display,
                  style: TextStyle(
                    color: date != null ? Colors.white : Colors.white.withOpacity(0.4),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Dropdown ────────────────────────────────────────────────
  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          dropdownColor: const Color(0xFF5B21B6),
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              color: Colors.white.withOpacity(0.6)),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.6), size: 18),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white, width: 1.5),
            ),
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item.isEmpty ? 'Select' : item,
                style: TextStyle(
                  color: item.isEmpty
                      ? Colors.white.withOpacity(0.4)
                      : Colors.white,
                  fontSize: 13,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  // ── Action Buttons (Cancel & Submit) ────────────────────────
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: _isLoading ? null : () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withOpacity(0.3)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Cancel',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.purple500,
                disabledBackgroundColor: Colors.white.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.purple500,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            color: AppColors.purple500, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          widget.client != null ? 'Update Client' : 'Add Client',
                          style: GoogleFonts.montserrat(
                            color: AppColors.purple500,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}