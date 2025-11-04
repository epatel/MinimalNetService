# Flutter NetService Demo

This directory contains Flutter versions of the NetService (Bonjour) demo apps, equivalent to the original Mac and iOS implementations.

## Overview

The Flutter implementation consists of two apps that communicate via mDNS/Bonjour:

- **flutter_publisher** - Publishes a NetService and updates TXT records (equivalent to Mac app)
- **flutter_browser** - Discovers and monitors NetService updates (equivalent to iOS app)

Both apps use the [bonsoir](https://pub.dev/packages/bonsoir) package for cross-platform network service discovery.

## Architecture

### Publisher App
- Publishes a service named "My Test" with type "_test._tcp"
- Provides a text field for user input
- Updates the TXT record with the entered text when button is pressed
- Initializes with "Initial" value

### Browser App
- Discovers services of type "_test._tcp"
- Monitors the "My Test" service
- Displays the value from the TXT record
- Updates automatically when the publisher changes the value

## Setup

### Prerequisites
- Flutter SDK installed (version 3.0.0 or higher)
- For iOS: Xcode with command line tools
- For Android: Android Studio with SDK configured
- Devices/emulators must be on the same local network

### Installation

1. **Publisher App:**
   ```bash
   cd flutter_publisher
   flutter pub get
   flutter run
   ```

2. **Browser App:**
   ```bash
   cd flutter_browser
   flutter pub get
   flutter run
   ```

## Platform-Specific Notes

### iOS
- Requires iOS 12.0 or higher
- NSLocalNetworkUsageDescription is configured in Info.plist
- NSBonjourServices includes "_test._tcp" for discovery
- You may need to accept the local network permission prompt on first run

### Android
- Requires Android 5.0 (API 21) or higher
- Network permissions are configured in AndroidManifest.xml
- May need to enable location services for network discovery on some devices

### macOS
- Supports macOS 10.15 or higher
- Local network access will be requested on first run

### Linux
- Requires Avahi daemon running for mDNS support:
  ```bash
  sudo apt-get install avahi-daemon
  sudo systemctl start avahi-daemon
  ```

## How It Works

1. Start the **publisher app** first - it will begin broadcasting the service
2. Start the **browser app** - it will automatically discover the publisher
3. In the publisher app, type any text and press "Update TXT Record"
4. The browser app will immediately display the updated text

## Implementation Details

### Publisher (flutter_publisher/lib/main.dart)
```dart
// Creates and publishes a BonsoirService
final service = BonsoirService(
  name: 'My Test',
  type: '_test._tcp',
  port: 0,
  attributes: {'value': 'Initial'},
);
```

### Browser (flutter_browser/lib/main.dart)
```dart
// Discovers services and listens for TXT record updates
final discovery = BonsoirDiscovery(type: '_test._tcp');
discovery.eventStream.listen((event) {
  // Handle service discovery and resolution
});
```

## Comparison with Original Implementation

| Feature | Original (Swift) | Flutter (Dart) |
|---------|-----------------|----------------|
| Service Publishing | NetService | BonsoirBroadcast |
| Service Discovery | NetService | BonsoirDiscovery |
| TXT Record Update | setTXTRecord() | Stop/restart with new attributes |
| Platform Support | iOS, macOS | iOS, Android, macOS, Linux, Windows |
| Language | Swift | Dart |
| UI Framework | UIKit/AppKit | Flutter widgets |

## Troubleshooting

### Service not discovered
- Ensure both devices are on the same local network
- Check firewall settings (allow mDNS port 5353)
- Verify permissions are granted for local network access
- On Android, location services may need to be enabled

### TXT record not updating
- The publisher must stop and restart the broadcast to update attributes
- Check for any errors in the publisher status display
- Ensure the browser is actively listening (check status message)

### iOS Simulator Issues
- Some iOS simulators may have limited network discovery capabilities
- Test on physical devices for best results

## Dependencies

- [bonsoir](https://pub.dev/packages/bonsoir) ^5.1.1 - Network service discovery
- Flutter SDK >=3.0.0 <4.0.0

## Further Reading

- [Bonsoir Package Documentation](https://pub.dev/packages/bonsoir)
- [RFC 6763 - DNS-Based Service Discovery](https://tools.ietf.org/html/rfc6763)
- [Bonjour Overview (Apple)](https://developer.apple.com/bonjour/)

## License

Same as the original MinimalNetService project.
