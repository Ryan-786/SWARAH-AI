enum PermissionCategory {
  location,
  microphone,
  notifications,
  backgroundService,
  contacts,
}

class AppPermission {
  const AppPermission({
    required this.category,
    required this.title,
    required this.description,
    required this.isGranted,
    required this.isRequired,
    required this.webSupported,
    required this.helperText,
  });

  final PermissionCategory category;
  final String title;
  final String description;
  final bool isGranted;
  final bool isRequired;
  final bool webSupported;
  final String helperText;

  AppPermission copyWith({bool? isGranted, String? helperText}) {
    return AppPermission(
      category: category,
      title: title,
      description: description,
      isGranted: isGranted ?? this.isGranted,
      isRequired: isRequired,
      webSupported: webSupported,
      helperText: helperText ?? this.helperText,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category.name,
      'title': title,
      'description': description,
      'isGranted': isGranted,
      'isRequired': isRequired,
      'webSupported': webSupported,
      'helperText': helperText,
    };
  }

  factory AppPermission.fromJson(Map<String, dynamic> json) {
    return AppPermission(
      category: PermissionCategory.values.firstWhere(
        (value) => value.name == json['category'],
        orElse: () => PermissionCategory.location,
      ),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      isGranted: json['isGranted'] as bool? ?? false,
      isRequired: json['isRequired'] as bool? ?? true,
      webSupported: json['webSupported'] as bool? ?? true,
      helperText: json['helperText'] as String? ?? '',
    );
  }

  static List<AppPermission> defaults() {
    return const [
      AppPermission(
        category: PermissionCategory.location,
        title: 'Live Location',
        description:
            'Collects coordinates and generates a maps link during SOS.',
        isGranted: false,
        isRequired: true,
        webSupported: true,
        helperText: 'Required for map sharing and nearby support guidance.',
      ),
      AppPermission(
        category: PermissionCategory.microphone,
        title: 'Microphone',
        description: 'Supports keyword listening and voice training flows.',
        isGranted: false,
        isRequired: true,
        webSupported: true,
        helperText:
            'Browser support depends on secure HTTPS or localhost sessions.',
      ),
      AppPermission(
        category: PermissionCategory.notifications,
        title: 'Notifications',
        description:
            'Keeps persistent visibility when the app is open in the browser.',
        isGranted: false,
        isRequired: false,
        webSupported: true,
        helperText:
            'Browser notifications are best-effort and can be blocked by user settings.',
      ),
      AppPermission(
        category: PermissionCategory.backgroundService,
        title: 'Background Monitoring',
        description:
            'Documents how to pin the app and keep the tab active for web safety mode.',
        isGranted: false,
        isRequired: false,
        webSupported: false,
        helperText:
            'True foreground monitoring is limited in browsers compared with mobile apps.',
      ),
      AppPermission(
        category: PermissionCategory.contacts,
        title: 'Emergency Contacts',
        description: 'Allows you to curate up to three emergency contacts.',
        isGranted: true,
        isRequired: true,
        webSupported: true,
        helperText:
            'The web build stores contacts securely in local encrypted browser storage patterns.',
      ),
    ];
  }
}
