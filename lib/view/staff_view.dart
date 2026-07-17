import 'package:flutter/material.dart';

class EmployeeManagementView extends StatefulWidget {
  const EmployeeManagementView({super.key});

  @override
  State<EmployeeManagementView> createState() => _EmployeeManagementViewState();
}

class _EmployeeManagementViewState extends State<EmployeeManagementView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController(text: 'phutanemukteshwar@gmail.com');
  final _passwordController = TextEditingController(text: 'np@124');
  final _phoneController = TextEditingController();
  
  String _selectedRole = 'Staff'; 
  String _selectedStaffType = 'Beautician'; 
  String _selectedDateOfBirth = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showAddEmployeeSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // --- STICKY SHEET HEADER ---
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        // rgb(243, 244, 246)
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
                              // rgb(243, 232, 255)
                              color: Color.fromRGBO(243, 232, 255, 1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            // rgb(168, 85, 247)
                            child: const Icon(Icons.person_add_alt_1, color: Color.fromRGBO(168, 85, 247, 1), size: 20),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Add Employee',
                            // rgb(31, 41, 55)
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color.fromRGBO(31, 41, 55, 1)),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        // rgb(75, 85, 99)
                        icon: const Icon(Icons.close, color: Color.fromRGBO(75, 85, 99, 1)),
                        // rgb(243, 244, 246)
                        style: IconButton.styleFrom(backgroundColor: Color.fromRGBO(243, 244, 246, 1)),
                      ),
                    ],
                  ),
                ),

                // --- FORM BODY (Scrollable) ---
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Full Name *'),
                        _buildTextField(_nameController, 'Enter full name'),
                        const SizedBox(height: 16),

                        _buildLabel('Email *'),
                        _buildTextField(_emailController, 'Enter email address', keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 16),

                        _buildLabel('Password *'),
                        _buildTextField(_passwordController, 'Enter password (min 6 characters)', isObscure: true),
                        const SizedBox(height: 16),

                        _buildLabel('Phone Number *'),
                        _buildTextField(_phoneController, 'Enter phone number', keyboardType: TextInputType.phone),
                        const SizedBox(height: 16),

                        // --- ROLE SELECTION ---
                        _buildLabel('Role *'),
                        Row(
                          children: [
                            _buildSegmentButton('Manager', _selectedRole == 'Manager', () {
                              setModalState(() => _selectedRole = 'Manager');
                            }),
                            const SizedBox(width: 8),
                            _buildSegmentButton('Staff', _selectedRole == 'Staff', () {
                              setModalState(() => _selectedRole = 'Staff');
                            }),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // --- STAFF TYPE SELECTION ---
                        _buildLabel('Staff Type *'),
                        Column(
                          children: [
                            _buildFullWidthSegmentButton('Beautician', _selectedStaffType == 'Beautician', () {
                              setModalState(() => _selectedStaffType = 'Beautician');
                            }),
                            const SizedBox(height: 8),
                            _buildFullWidthSegmentButton('Makeup Artist', _selectedStaffType == 'Makeup Artist', () {
                              setModalState(() => _selectedStaffType = 'Makeup Artist');
                            }),
                            const SizedBox(height: 8),
                            _buildFullWidthSegmentButton('Junior Staff', _selectedStaffType == 'Junior Staff', () {
                              setModalState(() => _selectedStaffType = 'Junior Staff');
                            }),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // --- DATE OF BIRTH ---
                        _buildLabel('Date of Birth'),
                        InkWell(
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(1950),
                              lastDate: DateTime.now(),
                            );
                            if (pickedDate != null) {
                              setModalState(() {
                                _selectedDateOfBirth = "${pickedDate.toLocal()}".split(' ')[0];
                              });
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            decoration: BoxDecoration(
                              // rgb(249, 250, 251)
                              color: const Color.fromRGBO(249, 250, 251, 1),
                              // rgb(229, 231, 235)
                              border: Border.all(color: const Color.fromRGBO(229, 231, 235, 1)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _selectedDateOfBirth.isEmpty ? 'Select Date of Birth' : _selectedDateOfBirth,
                              // Empty: rgb(156, 163, 175) | Selected: rgb(31, 41, 55)
                              style: TextStyle(color: _selectedDateOfBirth.isEmpty ? const Color.fromRGBO(156, 163, 175, 1) : const Color.fromRGBO(31, 41, 55, 1)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // --- ACTION BUTTONS ---
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  // rgb(243, 244, 246)
                                  backgroundColor: const Color.fromRGBO(243, 244, 246, 1),
                                  // rgb(55, 65, 81)
                                  foregroundColor: const Color.fromRGBO(55, 65, 81, 1),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  // Gradient: rgb(168, 85, 247) to rgb(99, 102, 241)
                                  gradient: const LinearGradient(colors: [Color.fromRGBO(168, 85, 247, 1), Color.fromRGBO(99, 102, 241, 1)]),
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
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check, size: 16),
                                      SizedBox(width: 4),
                                      Text('Add Employee', style: TextStyle(fontWeight: FontWeight.bold)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // rgb(164, 103, 220)
      backgroundColor: const Color.fromRGBO(164, 103, 220, 1),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 40),
          child: Column(
            children: [
              _HeaderCard(onAddPressed: _showAddEmployeeSheet),
              const SizedBox(height: 12),
              _EmptyState(onAddFirstPressed: _showAddEmployeeSheet),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper UI Builders ---
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      // rgb(55, 65, 81)
      child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color.fromRGBO(55, 65, 81, 1))),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {bool isObscure = false, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        // rgb(156, 163, 175)
        hintStyle: const TextStyle(color: Color.fromRGBO(156, 163, 175, 1), fontSize: 14),
        // rgb(249, 250, 251)
        fillColor: const Color.fromRGBO(249, 250, 251, 1),
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        // Enabled Border: rgb(229, 231, 235)
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color.fromRGBO(229, 231, 235, 1))),
        // Focused Border: rgb(168, 85, 247)
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color.fromRGBO(168, 85, 247, 1), width: 2)),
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
            // Selected: rgb(168, 85, 247) | Unselected: rgb(243, 244, 246)
            color: isSelected ? const Color.fromRGBO(168, 85, 247, 1) : const Color.fromRGBO(243, 244, 246, 1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            title,
            // Selected: white | Unselected: rgb(75, 85, 99)
            style: TextStyle(color: isSelected ? Colors.white : const Color.fromRGBO(75, 85, 99, 1), fontWeight: FontWeight.bold),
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
        padding:  EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // Selected: rgb(168, 85, 247) | Unselected: rgb(243, 244, 246)
          color: isSelected ? const Color.fromRGBO(168, 85, 247, 1) : const Color.fromRGBO(243, 244, 246, 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          // Selected: white | Unselected: rgb(75, 85, 99)
          style: TextStyle(color: isSelected ? Colors.white : const Color.fromRGBO(75, 85, 99, 1), fontWeight: FontWeight.bold),
        ),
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
        // Gradient: rgb(117, 47, 237) to rgb(145, 37, 191)
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.fromRGBO(117, 47, 237, 1), Color.fromRGBO(145, 37, 191, 1)],
        ),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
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
              const SizedBox(width: 10),
              const Text('Employee Management', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          Material(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onAddPressed,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.add, size: 18, color: Colors.white),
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
              // rgb(117, 47, 237)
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