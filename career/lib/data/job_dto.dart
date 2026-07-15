// Data Transfer Objects - shaped to match the JSON the CareerHub C# API
// actually sends (confirmed against a real response, not just the raw
// entity). This file is the ONLY place in the app allowed to know the
// API's exact field names and shape; everything else only ever touches
// JobListing.
class JobDto {
  final String id;
  final String title;
  final String description;

  // A flat string, e.g. "PoneloPele" - NOT a nested company object. The
  // raw Job entity has a Company navigation property, but the API's own
  // DTO flattens it down to just the name before sending it. This is
  // exactly the kind of thing Question 1 warned about: the wire format
  // is not the same as the C# entity shape.
  final String company;

  final String location;

  // e.g. "FullTime", "PartTime", "Contract", "Internship" - confirmed
  // against real data, matches JobListing's _employmentTypeLabel mapping.
  final String type;

  final DateTime closingDate;
  final DateTime postedAt;
  final bool isActive;

  // Already formatted server-side, e.g. "R30 333 – R40 444 pm". Not used
  // yet (our model formats its own displaySalary), but captured in case
  // we want the API's formatting later instead of our own.
  final String salaryDisplay;
  final double? salaryMin;
  final double? salaryMax;
  final int applicationCount;

  JobDto({
    required this.id,
    required this.title,
    required this.description,
    required this.company,
    required this.location,
    required this.type,
    required this.closingDate,
    required this.postedAt,
    required this.isActive,
    required this.salaryDisplay,
    required this.salaryMin,
    required this.salaryMax,
    required this.applicationCount,
  });

  factory JobDto.fromJson(Map<String, dynamic> json) {
    return JobDto(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      company: json['company'] as String,
      location: json['location'] as String,
      type: json['type'] as String,
      closingDate: DateTime.parse(json['closingDate'] as String),
      postedAt: DateTime.parse(json['postedAt'] as String),
      isActive: json['isActive'] as bool,
      salaryDisplay: json['salaryDisplay'] as String? ?? '',
      salaryMin: (json['salaryMin'] as num?)?.toDouble(),
      salaryMax: (json['salaryMax'] as num?)?.toDouble(),
      applicationCount: json['applicationCount'] as int? ?? 0,
    );
  }
}

// The jobs endpoint returns a paginated envelope, not a bare array:
// { "data": [...], "page": 1, "pageSize": 20, "totalCount": 8, ... }
// getJobs() only needs `data` today, but the rest is captured here so a
// future "load more" feature doesn't need to touch this DTO again.
class JobsPageDto {
  final List<JobDto> data;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  JobsPageDto({
    required this.data,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory JobsPageDto.fromJson(Map<String, dynamic> json) {
    return JobsPageDto(
      data: (json['data'] as List<dynamic>)
          .map((item) => JobDto.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int,
      pageSize: json['pageSize'] as int,
      totalCount: json['totalCount'] as int,
      totalPages: json['totalPages'] as int,
      hasNextPage: json['hasNextPage'] as bool,
      hasPreviousPage: json['hasPreviousPage'] as bool,
    );
  }
}