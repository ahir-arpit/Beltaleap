import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/token_usage_model.dart';
import '../services/token_usage_api.dart';
import 'employee_token_usage_detail_screen.dart';

class _UserTokenUsageRow {
  final String userId;
  final String name;
  final String email;
  final String role;
  final int requests;
  final int successCount;
  final int errorCount;
  final int inputTokens;
  final int outputTokens;
  final int totalTokens;

  _UserTokenUsageRow({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.requests,
    required this.successCount,
    required this.errorCount,
    required this.inputTokens,
    required this.outputTokens,
    required this.totalTokens,
  });
}

class TokenUsageDetailsScreen extends StatefulWidget {
  final String ownerId;
  final String ownerName;
  final String ownerEmail;

  const TokenUsageDetailsScreen({
    super.key,
    required this.ownerId,
    required this.ownerName,
    required this.ownerEmail,
  });

  @override
  State<TokenUsageDetailsScreen> createState() => _TokenUsageDetailsScreenState();
}

class _TokenUsageDetailsScreenState extends State<TokenUsageDetailsScreen> {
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
      final res = await _api.getTokenUsage(
        ownerId: widget.ownerId,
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
        _errorMessage = 'Failed to load details for ${widget.ownerName}';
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
              'Token Usage Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              '${widget.ownerName} • owner',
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

                  // Owner & Users / Employees Table
                  _buildOwnerUsersCard(_data!.usageByOwner),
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
            _buildMetricCard('Total Input Tokens', _numFmt.format(summary.totalInputTokens), const Color(0xFF2563EB)),
            _buildMetricCard('Total Output Tokens', _numFmt.format(summary.totalOutputTokens), const Color(0xFF16A34A)),
            _buildMetricCard('Total Tokens', _numFmt.format(summary.totalTokens), const Color(0xFF3B0764)),
            _buildMetricCard('Thoughts Tokens', _numFmt.format(summary.thoughtsTokens), const Color(0xFFEA580C)),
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



  List<_UserTokenUsageRow> _getUserRows() {
    final Map<String, _UserTokenUsageRow> userMap = {};

    final logs = _data?.detailedLogs ?? [];
    for (final log in logs) {
      final uId = log.userId.isNotEmpty ? log.userId : widget.ownerId;
      final key = uId;
      final isErr = log.status == 'error' || log.error != null;

      if (!userMap.containsKey(key)) {
        userMap[key] = _UserTokenUsageRow(
          userId: uId,
          name: log.userName.isNotEmpty && log.userName != '-' ? log.userName : log.ownerName,
          email: log.userEmail.isNotEmpty && log.userEmail != '-' ? log.userEmail : widget.ownerEmail,
          role: log.userRole.isNotEmpty ? log.userRole : 'Owner',
          requests: 1,
          successCount: isErr ? 0 : 1,
          errorCount: isErr ? 1 : 0,
          inputTokens: log.inputTokens,
          outputTokens: log.outputTokens,
          totalTokens: log.totalTokens,
        );
      } else {
        final existing = userMap[key]!;
        userMap[key] = _UserTokenUsageRow(
          userId: existing.userId,
          name: existing.name,
          email: existing.email,
          role: existing.role,
          requests: existing.requests + 1,
          successCount: existing.successCount + (isErr ? 0 : 1),
          errorCount: existing.errorCount + (isErr ? 1 : 0),
          inputTokens: existing.inputTokens + log.inputTokens,
          outputTokens: existing.outputTokens + log.outputTokens,
          totalTokens: existing.totalTokens + log.totalTokens,
        );
      }
    }

    if (userMap.isEmpty) {
      final oList = _data?.usageByOwner ?? [];
      final ownerItem = oList.firstWhere(
        (o) => o.ownerId == widget.ownerId || o.ownerName == widget.ownerName,
        orElse: () => OwnerUsage(
          ownerId: widget.ownerId,
          ownerName: widget.ownerName,
          email: widget.ownerEmail,
          requests: (_data?.summary.totalTokens ?? 0) > 0 ? 1 : 0,
          inputTokens: _data?.summary.totalInputTokens ?? 0,
          outputTokens: _data?.summary.totalOutputTokens ?? 0,
          totalTokens: _data?.summary.totalTokens ?? 0,
          thoughtsTokens: _data?.summary.thoughtsTokens ?? 0,
        ),
      );

      userMap[widget.ownerId] = _UserTokenUsageRow(
        userId: ownerItem.ownerId.isNotEmpty ? ownerItem.ownerId : widget.ownerId,
        name: ownerItem.ownerName,
        email: ownerItem.email,
        role: 'Owner',
        requests: ownerItem.requests,
        successCount: ownerItem.requests,
        errorCount: 0,
        inputTokens: ownerItem.inputTokens,
        outputTokens: ownerItem.outputTokens,
        totalTokens: ownerItem.totalTokens,
      );
    }

    return userMap.values.toList();
  }

  Widget _buildOwnerUsersCard(List<OwnerUsage> list) {
    final displayList = _getUserRows();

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
              'Usage by User (Owner & Employees)',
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
                columnSpacing: 24,
                headingRowColor: WidgetStateProperty.all(const Color(0xFFFBF7FF)),
                columns: const [
                  DataColumn(label: Text('USER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('EMAIL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('ROLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('REQUESTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('SUCCESS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('ERRORS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('INPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('OUTPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('TOTAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('ACTIONS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                ],
                rows: displayList.map((item) {
                  return DataRow(
                    cells: [
                      DataCell(Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(item.email, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)))),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E8FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.role.isNotEmpty ? '${item.role[0].toUpperCase()}${item.role.substring(1)}' : 'Owner',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF3B0764)),
                        ),
                      )),
                      DataCell(Text(_numFmt.format(item.requests), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(item.successCount), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)))),
                      DataCell(Text(_numFmt.format(item.errorCount), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)))),
                      DataCell(Text(_numFmt.format(item.inputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(item.outputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(Text(_numFmt.format(item.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1F2937)))),
                      DataCell(
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EmployeeTokenUsageDetailScreen(
                                  userId: item.userId.isNotEmpty ? item.userId : widget.ownerId,
                                  userName: item.name,
                                  userEmail: item.email,
                                  userRole: item.role,
                                  ownerName: widget.ownerName,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B0764),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            minimumSize: const Size(0, 30),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('View', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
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
                  DataColumn(label: Text('USER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                  DataColumn(label: Text('ROLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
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
                      DataCell(Text(log.userName.isNotEmpty ? log.userName : log.ownerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF1F2937)))),
                      DataCell(Text(log.userRole, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)))),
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
