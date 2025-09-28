# Package Tracker

A comprehensive Flutter application for tracking packages and shipments, similar to Amazon's shipment tracking system.

## Features

### Core Features
- **Package Management**: Add, edit, delete, and organize packages
- **Real-time Tracking**: Track package status and location updates
- **Multiple Carriers**: Support for UPS, FedEx, USPS, DHL, Amazon, and other carriers
- **Search & Filter**: Advanced search and filtering capabilities
- **QR Code Scanning**: Scan QR codes to quickly add packages
- **Barcode Scanning**: Scan barcodes for package identification

### UI/UX Features
- **Modern Design**: Material Design 3 with custom theming
- **Dark Mode**: Support for light and dark themes
- **Responsive Layout**: Optimized for different screen sizes
- **Intuitive Navigation**: Easy-to-use interface with clear navigation
- **Custom Animations**: Smooth transitions and loading states

### Advanced Features
- **Push Notifications**: Get notified about package status updates
- **Map Integration**: View package locations on Google Maps
- **Export/Import**: Export and import package data
- **Offline Support**: Works without internet connection
- **Data Persistence**: Local storage for package information

### Package Information
- **Complete Details**: Name, description, tracking number, carrier
- **Recipient Information**: Name and address details
- **Sender Information**: Sender name and address
- **Package Specifications**: Weight, dimensions, service type
- **Timeline**: Creation date, estimated delivery, delivery date
- **Notes**: Additional notes and comments

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio or VS Code with Flutter extensions
- Android device or emulator for testing

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd package-tracker
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the application:
```bash
flutter run
```

### Configuration

#### Google Maps (Optional)
To enable map functionality, add your Google Maps API key to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
  <application>
    <meta-data
      android:name="com.google.android.geo.API_KEY"
      android:value="YOUR_API_KEY_HERE"/>
  </application>
</manifest>
```

#### Notifications
The app will request notification permissions on first launch. You can manage notification settings in the app's settings screen.

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   └── package_model.dart   # Package and tracking event models
├── providers/                # State management
│   └── package_provider.dart # Package state provider
├── services/                 # Business logic
│   ├── package_service.dart  # Package tracking service
│   ├── storage_service.dart  # Local storage service
│   └── notification_service.dart # Notification service
├── screens/                  # UI screens
│   ├── home_screen.dart      # Main home screen
│   ├── add_package_screen.dart # Add/edit package screen
│   ├── package_detail_screen.dart # Package details screen
│   ├── search_screen.dart    # Search screen
│   ├── qr_scanner_screen.dart # QR code scanner
│   ├── map_screen.dart       # Map view screen
│   └── settings_screen.dart # Settings screen
├── widgets/                  # Reusable widgets
│   ├── package_card.dart     # Package display card
│   ├── quick_stats_card.dart # Statistics display
│   ├── status_filter_chips.dart # Filter chips
│   ├── tracking_timeline.dart # Timeline widget
│   └── package_info_card.dart # Package info display
└── theme/                    # App theming
    └── app_theme.dart        # Theme configuration
```

## Dependencies

- **flutter**: Flutter framework
- **provider**: State management
- **http**: HTTP requests
- **shared_preferences**: Local storage
- **sqflite**: SQLite database
- **qr_code_scanner**: QR code scanning
- **google_maps_flutter**: Google Maps integration
- **geolocator**: Location services
- **flutter_local_notifications**: Local notifications
- **lottie**: Animations
- **cached_network_image**: Image caching
- **dio**: HTTP client
- **uuid**: Unique identifiers
- **material_design_icons_flutter**: Material Design icons

## Usage

### Adding a Package
1. Tap the "+" button on the home screen
2. Enter package details or scan QR code
3. Select carrier and fill in additional information
4. Tap "Add" to save the package

### Tracking Packages
1. View all packages on the home screen
2. Tap on a package to see detailed information
3. Use the refresh button to update package status
4. Filter packages by status or carrier

### Search and Filter
1. Use the search bar to find specific packages
2. Apply filters by status or carrier
3. Use advanced search for more specific queries

### Settings
1. Access settings from the home screen
2. Configure notifications, appearance, and data preferences
3. Export or import package data
4. Clear all data if needed

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please contact us at support@packagetracker.com or create an issue in the repository.

## Roadmap

- [ ] Real-time tracking API integration
- [ ] Push notifications for status updates
- [ ] Offline mode improvements
- [ ] Widget support for home screen
- [ ] Apple Watch companion app
- [ ] Voice commands
- [ ] Package sharing
- [ ] Delivery photos
- [ ] Package insurance tracking
- [ ] Multi-language support