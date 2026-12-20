enum ItemReportType {
  lost,
  found;

  String get label => switch (this) {
    lost => 'Lost',
    found => 'Found',
  };

  String get pastTense => switch (this) {
    lost => 'lost',
    found => 'found',
  };
}

class ItemReportDraft {
  const ItemReportDraft({
    required this.type,
    required this.name,
    required this.category,
    required this.description,
    required this.eventDate,
    required this.location,
    required this.contactPreference,
    this.identifyingDetails,
    this.photoPath,
    this.photoMimeType,
  });

  final ItemReportType type;
  final String name;
  final String category;
  final String description;
  final DateTime eventDate;
  final String location;
  final String contactPreference;
  final String? identifyingDetails;
  final String? photoPath;
  final String? photoMimeType;
}
