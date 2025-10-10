class Event {
  final int? eventId;
  final String title;
  final String? descriptionFull;
  final String startDate; // YYYY-MM-DD
  final String? endDate;  // nếu null → sự kiện 1 ngày
  final int? parentId;
  final String? createdAt;
  final String? locationName;
  final String? imageFile; // lưu tên file trong assets/images_date/
  final String? detailLink;
  final double? longitude;
  final double? latitude;
  bool isFavorite; // 🔹 Thêm dòng này

  Event({
    this.eventId,
    required this.title,
    this.descriptionFull,
    required this.startDate,
    this.endDate,
    this.parentId,
    this.createdAt,
    this.locationName,
    this.imageFile,
    this.detailLink,
    this.longitude,
    this.latitude,
    this.isFavorite = false, // 🔹 Mặc định false
  });

  /// Tạo object từ Map SQLite
factory Event.fromMap(Map<String, dynamic> map) {
  return Event(
    eventId: map['event_id'] as int?,
    title: map['title'] ?? '',
    descriptionFull: map['description_full'],
    startDate: map['start_date'],
    endDate: map['end_date'],
    parentId: map['parent_id'] as int?,
    createdAt: map['created_at'],
    locationName: map['location_name'],
    imageFile: map['image_url'],   // ⚡ map sang imageFile
    detailLink: map['detail_link'],
    longitude: map['event_longitude'] != null
        ? (map['event_longitude'] as num).toDouble()
        : null,
    latitude: map['event_latitude'] != null
        ? (map['event_latitude'] as num).toDouble()
        : null,
  );
}
Map<String, dynamic> toMap() {
  return {
    'event_id': eventId,
    'title': title,
    'description_full': descriptionFull,
    'start_date': startDate,
    'end_date': endDate,
    'parent_id': parentId,
    'created_at': createdAt,
    'location_name': locationName,
    'image_url': imageFile,
    'detail_link': detailLink,
    'event_longitude': longitude,
    'event_latitude': latitude,
  };
}

  /// ✅ Kiểm tra sự kiện có kéo dài nhiều ngày không
  bool get isSingleDay =>
      endDate == null || endDate!.isEmpty || endDate == startDate;
}
