import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/staff_controller.dart';

class EmployeeManagementView extends StatefulWidget {
  const EmployeeManagementView({super.key});

  @override
  State<EmployeeManagementView> createState() => _EmployeeManagementViewState();
}

class _EmployeeManagementViewState extends State<EmployeeManagementView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffController>().fetchEmployees();
    });
  }

  void _showAddEditEmployeeSheet({Map<String, dynamic>? employee}) {
    final isEdit = employee != null;

    final nameCtrl = TextEditingController(text: employee?['name'] ?? '');
    final emailCtrl = TextEditingController(text: employee?['email'] ?? '');
    final passwordCtrl = TextEditingController(text: '');
    final phoneCtrl = TextEditingController(text: employee?['phone'] ?? '');

    String selectedRole = (employee?['role'] ?? 'staff').toString().toLowerCase() == 'manager' ? 'Manager' : 'Staff';
    String selectedStaffType = 'Beautician';
    if (employee?['staffType'] != null) {
      final st = employee!['staffType'].toString().toLowerCase();
      if (st.contains('makeup')) {
        selectedStaffType = 'Makeup Artist';
      } else if (st.contains('junior')) {
        selectedStaffType = 'Junior Staff';
      } else {
        selectedStaffType = 'Beautician';
      }
    }
    String selectedDob = employee?['dateOfBirth'] != null
        ? employee!['dateOfBirth'].toString().split('T')[0]
        : '';

    // Permissions Map (Matching Screenshot Categories)
    final Map<String, dynamic> empPerms = employee?['permissions'] ?? {};
    final Map<String, bool> permissions = {
      'canViewBookings': empPerms['canViewBookings'] ?? true,
      'canViewBookingRequests': empPerms['canViewBookingRequests'] ?? true,
      'canAddClient': empPerms['canAddClient'] ?? false,
      'canEditClient': empPerms['canEditClient'] ?? false,
      'canBillClient': empPerms['canBillClient'] ?? false,
      'canDeleteClient': empPerms['canDeleteClient'] ?? false,
      'canPromoteClient': empPerms['canPromoteClient'] ?? false,
      'canUseCalendarAI': empPerms['canUseCalendarAI'] ?? false,
      'canUseAIMentor': empPerms['canUseAIMentor'] ?? false,
      'canAccessCalendar': empPerms['canAccessCalendar'] ?? false,
      'canManageEmployees': empPerms['canManageEmployees'] ?? false,
      'canEditProfile': empPerms['canEditProfile'] ?? false,
      'canEditContactNumber': empPerms['canEditContactNumber'] ?? false,
      'canEditProfilePhoto': empPerms['canEditProfilePhoto'] ?? false,
      'canManageReviews': empPerms['canManageReviews'] ?? false,
      'canEditPortfolio': empPerms['canEditPortfolio'] ?? false,
      'canDeletePortfolio': empPerms['canDeletePortfolio'] ?? false,
      'canViewMonthlyRevenue': empPerms['canViewMonthlyRevenue'] ?? false,
      'canAddService': empPerms['canAddService'] ?? false,
      'canDeleteService': empPerms['canDeleteService'] ?? false,
      'canManageShop': empPerms['canManageShop'] ?? false,
      'canAccessShop': empPerms['canAccessShop'] ?? false,
    };

    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (sheetContext, setModalState) {
          return Container(
            height: MediaQuery.of(sheetContext).size.height * 0.88,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // --- STICKY SHEET HEADER ---
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Color.fromRGBO(243, 244, 246, 1),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(243, 232, 255, 1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isEdit ? Icons.edit_note : Icons.person_add_alt_1,
                              color: const Color.fromRGBO(168, 85, 247, 1),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isEdit ? 'Edit Employee' : 'Add Employee',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color.fromRGBO(31, 41, 55, 1),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close, color: Color.fromRGBO(75, 85, 99, 1)),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(243, 244, 246, 1),
                        ),
                      ),
                    ],
                  ),
                ),

                // --- FORM BODY (Scrollable) ---
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Full Name *'),
                        _buildTextField(nameCtrl, 'Enter full name'),
                        const SizedBox(height: 14),

                        _buildLabel('Email *'),
                        _buildTextField(emailCtrl, 'Enter email address', keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 14),

                        if (!isEdit) ...[
                          _buildLabel('Password *'),
                          _buildTextField(passwordCtrl, 'Enter password (min 6 characters)', isObscure: true),
                          const SizedBox(height: 14),
                        ],

                        _buildLabel('Phone Number *'),
                        _buildTextField(phoneCtrl, 'Enter phone number', keyboardType: TextInputType.phone),
                        const SizedBox(height: 14),

                        // --- ROLE SELECTION ---
                        _buildLabel('Role *'),
                        Row(
                          children: [
                            _buildSegmentButton('Manager', selectedRole == 'Manager', () {
                              setModalState(() => selectedRole = 'Manager');
                            }),
                            const SizedBox(width: 8),
                            _buildSegmentButton('Staff', selectedRole == 'Staff', () {
                              setModalState(() => selectedRole = 'Staff');
                            }),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // --- STAFF TYPE SELECTION (Only shown if Staff role) ---
                        if (selectedRole == 'Staff') ...[
                          _buildLabel('Staff Type *'),
                          Column(
                            children: [
                              _buildFullWidthSegmentButton('Beautician', selectedStaffType == 'Beautician', () {
                                setModalState(() => selectedStaffType = 'Beautician');
                              }),
                              const SizedBox(height: 6),
                              _buildFullWidthSegmentButton('Makeup Artist', selectedStaffType == 'Makeup Artist', () {
                                setModalState(() => selectedStaffType = 'Makeup Artist');
                              }),
                              const SizedBox(height: 6),
                              _buildFullWidthSegmentButton('Junior Staff', selectedStaffType == 'Junior Staff', () {
                                setModalState(() => selectedStaffType = 'Junior Staff');
                              }),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],

                        // --- DATE OF BIRTH ---
                        _buildLabel('Date of Birth'),
                        InkWell(
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: sheetContext,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(1950),
                              lastDate: DateTime.now(),
                            );
                            if (pickedDate != null) {
                              setModalState(() {
                                selectedDob = "${pickedDate.toLocal()}".split(' ')[0];
                              });
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(249, 250, 251, 1),
                              border: Border.all(color: const Color.fromRGBO(229, 231, 235, 1)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              selectedDob.isEmpty ? 'Select Date of Birth' : selectedDob,
                              style: TextStyle(
                                color: selectedDob.isEmpty
                                    ? const Color.fromRGBO(156, 163, 175, 1)
                                    : const Color.fromRGBO(31, 41, 55, 1),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // --- PERMISSIONS SECTION (Categorized Box matching Screenshot) ---
                        const Text(
                          'Permissions',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color.fromRGBO(55, 65, 81, 1)),
                        ),
                        const SizedBox(height: 8),
                        _buildPermissionsBox(permissions, setModalState),
                        const SizedBox(height: 16),

                        // --- ACTION BUTTONS ---
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color.fromRGBO(243, 244, 246, 1),
                                  foregroundColor: const Color.fromRGBO(55, 65, 81, 1),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                onPressed: () => Navigator.pop(sheetContext),
                                child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color.fromRGBO(168, 85, 247, 1), Color.fromRGBO(99, 102, 241, 1)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: isSubmitting
                                      ? null
                                      : () async {
                                          if (nameCtrl.text.trim().isEmpty ||
                                              emailCtrl.text.trim().isEmpty ||
                                              phoneCtrl.text.trim().isEmpty ||
                                              (!isEdit && passwordCtrl.text.trim().isEmpty)) {
                                            ScaffoldMessenger.of(sheetContext).showSnackBar(
                                              const SnackBar(content: Text('Please fill in all required fields')),
                                            );
                                            return;
                                          }

                                          setModalState(() => isSubmitting = true);

                                          final Map<String, dynamic> body = {
                                            'name': nameCtrl.text.trim(),
                                            'email': emailCtrl.text.trim(),
                                            'phone': phoneCtrl.text.trim(),
                                            'role': selectedRole.toLowerCase(),
                                            if (selectedRole.toLowerCase() == 'staff')
                                              'staffType': selectedStaffType.trim().toLowerCase().replaceAll(' ', '_').replaceAll('-', '_'),
                                            if (selectedDob.isNotEmpty)
                                              'dateOfBirth': DateTime.tryParse(selectedDob)?.toIso8601String() ?? selectedDob,
                                            'permissions': permissions,
                                          };

                                          final staffCtrl = context.read<StaffController>();
                                          bool success = false;

                                          if (!isEdit) {
                                            body['password'] = passwordCtrl.text.trim();
                                            success = await staffCtrl.addEmployee(body);
                                          } else {
                                            final empId = employee['_id']?.toString() ?? employee['id']?.toString() ?? '';
                                            success = await staffCtrl.updateEmployee(empId, body);
                                          }

                                          if (sheetContext.mounted) {
                                            if (success) {
                                              Navigator.pop(sheetContext);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(isEdit ? 'Employee updated successfully!' : 'Employee added successfully!'),
                                                  backgroundColor: Colors.green,
                                                ),
                                              );
                                            } else {
                                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                                SnackBar(
                                                  content: Text(staffCtrl.error ?? 'Operation failed'),
                                                  backgroundColor: Colors.redAccent,
                                                ),
                                              );
                                            }
                                          }

                                          setModalState(() => isSubmitting = false);
                                        },
                                  child: isSubmitting
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                        )
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.check, size: 16),
                                            const SizedBox(width: 4),
                                            Text(
                                              isEdit ? 'Save Changes' : 'Add Employee',
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ],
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
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteEmployee(Map<String, dynamic> emp) async {
    final empId = emp['_id']?.toString() ?? '';
    final empName = emp['name'] ?? 'Employee';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Are you sure you want to delete "$empName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && empId.isNotEmpty) {
      final success = await context.read<StaffController>().deleteEmployee(empId);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Employee deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          final err = context.read<StaffController>().error ?? 'Failed to delete';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(err),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(164, 103, 220, 1),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: _HeaderCard(onAddPressed: () => _showAddEditEmployeeSheet()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Consumer<StaffController>(
                builder: (context, staffCtrl, _) {
                  if (staffCtrl.isLoading) {
                    return const Center(child: CircularProgressIndicator(color: Colors.white));
                  }

                  if (staffCtrl.employees.isEmpty) {
                    return _EmptyState(onAddFirstPressed: () => _showAddEditEmployeeSheet());
                  }

                  return RefreshIndicator(
                    onRefresh: () => staffCtrl.fetchEmployees(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 40),
                      itemCount: staffCtrl.employees.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, index) {
                        final emp = staffCtrl.employees[index];
                        return _StaffCard(
                          employee: emp,
                          onEdit: () => _showAddEditEmployeeSheet(employee: emp),
                          onDelete: () => _deleteEmployee(emp),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper UI Builders ---
  Widget _buildPermissionsBox(Map<String, bool> permissions, StateSetter setModalState) {
    final Map<String, List<Map<String, String>>> categories = {
      'Booking': [
        {'key': 'canViewBookings', 'label': 'View Bookings'},
        {'key': 'canViewBookingRequests', 'label': 'View Booking Requests'},
      ],
      'Client Management': [
        {'key': 'canAddClient', 'label': 'Add Client'},
        {'key': 'canEditClient', 'label': 'Edit Client'},
        {'key': 'canBillClient', 'label': 'Bill Client'},
        {'key': 'canDeleteClient', 'label': 'Delete Client'},
        {'key': 'canPromoteClient', 'label': 'Promote Client'},
      ],
      'AI Features': [
        {'key': 'canUseCalendarAI', 'label': 'Calendar AI'},
        {'key': 'canUseAIMentor', 'label': 'AI Mentor'},
      ],
      'Profile': [
        {'key': 'canEditProfile', 'label': 'Edit Profile'},
        {'key': 'canEditContactNumber', 'label': 'Edit Contact Number'},
        {'key': 'canEditProfilePhoto', 'label': 'Edit Profile Photo'},
      ],
      'Reviews & Portfolio': [
        {'key': 'canManageReviews', 'label': 'Manage Reviews'},
        {'key': 'canEditPortfolio', 'label': 'Edit Portfolio'},
        {'key': 'canDeletePortfolio', 'label': 'Delete Portfolio'},
      ],
      'Revenue & Services': [
        {'key': 'canViewMonthlyRevenue', 'label': 'View Monthly Revenue'},
        {'key': 'canAddService', 'label': 'Add Service'},
        {'key': 'canDeleteService', 'label': 'Delete Service'},
        {'key': 'canAccessShop', 'label': 'Access Shop'},
      ],
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(249, 250, 251, 1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color.fromRGBO(243, 244, 246, 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: categories.entries.map((entry) {
          final catTitle = entry.key;
          final items = entry.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(
                  catTitle,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color.fromRGBO(107, 114, 128, 1),
                  ),
                ),
              ),
              ...items.map((item) {
                final key = item['key']!;
                final label = item['label']!;
                final isChecked = permissions[key] ?? false;

                return InkWell(
                  onTap: () {
                    setModalState(() {
                      permissions[key] = !isChecked;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: isChecked,
                            activeColor: const Color(0xFF3B82F6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (val) {
                              setModalState(() {
                                permissions[key] = val ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color.fromRGBO(55, 65, 81, 1),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color.fromRGBO(55, 65, 81, 1)),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    bool isObscure = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color.fromRGBO(156, 163, 175, 1), fontSize: 14),
        fillColor: const Color.fromRGBO(249, 250, 251, 1),
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color.fromRGBO(229, 231, 235, 1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color.fromRGBO(168, 85, 247, 1), width: 2),
        ),
      ),
    );
  }

  Widget _buildSegmentButton(String title, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color.fromRGBO(168, 85, 247, 1) : const Color.fromRGBO(243, 244, 246, 1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color.fromRGBO(75, 85, 99, 1),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFullWidthSegmentButton(String title, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color.fromRGBO(168, 85, 247, 1) : const Color.fromRGBO(243, 244, 246, 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color.fromRGBO(75, 85, 99, 1),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// ---------------- STAFF CARD WIDGET ----------------
class _StaffCard extends StatelessWidget {
  final Map<String, dynamic> employee;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _StaffCard({
    required this.employee,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String name = employee['name'] ?? 'Unnamed Employee';
    final String email = employee['email'] ?? '';
    final String phone = employee['phone'] ?? '';
    final String role = (employee['role'] ?? 'staff').toString();
    final String staffType = employee['staffType'] ?? '';
    final bool isActive = employee['isActive'] ?? true;

    final bool isManager = role.toLowerCase() == 'manager';
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'E';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Avatar + Name + Role Badge + Edit/Delete Action Icons
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF9B3FD4),
                child: Text(
                  initial,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Role Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isManager ? Colors.amber.shade100 : Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isManager ? Colors.amber.shade400 : Colors.purple.shade200,
                            ),
                          ),
                          child: Text(
                            isManager ? 'MANAGER' : (staffType.isNotEmpty ? staffType.toUpperCase() : 'STAFF'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isManager ? Colors.amber.shade900 : Colors.purple.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 11,
                            color: isActive ? Colors.green.shade700 : Colors.red.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action Buttons: Blue Pencil (Edit) & Red Trash (Delete)
              Row(
                children: [
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20),
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(6),
                    tooltip: 'Edit Employee',
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(6),
                    tooltip: 'Delete Employee',
                  ),
                ],
              ),
            ],
          ),

          const Divider(height: 18),

          // Row 2: Email + Phone details
          Row(
            children: [
              if (email.isNotEmpty)
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.email_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          email,
                          style: const TextStyle(fontSize: 12, color: Colors.black87),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              if (phone.isNotEmpty) ...[
                if (email.isNotEmpty) const SizedBox(width: 8),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      phone,
                      style: const TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------- HEADER CARD ----------------
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.onAddPressed});
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.fromRGBO(117, 47, 237, 1), Color.fromRGBO(145, 37, 191, 1)],
        ),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Material(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.maybePop(context),
                    child: const SizedBox(width: 32, height: 32, child: Icon(Icons.chevron_left, size: 20, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Employee Management',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onAddPressed,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 16, color: Colors.white),
                    SizedBox(width: 4),
                    Text('Add Employee', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- EMPTY STATE ----------------
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAddFirstPressed});
  final VoidCallback onAddFirstPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 48, color: Colors.white.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text('No Employees Yet', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Start building your team by adding employees', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color.fromRGBO(117, 47, 237, 1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: onAddFirstPressed,
            child: const Text('Add First Employee', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}