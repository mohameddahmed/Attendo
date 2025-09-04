# Attendance Registration App

A Flutter mobile application that allows users to register their attendance using either manual name typing or QR code scanning.

## Features

### 🎯 Core Functionality
- **QR Code Scanning**: Scan QR codes to mark attendance quickly
- **Manual Entry**: Type name and ID manually for attendance registration
- **Real-time Tracking**: Current date and time display
- **Attendance Records**: View and filter attendance history
- **User Profiles**: Manage user information and settings

### 🎨 Design & UX
- **Modern UI**: Clean, minimal, card-based layout with rounded corners
- **Color Scheme**: 
  - Primary: Aqua Blue (#00CED1) - trust, calmness
  - Secondary: Lime Green (#32CD32) - success/attendance
  - Accent: Coral Orange (#FF6B35) - primary actions
- **Typography**: Rounded, modern fonts (Poppins, Nunito)
- **Animations**: Smooth transitions, confetti effects, bounce animations

### 📱 Screens
1. **Splash Screen**: App branding with gradient background and logo
2. **Login Screen**: User authentication with illustration banner
3. **Home Dashboard**: Quick access to main functions and stats
4. **QR Scanner**: Camera-based QR code scanning
5. **Manual Entry**: Form-based attendance registration
6. **Success Screen**: Confirmation with animations
7. **Attendance Records**: Historical data with status indicators
8. **Profile Screen**: User management and settings

### 🔧 Technical Features
- **Offline Support**: Local data storage
- **Permission Handling**: Camera and storage permissions
- **Responsive Design**: Works on various screen sizes
- **Navigation**: Bottom tab bar with smooth transitions

## Getting Started

### Prerequisites
- Flutter SDK (3.1.2 or higher)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd attendance_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Building APK

To create an installable APK:

```bash
flutter build apk --release
```

The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

## Dependencies

- **qr_code_scanner**: QR code scanning functionality
- **camera**: Camera access for QR scanning
- **permission_handler**: Handle device permissions
- **shared_preferences**: Local data storage
- **intl**: Date and time formatting
- **confetti**: Celebration animations
- **google_fonts**: Custom typography

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── screens/                  # UI screens
│   ├── splash_screen.dart   # Splash screen
│   ├── login_screen.dart    # Login/welcome screen
│   ├── home_screen.dart     # Main dashboard
│   ├── qr_scan_screen.dart  # QR code scanner
│   ├── manual_entry_screen.dart # Manual attendance entry
│   ├── success_screen.dart  # Success confirmation
│   ├── attendance_records_screen.dart # Attendance history
│   └── profile_screen.dart  # User profile
├── models/                   # Data models
├── services/                 # Business logic
└── widgets/                  # Reusable components
```

## Usage

### Marking Attendance

1. **QR Code Method**:
   - Tap "SCAN QR CODE" on home screen
   - Grant camera permission
   - Align QR code within the scanning box
   - Attendance is automatically recorded

2. **Manual Entry Method**:
   - Tap "MANUAL ENTRY" on home screen
   - Enter full name (required)
   - Enter ID/employee code (optional)
   - Tap "SUBMIT ATTENDANCE"

### Viewing Records

- Navigate to "Records" tab
- Select date using the date picker
- View attendance status with color coding:
  - 🟢 Green: Present
  - 🟡 Yellow: Late
  - 🔴 Red: Absent

### Managing Profile

- Navigate to "Profile" tab
- View and edit personal information
- Change password
- Access app settings
- Logout from the app

## Customization

### Colors
Update the color scheme in `lib/main.dart`:

```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: const Color(0xFF00CED1), // Aqua Blue
  brightness: Brightness.light,
),
```

### Fonts
Custom fonts are configured in `pubspec.yaml`. Add your font files to the `fonts/` directory.

### Icons
Replace icons in the `assets/icons/` directory to customize the app's visual identity.

## Troubleshooting

### Common Issues

1. **Camera Permission Denied**:
   - Go to device settings
   - Grant camera permission for the app
   - Restart the app

2. **QR Scanner Not Working**:
   - Ensure camera permission is granted
   - Check if device has a camera
   - Try restarting the app

3. **Build Errors**:
   - Run `flutter clean`
   - Delete `build/` directory
   - Run `flutter pub get` again

### Performance Tips

- Use release mode for production builds
- Optimize images and assets
- Minimize unnecessary rebuilds

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

---

**Built with ❤️ using Flutter**
