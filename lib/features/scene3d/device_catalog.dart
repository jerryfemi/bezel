/// Devices bundled with Bezel. Each lives in `web/devices/<id>/` (prepared by
/// tool/device_prep), with a picker picture in `thumb.webp`.
enum DeviceKind {
  phone('Phones'),
  tablet('Tablets'),
  computer('Computers');

  const DeviceKind(this.label);

  final String label;
}

class DeviceEntry {
  const DeviceEntry(this.id, this.label, this.kind);

  final String id;
  final String label;
  final DeviceKind kind;

  String get baseUrl => 'devices/$id';
  String get thumbUrl => 'devices/$id/thumb.webp';
}

const deviceCatalog = [
  DeviceEntry('iphone-13-pro-max', 'iPhone 13 Pro Max', DeviceKind.phone),
  DeviceEntry('iphone-16-pro-max', 'iPhone 16 Pro Max', DeviceKind.phone),
  DeviceEntry('iphone-17-pro-max', 'iPhone 17 Pro Max', DeviceKind.phone),
  DeviceEntry('iphone-16-plus', 'iPhone 16 Plus', DeviceKind.phone),
  DeviceEntry('iphone-duo', 'iPhone Duo (fold)', DeviceKind.phone),
  DeviceEntry('ipad-mini', 'iPad mini', DeviceKind.tablet),
  DeviceEntry('ipad-pro', 'iPad Pro', DeviceKind.tablet),
  DeviceEntry('ipad-pro-keyboard-black', 'iPad Pro + Keyboard', DeviceKind.tablet),
  DeviceEntry('ipad-pro-keyboard-silver', 'iPad Pro + Keyboard, silver', DeviceKind.tablet),
  DeviceEntry('macbook-air-15', 'MacBook Air 15"', DeviceKind.computer),
  DeviceEntry('macbook-air-15-m2', 'MacBook Air 15" M2', DeviceKind.computer),
  DeviceEntry('macbook-pro-16', 'MacBook Pro 16"', DeviceKind.computer),
  DeviceEntry('imac', 'iMac', DeviceKind.computer),
];
