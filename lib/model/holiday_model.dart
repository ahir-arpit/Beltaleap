class HolidayModel {
  final String name;
  final DateTime date;
  final List<String> type;
  final String description;
  final String isoDate;

  HolidayModel({
    required this.name,
    required this.date,
    required this.type,
    required this.description,
    required this.isoDate,
  });

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    String isoDate;
    if (json['date'] is Map) {
      isoDate = json['date']['iso']?.toString() ?? json['isoDate']?.toString() ?? '';
    } else {
      isoDate = json['isoDate']?.toString() ?? json['date']?.toString() ?? '';
    }

    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(isoDate);
    } catch (_) {
      parsedDate = DateTime.now();
    }

    List<String> typeList = ['National Holiday'];
    if (json['type'] is List) {
      typeList = (json['type'] as List).map((e) => e.toString()).toList();
    } else if (json['type'] is String) {
      typeList = [json['type'].toString()];
    }

    return HolidayModel(
      name: json['name']?.toString() ?? json['localName']?.toString() ?? 'Holiday',
      date: parsedDate,
      type: typeList,
      description: json['description']?.toString() ?? '',
      isoDate: isoDate,
    );
  }
}
