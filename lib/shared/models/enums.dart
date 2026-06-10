enum UserRole {
  admin,
  student;

  static UserRole fromString(String? value) {
    switch (value) {
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.student;
    }
  }

  String get value => name;
}

enum Gender {
  male,
  female,
  other,
  preferNotToSay;

  static Gender? fromString(String? value) {
    switch (value) {
      case 'male':
        return Gender.male;
      case 'female':
        return Gender.female;
      case 'other':
        return Gender.other;
      case 'prefer_not_to_say':
        return Gender.preferNotToSay;
      default:
        return null;
    }
  }

  String get value {
    switch (this) {
      case Gender.male:
        return 'male';
      case Gender.female:
        return 'female';
      case Gender.other:
        return 'other';
      case Gender.preferNotToSay:
        return 'prefer_not_to_say';
    }
  }
}

enum WaveStatus {
  draft,
  active,
  archived;

  static WaveStatus fromString(String? value) {
    switch (value) {
      case 'active':
        return WaveStatus.active;
      case 'archived':
        return WaveStatus.archived;
      default:
        return WaveStatus.draft;
    }
  }

  String get value => name;
}

enum MaterialBlockType {
  image,
  video,
  link,
  richtext,
  pdf,
  composite;

  static MaterialBlockType fromString(String? value) {
    switch (value) {
      case 'video':
        return MaterialBlockType.video;
      case 'link':
        return MaterialBlockType.link;
      case 'richtext':
        return MaterialBlockType.richtext;
      case 'pdf':
        return MaterialBlockType.pdf;
      case 'composite':
        return MaterialBlockType.composite;
      default:
        return MaterialBlockType.image;
    }
  }

  String get value => name;
}

enum AttendanceStatus {
  onTime,
  late,
  attendedNoCredit,
  absent;

  static AttendanceStatus fromString(String? value) {
    switch (value) {
      case 'on_time':
        return AttendanceStatus.onTime;
      case 'late':
        return AttendanceStatus.late;
      case 'attended_no_credit':
        return AttendanceStatus.attendedNoCredit;
      default:
        return AttendanceStatus.absent;
    }
  }

  String get dbValue {
    switch (this) {
      case AttendanceStatus.onTime:
        return 'on_time';
      case AttendanceStatus.late:
        return 'late';
      case AttendanceStatus.attendedNoCredit:
        return 'attended_no_credit';
      case AttendanceStatus.absent:
        return 'absent';
    }
  }
}

enum AnnouncementPriority {
  low,
  normal,
  high,
  urgent;

  static AnnouncementPriority fromString(String? value) {
    switch (value) {
      case 'low':
        return AnnouncementPriority.low;
      case 'high':
        return AnnouncementPriority.high;
      case 'urgent':
        return AnnouncementPriority.urgent;
      default:
        return AnnouncementPriority.normal;
    }
  }

  String get value => name;
}
