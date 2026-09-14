import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/token_usage_model.dart';
import '../services/token_usage_api.dart';

class EmployeeTokenUsageDetailScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final String userEmail;
  final String userRole;
  final String? ownerName;

  const EmployeeTokenUsageDetailScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userRole,
    this.ownerName,
  });

  @override
  State<EmployeeTokenUsageDetailScreen> createState() => _EmployeeTokenUsageDetailScreenState();
}

class _EmployeeTokenUsageDetailScreenState extends State<EmployeeTokenUsageDetailScreen> {
  final TokenUsageApi _api = TokenUsageApi();
  final NumberFormat _numFmt = NumberFormat('#,##0');

  bool _isLoading = true;
  String? _errorMessage;
  TokenUsageData? _data;

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedEndpoint = 'All Endpoints';
  int _currentPage = 1;
  final int _limit = 10;

  List<String> _endpoints = [
    'All Endpoints',
    'growth-tips',
    'service-recommendations',
    'personalized-offer',
    'recommended-offers',
    'generate-message',
    'ai-chat',
  ];

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await _api.getUserTokenUsage(
        userId: widget.userId,
        startDate: _startDate,
        endDate: _endDate,
        endpoint: _selectedEndpoint == 'All Endpoints' ? null : _selectedEndpoint,
      );

      final dynamicEndpoints = await _api.getEndpoints();
      if (dynamicEndpoints.isNotEmpty) {
        final set = <String>{
          'All Endpoints',
          'growth-tips',
          'service-recommendations',
          'personalized-offer',
          'recommended-offers',
          'generate-message',
          'ai-chat',
          ...dynamicEndpoints,
        };
        _endpoints = set.toList();
      }

      setState(() {
        _data = res.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load token logs for ${widget.userName}';
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final initial = isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF3B0764)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String formatEndpointName(String value) {
    if (value.trim().isEmpty) return '-';
    return value
        .split('-')
        .map(
          (word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join('-');
  }

  @override
  Widget build(BuildContext context) {
    final logs = _data?.detailedLogs ?? [];
    final totalCount = logs.length;
    final totalPages = (totalCount / _limit).ceil().clamp(1, 9999);

    final startIndex = (_currentPage - 1) * _limit;
    final paginatedLogs = (startIndex < logs.length)
        ? logs.sublist(startIndex, (startIndex + _limit).clamp(0, logs.length))
        : <DetailedTokenLog>[];

    final firstLog = logs.isNotEmpty ? logs.first : null;
    final empName = firstLog?.userName.isNotEmpty == true && firstLog!.userName != '-'
        ? firstLog.userName
        : widget.userName;
    final ownName = firstLog?.ownerName.isNotEmpty == true && firstLog!.ownerName != '-'
        ? firstLog.ownerName
        : (widget.ownerName != null && widget.ownerName!.isNotEmpty ? widget.ownerName! : 'owner');

    final String subtitle;
    if (ownName.trim().toLowerCase() == empName.trim().toLowerCase() || ownName.trim().toLowerCase() == 'owner') {
      subtitle = '$empName • owner';
    } else {
      subtitle = '$empName • ${ownName.toLowerCase()}';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3B0764),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Employee Token Usage',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchDetails,
          color: const Color(0xFF3B0764),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filter Card
                _buildFilterCard(context),
                const SizedBox(height: 16),

                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(child: CircularProgressIndicator(color: Color(0xFF3B0764))),
                  )
                else if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                      ),
                    ),
                  )
                else if (_data != null) ...[
                  // 4 Summary Cards
                  _buildSummaryCards(_data!.summary),
                  const SizedBox(height: 16),

                  // Usage by Endpoint Table
                  _buildUsageByEndpointCard(_data!.usageByEndpoint),
                  const SizedBox(height: 16),

                  // Detailed Logs Table
                  _buildDetailedLogsCard(paginatedLogs, totalCount, totalPages),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterCard(BuildContext context) {
    final startDateStr = _startDate != null ? DateFormat('dd-MM-yyyy').format(_startDate!) : 'dd-mm-yyyy';
    final endDateStr = _endDate != null ? DateFormat('dd-MM-yyyy').format(_endDate!) : 'dd-mm-yyyy';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3E8FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C1D95).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 750;

          Widget startDateWidget = InkWell(
            onTap: () => _selectDate(context, true),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Color(0xFF64748B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      startDateStr,
                      style: TextStyle(
                        fontSize: 13,
                        color: _startDate != null ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );

          Widget endDateWidget = InkWell(
            onTap: () => _selectDate(context, false),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Color(0xFF64748B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      endDateStr,
                      style: TextStyle(
                        fontSize: 13,
                        color: _endDate != null ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );

          Widget endpointDropdownWidget = Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _endpoints.contains(_selectedEndpoint) ? _selectedEndpoint : _endpoints.first,
                isExpanded: true,
                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                items: _endpoints.map((ep) {
                  return DropdownMenuItem(value: ep, child: Text(ep));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedEndpoint = val;
                      _currentPage = 1;
                    });
                  }
                },
              ),
            ),
          );

          Widget actionButtonsWidget = Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() => _currentPage = 1);
                  _fetchDetails();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B0764),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _startDate = null;
                    _endDate = null;
                    _selectedEndpoint = 'All Endpoints';
                    _currentPage = 1;
                  });
                  _fetchDetails();
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Reset', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
              ),
            ],
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: startDateWidget),
                    const SizedBox(width: 10),
                    Expanded(child: endDateWidget),
                  ],
                ),
                const SizedBox(height: 10),
                endpointDropdownWidget,
                const SizedBox(height: 10),
                actionButtonsWidget,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: startDateWidget),
              const SizedBox(width: 10),
              Expanded(child: endDateWidget),
              const SizedBox(width: 10),
              Expanded(child: endpointDropdownWidget),
              const SizedBox(width: 10),
              actionButtonsWidget,
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(TokenSummary summary) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 650;
        final count = isNarrow ? 2 : 4;
        final ratio = isNarrow ? 1.65 : 2.2;

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: ratio,
          children: [
            _buildMetricCard('INPUT TOKENS', _numFmt.format(summary.totalInputTokens), const Color(0xFF2563EB)),
            _buildMetricCard('OUTPUT TOKENS', _numFmt.format(summary.totalOutputTokens), const Color(0xFF16A34A)),
            _buildMetricCard('TOTAL TOKENS', _numFmt.format(summary.totalTokens), const Color(0xFF3B0764)),
            _buildMetricCard('THOUGHTS TOKENS', _numFmt.format(summary.thoughtsTokens), const Color(0xFFEA580C)),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard(String title, String val, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: bgColor.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              val,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageByEndpointCard(List<EndpointUsage> list) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3E8FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C1D95).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Text(
              'Usage by Endpoint',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 44,
                dataRowMinHeight: 52,
                dataRowMaxHeight: 56,
                horizontalMargin: 20,
                columnSpacing: 28,
                headingRowColor: WidgetStateProperty.all(const Color(0xFFFBF7FF)),
                columns: const [
                  DataColumn(label: Text('ENDPOINT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('REQUESTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('INPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('OUTPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('TOTAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                ],
                rows: list.map((item) {
                  return DataRow(
                    cells: [
                      DataCell(Text(formatEndpointName(item.endpoint), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(item.requestCount), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(item.inputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(item.outputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(item.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1F2937)))),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedLogsCard(List<DetailedTokenLog> paginatedLogs, int totalCount, int totalPages) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3E8FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C1D95).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Detailed Logs',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
                ),
                if (totalCount > 0)
                  Text(
                    'Total: $totalCount logs',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
                  ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 44,
                dataRowMinHeight: 52,
                dataRowMaxHeight: 56,
                horizontalMargin: 20,
                columnSpacing: 20,
                headingRowColor: WidgetStateProperty.all(const Color(0xFFFBF7FF)),
                columns: const [
                  DataColumn(label: Text('DATE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('ENDPOINT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('MODEL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('INPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('OUTPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('TOTAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('THOUGHTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                ],
                rows: paginatedLogs.map((log) {
                  final isErr = log.status == 'error' || log.error != null;
                  return DataRow(
                    cells: [
                      DataCell(Text(log.date, style: const TextStyle(fontSize: 12, color: Color(0xFF475569)))),
                      DataCell(Text(formatEndpointName(log.endpoint), style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)))),
                      DataCell(Text(log.model, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)))),
                      DataCell(Text(_numFmt.format(log.inputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(log.outputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(log.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(log.thoughtsTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isErr ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isErr ? (log.error ?? 'Error') : 'Success',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isErr ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          if (totalPages > 1) ...[
            const Divider(height: 1, color: Color(0xFFF3E8FF)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text('Previous', style: TextStyle(fontSize: 12)),
                  ),
                  Text(
                    'Page $_currentPage of $totalPages',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
                  ),
                  OutlinedButton(
                    onPressed: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text('Next', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
