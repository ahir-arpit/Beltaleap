class BookingModel {
  final String id;
  final String clientName;
  final String clientPhone;
  final String service;
  final String time;
  final String date;
  final String status;
  final double totalPrice;
  final int totalDuration;

  BookingModel({
    required this.id,
    required this.clientName,
    required this.clientPhone,
    required this.service,
    required this.time,
    required this.date,
    required this.status,
    required this.totalPrice,
    required this.totalDuration,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Services list मधून पहिला service name घे
    final services = json['services'] as List? ?? [];
    final serviceName = services.isNotEmpty
        ? (services[0]['service']?['name'] ?? services[0]['name'] ?? '')
        : '';

    return BookingModel(
      id:            json['_id']?.toString()           ?? '',
      clientName:    json['client']?['name']           ?? '',
      clientPhone:   json['client']?['phone']          ?? '',
      service:       serviceName,
      time:          json['time']                      ?? '',
      date:          json['date']                      ?? '',
      status:        json['status']                    ?? 'pending',
      totalPrice:    (json['totalPrice']  ?? 0).toDouble(),
      totalDuration: json['totalDuration'] ?? 0,
    );
  }
}