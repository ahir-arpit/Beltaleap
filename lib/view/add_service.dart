import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/add_servicecontroller.dart';


import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/service_controller.dart';
import 'package:salon_app/model/service_model.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';

class AddServicesProductsScreen extends StatelessWidget {
  final ServiceProductItem? itemToEdit;

  const AddServicesProductsScreen({super.key, this.itemToEdit});

  @override
  Widget build(BuildContext context) {
    context.watch<AddServicecontroller>();
    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      body: _AddItemSheet(itemToEdit: itemToEdit),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ADD / EDIT ITEM BOTTOM SHEET
// ─────────────────────────────────────────────────────────────────────────────

class _AddItemSheet extends StatefulWidget {
  final ServiceProductItem? itemToEdit;

  const _AddItemSheet({this.itemToEdit});

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _durationController;
  late final TextEditingController _descriptionController;

  late String _type;
  late String _category;
  late String _badge;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item != null ? item.price.toStringAsFixed(0) : '',
    );
    _durationController = TextEditingController(
      text: item != null
          ? (item.durationMinutes ?? item.duration ?? '').toString()
          : '',
    );
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );

    _type = (item?.type ?? 'service').toLowerCase();
    _category = (item?.category ?? 'bridal-makeup').toLowerCase();
    _badge = item?.badge ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty ||
        _priceController.text.trim().isEmpty) return;

    final user = context.read<AuthController>().user;
    if (user == null) return;

    final allowed = checkPermission(
      context: context,
      user: user,
      permission: AppPermissions.canAddService,
      deniedMessage: 'You do not have permission to add services',
      disabledMessage: 'Service management has been disabled',
    );
    if (!allowed) return;

    setState(() => _isSubmitting = true);

    try {
      if (widget.itemToEdit != null) {
        final updated = await ApiService.updateService(
          serviceId: widget.itemToEdit!.id,
          name: _nameController.text.trim(),
          price: double.tryParse(_priceController.text.trim()) ?? 0,
          type: _type,
          category: _category,
          badge: _badge.isEmpty ? null : _badge,
          durationMinutes: int.tryParse(_durationController.text.trim()),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          image: widget.itemToEdit?.image,
        );

        if (mounted) {
          try {
            context.read<ServicesProductsController>().updateItem(updated);
          } catch (_) {}
          Navigator.pop(context, updated);
        }
      } else {
        await context.read<AddServicecontroller>().addItem(
          name: _nameController.text.trim(),
          price: double.tryParse(_priceController.text) ?? 0,
          type: _type,
          category: _category,
          badge: _badge.isEmpty ? null : _badge,
          durationMinutes: int.tryParse(_durationController.text),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        );
        if (mounted) {
          try {
            context.read<ServicesProductsController>().fetchItems();
          } catch (_) {}
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Operation failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _onDelete() async {
    final item = widget.itemToEdit;
    if (item == null) return;

    final user = context.read<AuthController>().user;
    if (user == null) return;

    final allowed = checkPermission(
      context: context,
      user: user,
      permission: AppPermissions.canDeleteService,
      deniedMessage: 'You do not have permission to delete services',
      disabledMessage: 'Service management has been disabled',
    );
    if (!allowed) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Service?'),
          content: const Text('Are you sure you want to delete this service?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      try {
        await context.read<AddServicecontroller>().deleteItem(item.id);
      } catch (_) {
        await ApiService.deleteService(item.id);
      }

      if (mounted) {
        try {
          context.read<ServicesProductsController>().removeItem(item.id);
        } catch (_) {}
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itemToEdit != null;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Item' : 'Add Item',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image upload
                    const _FormLabel('Image (Optional)'),
                    GestureDetector(
                      onTap: () =>
                          context.read<AddServicecontroller>().pickImage(),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD1D5DB),
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.add, color: Color(0xFF9CA3AF)),
                            const SizedBox(height: 4),
                            Text(
                              widget.itemToEdit?.image != null && widget.itemToEdit!.image!.isNotEmpty
                                  ? 'Change image'
                                  : 'Click to upload image',
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Type
                    const _FormLabel('Type'),
                    _FormDropdown(
                      value: ['service', 'product', 'package', 'class', 'session', 'post'].contains(_type)
                          ? _type
                          : 'service',
                      items: const {
                        'service': 'Service',
                        'product': 'Product',
                        'package': 'Package',
                        'class': 'Class',
                        'session': 'Session',
                        'post': 'Post',
                      },
                      onChanged: (v) => setState(() => _type = v!),
                    ),
                    const SizedBox(height: 16),

                    // Category
                    const _FormLabel('Category'),
                    _FormDropdown(
                      value: ['bridal-makeup', 'engagement', 'party', 'other'].contains(_category)
                          ? _category
                          : 'engagement',
                      items: const {
                        'bridal-makeup': 'Bridal Makeup',
                        'engagement': 'Engagement',
                        'party': 'Party',
                        'other': 'Other',
                      },
                      onChanged: (v) => setState(() => _category = v!),
                    ),
                    const SizedBox(height: 16),

                    // Badge
                    const _FormLabel('Badge (Optional)'),
                    _FormDropdown(
                      value: ['most-booked', 'popular', 'trending', 'best-seller', 'new', ''].contains(_badge.toLowerCase())
                          ? _badge.toLowerCase()
                          : '',
                      items: const {
                        '': 'None',
                        'most-booked': 'Most Booked',
                        'popular': 'Popular',
                        'trending': 'Trending',
                        'best-seller': 'Best Seller',
                        'new': 'New',
                      },
                      onChanged: (v) => setState(() => _badge = v!),
                    ),
                    const SizedBox(height: 16),

                    // Name
                    const _FormLabel('Name'),
                    _FormTextField(
                      controller: _nameController,
                      hint: 'Enter name',
                    ),
                    const SizedBox(height: 16),

                    // Price
                    const _FormLabel('Price (₹)'),
                    _FormTextField(
                      controller: _priceController,
                      hint: 'Enter price',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Duration
                    const _FormLabel('Duration (minutes)'),
                    _FormTextField(
                      controller: _durationController,
                      hint: 'Enter duration',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Description
                    const _FormLabel('Description (Optional)'),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1F2937),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter description',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFA855F7),
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Submit / Delete Buttons
                    if (isEditing)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isSubmitting ? null : _onDelete,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFF1F2),
                                foregroundColor: const Color(0xFFEF4444),
                                side: const BorderSide(color: Color(0xFFFECDD3)),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Delete',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isSubmitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8B5CF6),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Update',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: GestureDetector(
                          onTap: _isSubmitting ? null : _submit,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFA855F7), Color(0xFF6366F1)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Add',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FORM HELPERS
// ─────────────────────────────────────────────────────────────────────────────
class _FormLabel extends StatelessWidget {
  final String text;
  const _FormLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF374151),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FormTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;

  const _FormTextField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFA855F7), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }
}

class _FormDropdown extends StatelessWidget {
  final String value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

  const _FormDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.w500,
          ),
          items: items.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}