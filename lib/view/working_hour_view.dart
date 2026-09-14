import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/working_controller.dart';
import 'package:salon_app/model/working_model.dart';

class WorkingHoursView extends StatefulWidget {
  const WorkingHoursView({super.key});

  @override
  State<WorkingHoursView> createState() => _WorkingHoursViewState();
}

class _WorkingHoursViewState extends State<WorkingHoursView> {
  
  @override
  void initState() {
    super.initState();
    // Fetch business data once in initState without context.watch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkingHoursController>().fetchBusinessData();
    });
  }

  void _handleSave(WorkingHoursController controller) async {
    final success = await controller.saveBusinessData();
    if (success) {
      _showSnackbar('Changes saved successfully! 🎉', Colors.green.shade600);
    } else {
      _showSnackbar('Failed to update data on server. ❌', Colors.red.shade600);
    }
  }

  void _showSnackbar(String text, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Live provider data is retrieved here
    final controller = context.watch<WorkingHoursController>();
    final hourEntries = controller.businessData?.businessHours.entries.toList() ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : (controller.businessData == null
              ? Center(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(
                          controller.errorMessage ?? 'Failed to load working hours',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => controller.fetchBusinessData(),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Tap to retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA855F7),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Center(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    width: 450,
                    height: MediaQuery.of(context).size.height * 0.85,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        _buildHeader(),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: hourEntries.length,
                            itemBuilder: (context, index) {
                              return _buildDayCard(
                                hourEntries[index].key,
                                hourEntries[index].value,
                                controller,
                              );
                            },
                          ),
                        ),
                        _buildFooter(controller),
                      ],
                    ),
                  ),
                )),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.access_time_filled_rounded,
                  color: Color(0xFF16A34A),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Working Hours',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  Text(
                    'Set your operating hours',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.close, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF3F4F6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(String dayName, BusinessHourDay dayData, WorkingHoursController controller) {
    const Map<String, String> shortDays = {
      'monday': 'Mon',
      'tuesday': 'Tue',
      'wednesday': 'Wed',
      'thursday': 'Thu',
      'friday': 'Fri',
      'saturday': 'Sat',
      'sunday': 'Sun',
    };
    final label = shortDays[dayName.toLowerCase()] ?? (dayName.isNotEmpty ? dayName[0].toUpperCase() + dayName.substring(1) : dayName);
    final isClosed = dayData.closed;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Day Name (e.g. Mon, Tue)
          SizedBox(
            width: 36,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Checkbox + Closed label
          InkWell(
            onTap: () {
              controller.toggleClosed(dayName);
            },
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: isClosed,
                      activeColor: const Color(0xFF752FED),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: const BorderSide(color: Color(0xFF9CA3AF), width: 1.5),
                      onChanged: (val) {
                        controller.toggleClosed(dayName);
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Closed',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // Open & Close time fields (only visible when !isClosed)
          if (!isClosed) ...[
            _buildTimeColumn(
              label: 'Open',
              timeStr: dayData.open,
              onTimeSelected: (newTime) => controller.updateTimes(dayName, open: newTime),
            ),
            const SizedBox(width: 8),
            _buildTimeColumn(
              label: 'Close',
              timeStr: dayData.close,
              onTimeSelected: (newTime) => controller.updateTimes(dayName, close: newTime),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeColumn({
    required String label,
    required String timeStr,
    required Function(String) onTimeSelected,
  }) {
    final displayText = timeStr.trim().isEmpty ? '--:--' : timeStr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 3),
        InkWell(
          onTap: () async {
            int hour = 9;
            int minute = 0;
            if (timeStr.contains(':')) {
              final parts = timeStr.split(':');
              if (parts.length == 2) {
                hour = int.tryParse(parts[0]) ?? 9;
                minute = int.tryParse(parts[1]) ?? 0;
              }
            }

            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(hour: hour, minute: minute),
            );
            if (picked != null) {
              final formatted =
                  '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
              onTimeSelected(formatted);
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 86,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD1D5DB)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  displayText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: displayText == '--:--'
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF1F2937),
                  ),
                ),
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: Color(0xFF6B7280),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(WorkingHoursController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.maybePop(context),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFF3F4F6),
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF374151),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: controller.isSaving ? null : () => _handleSave(controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF752FED),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: controller.isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}