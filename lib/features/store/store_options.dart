/// The sizes a store set can be exported at. [id] is what the set saves.
enum StoreSize {
  iphone69('App Store · iPhone 6.9″', 1320, 2868, 'Required. Apple scales it for smaller iPhones.', 'iphone-17-pro-max'),
  ipad13('App Store · iPad 13″', 2064, 2752, 'Needed if your app runs on iPad.', 'ipad-pro'),
  play('Google Play · Phone', 1080, 1920, 'Portrait, 9:16.', 'iphone-17-pro-max');

  const StoreSize(this.label, this.width, this.height, this.note, this.device);

  final String label;
  final int width;
  final int height;
  final String note;

  /// The device a new set of this size starts with.
  final String device;

  String get pixels => '$width × $height';

  static StoreSize byId(Object? id) =>
      StoreSize.values.firstWhere((s) => s.name == id, orElse: () => StoreSize.iphone69);
}

/// How a new set is laid out. Everything can be moved afterwards.
enum StoreLayout {
  panorama('Panorama', 'Phones lie on the diagonal and carry on across screenshots.', 'assets/home/store-panorama.webp'),
  classic('Classic', 'One phone per screenshot, headline on top.', 'assets/home/store-classic.webp'),
  big('Big phone', 'A large phone, cut off at the bottom of each screenshot.', 'assets/home/store-big.webp');

  const StoreLayout(this.label, this.description, this.preview);

  final String label;
  final String description;
  final String preview;
}

/// Most screenshots a store accepts in one set.
const maxStoreScreens = 10;
