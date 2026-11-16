# ShareBite

**ShareBite** is a cross-platform mobile application engineered to mitigate food insecurity and minimize food waste. The platform connects surplus food donors—including households, restaurants, event organizers, and caterers—with nearby individuals, volunteers, and verified NGOs in real time.

---

## Mission and Sustainable Development Goals

ShareBite directly addresses the challenges of food surplus mismanagement and local hunger by facilitating rapid, reliable food redistribution aligned with the United Nations Sustainable Development Goals:
- **SDG 1: No Poverty** - Alleviating economic distress through localized community food sharing.
- **SDG 2: Zero Hunger** - Delivering surplus meals to individuals and families in urgent need.
- **SDG 12: Responsible Consumption and Production** - Diverting edible surplus from landfills and supporting environmental sustainability.

---

## Implemented Features

### 1. Interactive Food Map and Proximity Discovery
- Real-time visualization of available surplus food and community meals within a **30 km radius**.
- Dynamic map markers indicating pickup points, quantities, food types, and availability schedules.
- Integrated GPS routing and location detection powered by Google Maps Platform.

### 2. Food Donation and Listing Management
- **Donate Food**: Form for donors to submit surplus meal details, package counts, preparation times, and expiration windows.
- **Share Free Food**: Community broadcast portal to publish open feast locations, community kitchens, and charitable distributions.
- **Image Attachments**: Multi-image uploads allowing donors to verify food condition and packaging integrity prior to pickup.

### 3. Public Water Facility Locator
- Crowd-sourced, verified mapping of public drinking water stations and hydration points.

### 4. Volunteer and NGO Onboarding
- **Volunteer Registration**: Community members can register to assist with localized food collection and distribution.
- **NGO Enrollment**: Formal application workflow for charitable organizations to request and receive bulk donations.

### 5. Verification and Quality Assurance
- Administrative moderation flow to evaluate donor submissions, inspect meal details, and ensure compliance with hygiene and safety standards.

### 6. Food Recycling and Biogas Redirection
- Waste diversion pipeline that routes non-consumable or expired food items to authorized composting and biogas processing facilities.

### 7. Multi-Language Localization
- Localized language support covering four languages:
  - English (`en`)
  - Hindi (`hi`)
  - Marathi (`mr`)
  - Kannada (`ka`)

### 8. Authentication and Cloud Messaging
- Secure authentication via Email/Password and Google Sign-In.
- Instant alerts and push notifications delivered through Firebase Cloud Messaging (FCM).

---

## Application Walkthrough

<table style="width: 100%;">
  <tr>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/21.png" width="120"/><br>
      <b>Splash Screen</b><br>
      Application launch and identity
    </td>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/22.png" width="120"/><br>
      <b>Onboarding</b><br>
      Platform introduction
    </td>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/29.png" width="120"/><br>
      <b>Sign Up</b><br>
      Account registration
    </td>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/23.png" width="120"/><br>
      <b>Sign In</b><br>
      Authentication screen
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/L55s6sCW/forgot.png" width="120"/><br>
      <b>Password Recovery</b><br>
      Password reset workflow
    </td>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/24.png" width="120"/><br>
      <b>Home Feed</b><br>
      Active nearby listings
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/4nkk2wt1/fooddetails.png" width="120"/><br>
      <b>Food Details</b><br>
      Timings, quantity, and route
    </td>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/Black%20bezzel%20(5).png" width="120"/><br>
      <b>Interactive Map</b><br>
      Live location pins and routes
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/31.png" width="120"/><br>
      <b>Donation Hub</b><br>
      Listing submission portal
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/Zbfht5jS/freefood.png" width="120"/><br>
      <b>Share Free Food</b><br>
      Event and meal broadcasts
    </td>
    <td align="center" width="25%">
      <img src="https://spoonshare.vercel.app/images/donation.png" width="120"/><br>
      <b>Donate Food</b><br>
      Surplus meal submission
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/xjhD8pWp/freewater.png" width="120"/><br>
      <b>Water Point</b><br>
      Public facility registry
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/YC1JX1dp/join.png" width="120"/><br>
      <b>Community Hub</b><br>
      Volunteer and NGO options
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/431dw6Rt/Volunteer.png" width="120"/><br>
      <b>Volunteer Application</b><br>
      Community courier registration
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/vmF30DKs/NGO-FORM-PAGE.png" width="120"/><br>
      <b>NGO Application</b><br>
      Organization verification
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/CL0GxNLT/Black-bezzel-3.png" width="120"/><br>
      <b>Admin Dashboard</b><br>
      Operational oversight
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/4xNpzx9W/Black-bezzel-2.png" width="120"/><br>
      <b>Quality Review</b><br>
      Safety validation checks
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/MHpr8Lwm/Black-bezzel-4.png" width="120"/><br>
      <b>Recycle Hub</b><br>
      Biogas and composting
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/GmYv7jD7/Black-bezzel-6.png" width="120"/><br>
      <b>Recycle Submission</b><br>
      Waste pickup dispatch
    </td>
    <td align="center" width="25%">
      <img src="https://i.postimg.cc/50r1T8dy/Black-bezzel-5.png" width="120"/><br>
      <b>User Profile</b><br>
      History and user preferences
    </td>
  </tr>
</table>

---

## Architecture and Technology Stack

- **Framework:** Flutter SDK (`>= 3.2.1`) and Dart SDK (`^3.2.1`)
- **State Management:** BLoC (`flutter_bloc`), Provider
- **Backend and Cloud Services:**
  - **Firebase Authentication:** Secure user management and credentials
  - **Cloud Firestore:** Real-time database for food posts, claims, user profiles, and verification status
  - **Firebase Storage:** Media storage for meal photographs and NGO documentation
  - **Firebase Cloud Messaging (FCM):** Push notification system for instantaneous donation alerts
- **Mapping and Geolocation:** Google Maps Flutter SDK, Geolocator, Geocoding
- **Android Build Infrastructure:**
  - **Gradle:** `9.5.0-bin`
  - **Android Gradle Plugin (AGP):** `9.3.1`
  - **Kotlin:** `2.4.20`
  - **compileSdk:** `36`
  - **Android NDK:** `28.2.13676358`

---

## Setup and Execution Guide

### Prerequisites
- **Flutter SDK:** `>= 3.2.1`
- **Java JDK:** JDK 17 or JDK 21
- **Android SDK:** Platform 36 (`platforms;android-36`)
- **Android NDK:** `28.2.13676358`

### 1. Environment Configuration

Ensure `android/local.properties` defines your local SDK paths:
```properties
sdk.dir=E:\\Android\\SDK
flutter.sdk=D:\\flutter
flutter.buildMode=debug
flutter.versionName=1.6.1
flutter.versionCode=5
```

Ensure `android/gradle.properties` contains required memory and NDK definitions:
```properties
org.gradle.jvmargs=-Xmx4G -Djava.net.preferIPv4Stack=true
android.useAndroidX=true
android.enableJetifier=true
flutter.installedNdkVersions=28.2.13676358
```

Provide your Google Maps API key in `android/secrets.properties`:
```properties
MAPS_API_KEY=your_google_maps_api_key_here
```

### 2. Dependency Installation
```bash
flutter pub get
```

### 3. Application Execution
```bash
# Verify attached devices or active emulators
flutter devices

# Run in debug mode
flutter run -d <device_id>
```

### 4. Build APK
```bash
# Generate standalone debug APK
flutter build apk --debug
```
The compiled binary will be located at:
```
build/app/outputs/flutter-apk/app-debug.apk
```

To install directly using ADB:
```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.spoonsharemeal/.MainActivity
```
