# ShareBite (`spoonshare`)

**ShareBite** (*"Nourishing lives, creating smiles"* / *"Meals of Grace"*) is a cross-platform Flutter and Firebase mobile application built to reduce food waste, combat local hunger, map free drinking water stations, and enable doorstep recycling pickups—currently scoped to **Bengaluru, India**.

The platform brings together **Individuals**, **Volunteers**, **NGOs**, and **Admins** in real time through role-based dashboards, interactive geolocation discovery, meal request workflows, verification pipelines, and multilingual support.

---

## Table of Contents

1. [Mission & UN SDG Alignment](#mission--un-sdg-alignment)
2. [User Roles & Navigation Architecture](#user-roles--navigation-architecture)
3. [Implemented Features](#implemented-features)
   - [Launch, Localization & Onboarding](#1-launch-localization--onboarding)
   - [Authentication & Session Management](#2-authentication--session-management)
   - [Home Feed: Food & Items Discovery](#3-home-feed-food--items-discovery)
   - [Interactive Bengaluru Map](#4-interactive-bengaluru-map)
   - [Meal Details & Request-to-Collection Lifecycle](#5-meal-details--request-to-collection-lifecycle)
   - [Give / Donate Hub (Food, Free Meals & Water)](#6-give--donate-hub-food-free-meals--water)
   - [NGO Onboarding, Verification & Operations](#7-ngo-onboarding-verification--operations)
   - [Volunteer Onboarding, Verification & Dashboard](#8-volunteer-onboarding-verification--dashboard)
   - [Admin Moderation & Operations Dashboard](#9-admin-moderation--operations-dashboard)
   - [Doorstep Recycling & Item Pickups](#10-doorstep-recycling--item-pickups)
   - [User Profile, Activity & Settings](#11-user-profile-activity--settings)
   - [Location Services, Address Picker & Push Notifications](#12-location-services-address-picker--push-notifications)
4. [Firestore Data Model & Storage Structure](#firestore-data-model--storage-structure)
5. [Application Walkthrough](#application-walkthrough)
6. [Architecture & Tech Stack](#architecture--tech-stack)
7. [Project Structure](#project-structure)
8. [Setup & Build Guide](#setup--build-guide)
9. [License](#license)

---

## Mission & UN SDG Alignment

ShareBite addresses surplus food redistribution, community hydration, and waste diversion aligned with the United Nations Sustainable Development Goals:
- **SDG 1 — No Poverty:** Localized community sharing of meals, household items, and essentials.
- **SDG 2 — Zero Hunger:** Connecting surplus food from donors, events, and community kitchens with nearby individuals and verified NGOs.
- **SDG 12 — Responsible Consumption & Production:** Redirecting recyclables (paper, plastic, e-waste, textiles, batteries, organic waste, furniture) away from landfills through scheduled pickups.

---

## User Roles & Navigation Architecture

The app uses a 5-tab bottom navigation bar (`MainBottomNav` backed by `MainBottomNavBloc`) with role-aware routing on the second tab:

| Tab | Icon / Label | Target Screen by Role |
| :--- | :--- | :--- |
| **1** | **Home** | `HomePage` (Food / Items feed + floating **Map** button) |
| **2** | **Join** (`Individual`) / **Dashboard** (other roles) | • `Individual` → `DashboardPage` (Join as Volunteer / Join as NGO)<br>• `Volunteer` → `VolunteerHomeScreen`<br>• `NGO` → `NGOHomeScreen` (verified gate + NGO tools)<br>• `Admin` → `AdminHomeScreen` |
| **3** | **Donate** | `DonatePage` (Donate Food / Share Free Food / Share a Water Stall) |
| **4** | **Recycle** | `RecycleScreen` (Category overview + Request Pickup + My Pickups) |
| **5** | **Profile** | `UserProfileScreen` (Profile editing, Language, My Activity, Settings, Logout) |

---

## Implemented Features

### 1. Launch, Localization & Onboarding
- **Splash Screen (`SplashScreen`)**: Animated brand intro (`ShareBite`) that checks `LanguageProvider.hasChosenLanguage` to route first-time users to `LanguageSelectionScreen` and returning users to `HomeScreen`.
- **Multi-Language Support (`AppLocalization`, `LanguageProvider`, `LanguageMenu`)**:
  - Supported locales: **English** (`en_US`), **Kannada** (`ka_KA`), **Hindi** (`hi_HI`), and **Marathi** (`mr_MR`), backed by JSON translation files in `assets/lang/` with automatic English fallback (`tr()`).
  - Switchable anytime from `Onboarding`, `UserProfileScreen`, and `SettingPage`.
- **Onboarding (`Onboarding`)**: Introduces the four pillars (*Share food*, *Find water*, *Recycle*, *Donate*) with **Create Account** and **Log In** actions.

### 2. Authentication & Session Management
- **Email/Password Sign-Up (`SignUpScreen` / `SignUpController`)**: Validates full name, email, 10-digit phone number, and password (`>= 6` chars + confirmation), creates the user document in `users/{uid}` with default `role: "Individual"`, sends a Firebase email verification link, and caches session fields in `SharedPreferences`.
- **Email/Password Sign-In (`SignInScreen` / `SignInController`)**: Authenticates via Firebase Auth and syncs `fullName`, `contactNumber`, `profileImageUrl`, `role`, and `organisation` from Firestore to `SharedPreferences`.
- **Google Sign-In**: Supported on both Sign-In and Sign-Up screens via `google_sign_in` + `GoogleAuthProvider`.
- **Password Recovery (`ForgotPasswordScreen` / `ForgotPasswordService`)**: Sends Firebase password reset emails with confirmation state.
- **Sign Out (`AuthService`)**: Clears `SharedPreferences`, signs out of Firebase Auth, and resets navigation to `SignInScreen`.

### 3. Home Feed: Food & Items Discovery
- **Pickup Area Selector (`HomePage`)**: Displays the active locality in the header. Users can switch between **live GPS** (via `Geolocator` + reverse geocoding) and a **manual Bengaluru pickup area** persisted in `SharedPreferences` (`setManualLocation`). Falls back to Bengaluru (`12.9716, 77.5946`) if GPS is unavailable.
- **Verified Volunteer Header Badge**: Automatically queries `volunteers` by `userId` and `email`; if an entry has `verified == true`, displays a green **Volunteer** pill in the header that opens a confirmation sheet naming the approving NGO.
- **Food / Items Mode Switch**:
  - **Food Mode**:
    - Real-time search across venue, food type, host name, and address.
    - Filter chips: `All`, `Veg`, `Non-Veg`, and `Saved`.
    - **Donate food** call-to-action banner.
    - **Near By Available Foods (`NearbyFoodCard`)**: Active, non-closed listings in `food/sharedfood/foodData` within a **30 km radius** whose end date/time (`toDate` + `toTime`) has not passed.
    - **Past Free Foods (`PastFoodCard`)**: Recently ended listings within 30 km rendered with a grayscale image treatment and an `Ended` pill.
    - **Save & Share (`SavedStore`, `FoodTile`)**: Local on-device bookmarking (heart icon persisted in `SharedPreferences`) and rich native sharing (`share_plus`) including image download, timings, address, and a Google Maps directions URL.
  - **Items Mode (`RecycleFeed`)**:
    - Horizontal category chips (`All` + all 10 recycling categories).
    - **Have items to give?** banner linking directly to `RecyclePickupScreen`.
    - Lists pending item/recycling pickup requests (`recycle_requests` with `status == 'pending'`) within **30 km**, sorted nearest-first, displaying privacy-safe details (first name only, no phone number) and a detail bottom sheet.

### 4. Interactive Bengaluru Map
- Accessible from the floating **Map** pill on the Home tab (`MapsWidget`).
- Bounded to the Bengaluru metro area (`bengaluruBounds`: SW `12.70, 77.35` to NE `13.25, 77.90`) with a custom clean Google Maps basemap style hiding commercial POI clutter.
- **Toggleable Marker Layers**:
  - **Food** (`marker_icon.png`): Active, unclosed shared meals (`food/sharedfood/foodData`) — tapping the info window opens `FoodDetailsScreen`.
  - **NGOs** (`ngo_marker.png`): Verified NGOs (`ngos` where `verified == true`).
  - **Water** (`water.png`): Verified public drinking water stations (`water/sharedWater/waterData` where `verified == true`) — tapping the info window opens `WaterDetailsScreen`.
- Includes a **recenter** control and a `"Showing Bengaluru"` indicator when live GPS is outside Bengaluru.

### 5. Meal Details & Request-to-Collection Lifecycle
- **Food Details (`FoodDetailsScreen`)**: Displays meal photo, venue, veg/non-veg indicator, host name, availability window, address, and a pinned **Get directions** button launching Google Maps navigation.
- **Meal Request Flow (`RequestService` & `RequestSection`)**:
  - Requests are stored at `food/sharedfood/foodData/{foodId}/requests/{requesterUid}` and mirrored to `users/{requesterUid}/requests/{foodId}` via atomic Firestore batches.
  - **Visitor Actions**:
    - *Request this meal* → creates a `pending` request with requester name and phone.
    - Cancel a `pending` request or remove a `declined` request.
    - Tracks live status transitions: `pending` → `accepted` → `collected` (or `declined`).
  - **Host / NGO / Admin Management (`RequestService.canManage`)**:
    - Hosts (post creator) as well as `NGO` and `Admin` accounts see the incoming **Requests** inbox on the meal page.
    - View requester name and tap their phone number to call (`tel:`).
    - **Accept** or **Decline** pending requests, and **Mark as collected** once handed over.
    - **Close this post** / **Reopen this post** (`closed: true/false`) to hide or restore visibility on the Home feed and Map.
- **Water Details (`WaterDetailsScreen`)**: Displays water station photo, venue, contributor, address, and **Get directions** button.

### 6. Give / Donate Hub (Food, Free Meals & Water)
Accessible from Tab 3 (`DonatePage`), offering three submission flows (each navigating to an animated `ThankYouScreen` on success):
1. **Donate Food (`DonateFoodScreen`)**:
   - Intended for surplus food to be verified and collected by an NGO.
   - Captures photo, pickup venue, Bengaluru address + `GeoPoint`, food life, description, meal count/quantity, pickup date, pickup time till, and food type (`veg`, `nonveg`, `both`).
   - Writes to `food/donatefood/foodData` with `verified: false`.
2. **Share Free Food (`ShareFoodScreen`)**:
   - Intended for open community meals, langars, or immediate giveaways.
   - Captures photo, venue, Bengaluru address + `GeoPoint`, start date/time (`date`, `time`), end date/time (`toDate`, `toTime` — validated to be after start time), and food type (`veg`, `nonveg`, `both`).
   - Writes directly to `food/sharedfood/foodData` so the meal appears live on the Home feed and Map immediately.
3. **Share a Water Stall (`ShareWaterScreen`)**:
   - Captures photo, venue, and Bengaluru address + `GeoPoint`.
   - Writes to `water/sharedWater/waterData` with `verified: false` for verification before appearing on the Map.

> **Photo Upload Resilience (`uploadPhoto` in `lib/widgets/form_kit.dart`)**: Attempts Firebase Storage upload with a 20-second timeout and automatically falls back to storing an inline base64 `data:image/jpeg` string in Firestore (up to 600 KB) if Firebase Storage is unreachable or disabled.

### 7. NGO Onboarding, Verification & Operations
- **NGO Registration (`NGOFormScreen`)**:
  - Accessible from the **Join** tab (`DashboardPage` → *Join as NGO*) or Admin **Add NGO**.
  - Captures NGO logo (`ngo/` in Storage), NGO name, registration number (`ngoNo`), 10-digit mobile, email, NGO type (`Food Donation`, `Charity`, `Prefer not to say`), incorporation date, description, and Bengaluru address + `GeoPoint`.
  - Creates a document in `ngos` with `verified: false`, and updates the current user's Firestore doc and `SharedPreferences` to `role: 'NGO'` and `organisation: <ngoName>`.
- **Verification Gate (`NGOHomeScreen`)**:
  - Queries `ngos` by `ngoName`.
  - **Unverified / Unlinked state**: Shows a *"Waiting for verification"* (or *"No NGO linked yet"*) notice along with submitted NGO contact/address details. Operational tools remain locked until an Admin sets `verified: true`.
  - **Verified state**: Unlocks three core NGO modules:
    1. **Verify Donated Free Food (`lib/screens/ngo/verify_donated_food.dart`)**: Streams unverified donations (`food/donatefood/foodData` where `verified == false`) within **30 km** of the NGO's position, sorted nearest-first. Lets the NGO inspect full food details, timings, and photo, then **Verify** (`verified: true`) or **Don't Verify** (deletes record).
    2. **Volunteer Management (`VolunteerManageScreen`)**:
       - **Verify Volunteer (`verifyVolunteer` / `VolunteerList(verified: false)`)**: Lists pending volunteer applicants scoped to the NGO's `organisation` name. In `VolunteerDetails`, NGOs can inspect applicant profile fields, tap to call (`tel:`), **Approve volunteer** (`verified: true`), or **Decline request** (deletes record).
       - **Add Volunteer**: Opens `VolunteerFormScreen`.
       - **See All Verified Volunteers (`allVolunteer` / `VolunteerList(verified: true)`)**: Lists approved volunteers for that NGO with click-to-call and **Remove volunteer** (deletes record).
    3. **NGO Information Management (`NGOProfileScreen`)**: Allows the NGO to update its logo, mobile number, email, type, incorporation date, description, and address (NGO name is read-only; admin `verified` flag cannot be altered here).

### 8. Volunteer Onboarding, Verification & Dashboard
- **Volunteer Application (`VolunteerFormScreen`)**:
  - Accessible from the **Join** tab (`DashboardPage` → *Join as Volunteer*), the Profile tab's *"Help deliver meals / Become A Volunteer"* card (for `Individual` users), and NGO **Add Volunteer**.
  - Pre-fills name, phone, and email from `UserProfile`.
  - Collects gender, birthday, occupation, address, and target NGO via a searchable bottom sheet (`_NgoSheet`) that merges Firestore-registered `ngos` with 7 pre-configured Bengaluru organizations (`bengaluruNgos` in `lib/utils/bengaluru_ngos.dart`: *Akshaya Patra Foundation*, *Robin Hood Army*, *Hasiru Dala*, *Parikrama Humanity Foundation*, *Karunashraya*, *Samarthanam Trust for the Disabled*, *Sparsha Trust*).
  - Submits to `volunteers` with `userId` and `verified: false` for the chosen NGO to review.
- **Volunteer Status Recognition**:
  - Once approved (`verified: true`) by the NGO, the user automatically receives the green **Volunteer** verified badge on `HomePage`.
- **Volunteer Dashboard (`VolunteerHomeScreen`)**:
  - Shown on Tab 2 for users whose `users.role` is `'Volunteer'`, providing quick navigation cards for:
    - *Share surplus food* (`ShareFoodScreen`)
    - *Donate to an NGO* (`DonateFoodScreen`)
    - *Share water* (`ShareWaterScreen`)
    - *My requests* (`MyRequestsScreen`)
    - *My posts* (`MyPostsScreen`)

### 9. Admin Moderation & Operations Dashboard
Shown on Tab 2 (`AdminHomeScreen`) for users with `role == 'Admin'`:
1. **Verify Donated Free Food (`lib/screens/admin/verify_donated_food.dart`)**: Reviews all unverified donations in `food/donatefood/foodData` sorted nearest-first by distance; supports **Verify** (`verified: true`) and **Don't Verify** (delete).
2. **Recycle Pickups (`VerifyRecycleFood`)**:
   - 3-tab operational queue (`Pending`, `Scheduled`, `Done`) streaming `recycle_requests` sorted by pickup date.
   - Displays selected categories, weight bracket, requester name, scheduled date/slot, address, notes, and a clickable phone number (`tel:`).
   - Supports **Decline** (`rejected`), **Schedule** (`scheduled`), and **Mark as collected** (`completed`).
3. **NGO Management (`NGOManageScreen`)**:
   - **Verify NGO (`verifyNGO` / `NgoList(verified: false)`)**: Inspects pending NGO applications (email, mobile, type, incorporation date, about, address) and lets Admins **Approve NGO** (`verified: true`) or **Decline NGO** (delete).
   - **Add NGO**: Opens `NGOFormScreen`.
   - **See All Verified NGO (`AllNGOScreen` / `NgoList(verified: true)`)**: Lists verified NGOs and allows **Remove NGO** (delete).
4. **Admin Information Management**: Opens `UserProfileScreen` for the admin account.

*(Note: `lib/screens/admin/verfy_shared_water.dart` also provides a `VerifySharedWater` moderation screen for `water/sharedWater/waterData`, though it is not currently linked from `AdminHomeScreen`.)*

### 10. Doorstep Recycling & Item Pickups
- **Recycle Hub (`RecycleScreen`)**: Explains the 3-step pickup process (*Tell us what you have* → *We collect it* → *It gets recycled*), links to **My pickups**, and displays all **10 collectible categories** (`recycleCategories` in `lib/screens/recycle/recycle_data.dart`):
  - Paper & cardboard, Plastic, Glass, Metal & cans, E-waste, Clothes & textiles, Batteries, Food & garden waste, Furniture & bulky, and Something else.
- **Request a Pickup (`RecyclePickupScreen`)**:
  - Multi-select category chips, approximate weight bracket (`Under 5 kg`, `5 – 20 kg`, `20 – 50 kg`, `Over 50 kg`), notes (required if *Something else* is selected), optional photo, Bengaluru `AddressPicker`, 10-digit phone number, pickup date, and time slot (`Morning, 9 am – 12 pm`, `Afternoon, 12 pm – 4 pm`, `Evening, 4 pm – 7 pm`).
  - Writes to `recycle_requests` with `status: 'pending'`.
- **My Pickups (`MyPickupsScreen`)**:
  - Streams the signed-in user's `recycle_requests` sorted newest-first, showing status chips (`Pending`, `Scheduled`, `Collected`, `Declined`, `Cancelled`) and allowing cancellation of `pending` requests.

### 11. User Profile, Activity & Settings
- **Profile (`UserProfileScreen`)**:
  - Avatar upload via `image_picker` with Android SDK-aware runtime permissions (`Permission.storage` for SDK `<= 32`, `Permission.photos` + `Permission.notification` for SDK `> 32`) uploaded to `users/profileImages/profile_{uid}.jpg`.
  - Inline edit mode for Full Name and 10-digit Contact Number (email is read-only).
  - Inline language switcher (`LanguageMenu`), Organisation & Role card, and (for `Individual` users) a *Become A Volunteer* promo card.
- **My Activity (`MyRequestsScreen` & `MyPostsScreen` in `lib/screens/profile/my_activity.dart`)**:
  - **My requests**: Lists meals the user requested (from `users/{uid}/requests`) with status chips (`Pending`, `Accepted`, `Collected`, `Declined`); tapping opens the live `FoodDetailsScreen`.
  - **My posts**: Lists meals shared by the user (`food/sharedfood/foodData` where `userId == uid`) with `Live` / `Closed` status chips; tapping opens `FoodDetailsScreen` to manage incoming requests or close/reopen the post.
- **Settings (`SettingPage`)**: Language switcher, Change Password (`ForgotPasswordScreen`), Help & Support (`mailto:spoonshare7@gmail.com`), Report a Problem (Google Form), Privacy Policy link, and Logout confirmation.

### 12. Location Services, Address Picker & Push Notifications
- **Bengaluru-Scoped Address Picker (`AddressPicker` & `MapPickScreen` in `lib/widgets/address_picker.dart`)**:
  - **Type-ahead search**: Queries **Photon / OpenStreetMap** (`photon.komoot.io/api/`) constrained to Bengaluru's bounding box (`77.35,12.70,77.90,13.25`), with device geocoder fallback (`locationFromAddress`).
  - **My location**: Uses live GPS validated against `inBengaluru()` (within 60 km of Bengaluru center) and reverse-geocodes the address.
  - **Pick on map**: Opens `MapPickScreen` (pin drop locked to `bengaluruBounds`).
  - *(Legacy Google Places `PlaceApi` / `AutoComplete` in `lib/widgets/auto_complete.dart` also remains in the codebase reading `PLACES_API_KEY` via `--dart-define-from-file=env.json`.)*
- **Push Notifications (`NotificationServices`)**:
  - Initializes Firebase Cloud Messaging (`firebase_messaging`) and `flutter_local_notifications` in `main.dart`, requests notification permissions, logs the FCM device token, and renders foreground Android/iOS notifications.

---

## Firestore Data Model & Storage Structure

### Cloud Firestore Collections

| Collection / Path | Purpose | Key Fields |
| :--- | :--- | :--- |
| `users/{uid}` | User accounts & roles | `fullName`, `email`, `contactNumber`, `profileImageUrl`, `role` (`Individual`, `Volunteer`, `NGO`, `Admin`), `organisation` |
| `users/{uid}/requests/{foodId}` | Mirrored meal requests for *My requests* | `foodId`, `venue`, `status`, `imageUrl`, `address`, `hostName`, `createdAt` |
| `food/sharedfood/foodData/{foodId}` | Live community free meals | `userId`, `fullName`, `imageUrl`, `venue`, `address`, `location` (`GeoPoint`), `foodType`, `date`, `time`, `toDate`, `toTime`, `closed`, `timestamp` |
| `food/sharedfood/foodData/{foodId}/requests/{requesterUid}` | Incoming meal requests per post | `foodId`, `venue`, `status` (`pending`, `accepted`, `declined`, `collected`), `requesterId`, `name`, `phone`, `createdAt` |
| `food/donatefood/foodData/{docId}` | Surplus food donations for NGO verification | `userId`, `fullName`, `pickup`, `address`, `image`, `location` (`GeoPoint`), `foodlife`, `fooddescription`, `foodquantity`, `foodType`, `date`, `toTime`, `verified`, `timestamp` |
| `water/sharedWater/waterData/{docId}` | Public drinking water stations | `userId`, `fullName`, `imageUrl`, `venue`, `address`, `location` (`GeoPoint`), `verified`, `timestamp` |
| `ngos/{ngoId}` | Registered NGOs | `ngoName`, `ngoNo`, `mobileNo`, `email`, `ngoImage`, `type`, `incorporationDay`, `description`, `address`, `location` (`GeoPoint`), `verified` |
| `volunteers/{volunteerId}` | Volunteer applications & verified roster | `fullName`, `mobileNo`, `email`, `gender`, `birthday`, `occupation`, `address`, `ngo`, `userId`, `verified` |
| `recycle_requests/{requestId}` | Doorstep recycling pickup requests | `userId`, `fullName`, `phone`, `categories`, `weight`, `notes`, `imageUrl`, `address`, `location` (`GeoPoint`), `date`, `slot`, `status` (`pending`, `scheduled`, `completed`, `rejected`, `cancelled`), `timestamp` |

### Firebase Storage Paths
- `food/donate_food/...` — Donated food photos
- `food/share_food/...` — Shared meal photos
- `water/share_water/...` — Water station photos
- `ngo/...` — NGO logos
- `recycle/...` — Recycling item photos
- `users/profileImages/profile_{uid}.jpg` — User profile avatars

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

## Architecture & Tech Stack

- **Framework & SDK:** Flutter (`sdk: '>=3.2.1 <4.0.0'`), App Version `1.6.1+5`
- **State Management:** `flutter_bloc` (`MainBottomNavBloc`), `provider` (`LanguageProvider`)
- **Design System (`lib/utils/ds.dart`):** Material 3 with saffron (`#F59E0B` / `#D97706`) on warm paper (`#FFFBF5`), leaf green (`#16A34A`), chili red (`#DC2626`), and `Urbanist` / `PlusJakartaSans` typography
- **Backend & Cloud (Firebase — `firebase.json` project `sharebite-app-2026`):**
  - `firebase_auth` & `google_sign_in` — Authentication
  - `cloud_firestore` — Real-time database
  - `firebase_storage` — Photo and logo storage (with base64 Firestore fallback)
  - `firebase_messaging` & `flutter_local_notifications` — Push & local notifications
  - Firebase Crashlytics, Performance, and Analytics (Android Gradle dependencies)
- **Maps, Location & Search:**
  - `google_maps_flutter`, `geolocator`, `location`, `geocoding`
  - Photon / OpenStreetMap (`photon.komoot.io`) for Bengaluru type-ahead address search
- **Utilities:** `shared_preferences`, `image_picker`, `permission_handler`, `device_info_plus`, `url_launcher`, `share_plus`, `intl`, `flutter_screenutil`, `http`, `uuid`
- **Android Build Configuration:**
  - **Application ID / Namespace:** `com.spoonsharemeal`
  - **Gradle Wrapper:** `9.5.0-all`
  - **Android Gradle Plugin (AGP):** `9.3.1`
  - **Kotlin Gradle Plugin:** `2.4.20`
  - **Java Compatibility:** Java 17 (with `coreLibraryDesugaringEnabled true`)
  - **`compileSdk`:** `36` | **`targetSdkVersion`:** `34`

---

## Project Structure

```text
SpoonShare/
├── assets/
│   ├── fonts/                  # Urbanist, PlusJakartaSans, Lora, DM Sans
│   ├── icons/                  # Filled & outlined SVG navigation icons
│   ├── images/                 # Logos, onboarding art, map markers (food, NGO, water)
│   └── lang/                   # en.json, hi.json, mr.json, ka.json
├── android/                    # Android native project, Gradle 9.5.0, signing & secrets templates
├── ios/                        # iOS runner project
├── public/                     # Firebase Hosting static assets
├── web/                        # Flutter web manifest & icons
├── lib/
│   ├── main.dart               # App entry, Firebase init, Localization, DS theme
│   ├── firebase_options.dart   # FlutterFire configuration
│   ├── splash_screen.dart      # Launch screen & first-run language routing
│   ├── onboarding.dart         # Intro & auth entry
│   ├── common_blocs/           # Shared BLoC providers
│   ├── constants/              # Colors, constants, image paths
│   ├── controllers/auth/       # SignInController & SignUpController
│   ├── l10n/                   # AppLocalization loader & delegate
│   ├── models/users/user.dart  # UserProfile singleton (Firestore + SharedPreferences)
│   ├── services/               # AuthService, RequestService, NotificationServices,
│   │                           # LanguageProvider, ForgotPasswordService
│   ├── utils/                  # DS theme/tokens, Bengaluru bounds & NGO list,
│   │                           # label_keys, location helpers
│   ├── widgets/                # AddressPicker, MapsWidget, RequestSection, FoodTile,
│   │                           # NearbyFoodCard, PastFoodCard, RecycleFeed, FormKit, etc.
│   └── screens/
│       ├── language_selection.dart
│       ├── auth/               # SignIn, SignUp, ForgotPassword
│       ├── main_bottom_nav/    # 5-tab navigation shell & BLoC
│       ├── home/               # HomeScreen, HomePage (Food & Items modes)
│       ├── fooddetails/        # FoodDetailsScreen, WaterDetailsScreen
│       ├── donate/             # DonatePage, DonateFood, ShareFood, ShareWater, ThankYou
│       ├── dashboard/          # DashboardPage (Join tab) & DashboardHomePage
│       ├── ngo/                # NGOForm, NGOHome, NGOProfile, VerifyDonatedFood,
│       │                       # VolunteerManagement & volunteer/{all,verify,views}
│       ├── volunteer/          # VolunteerFormScreen, VolunteerHomeScreen
│       ├── admin/              # AdminHome, NGOManagement, VerifyNGO, AllNGOs,
│       │                       # VerifyDonatedFood, VerifyRecycleFood, VerifySharedWater
│       ├── recycle/            # RecycleScreen, RecyclePickupScreen, MyPickups, recycle_data
│       └── profile/            # UserProfileScreen, MyRequestsScreen, MyPostsScreen, SettingPage
├── env.example.json            # Template for PLACES_API_KEY dart-define
├── firebase.json               # Firebase Hosting & FlutterFire config
└── pubspec.yaml                # Dependencies & assets
```

---

## Setup & Build Guide

### Prerequisites
- **Flutter SDK:** `>= 3.2.1 < 4.0.0`
- **Java JDK:** JDK 17
- **Android SDK:** Platform 36 (`compileSdk 36`, `targetSdkVersion 34`)

### 1. Environment & Secrets Configuration

1. **Dart Defines (`env.json`)** — copy `env.example.json` to `env.json` if using legacy `PlaceApi`:
   ```json
   {
     "PLACES_API_KEY": "your-google-places-api-key"
   }
   ```

2. **Google Maps API Key (`android/secrets.properties`)** — copy `android/secrets.properties.example`:
   ```properties
   MAPS_API_KEY=your-google-maps-api-key
   ```

3. **Local SDK Paths (`android/local.properties`)**:
   ```properties
   sdk.dir=E:\\Android\\SDK
   flutter.sdk=D:\\flutter
   flutter.buildMode=debug
   flutter.versionName=1.6.1
   flutter.versionCode=5
   ```

4. **Release Signing (`android/key.properties`, optional for release builds)** — copy `android/key.properties.example`:
   ```properties
   storeFile=../keystore.jks
   storePassword=your-store-password
   keyAlias=your-key-alias
   keyPassword=your-key-password
   ```

5. **Firebase Config**: Ensure `android/app/google-services.json` and `lib/firebase_options.dart` match your Firebase project (`sharebite-app-2026` by default).

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run the Application
```bash
# Check connected devices or emulators
flutter devices

# Run in debug mode (with optional dart-define-from-file)
flutter run --dart-define-from-file=env.json
```

### 4. Build APK
```bash
# Debug APK
flutter build apk --debug

# Release APK (requires android/key.properties)
flutter build apk --release
```

Output path:
```text
build/app/outputs/flutter-apk/app-debug.apk
```

Install and launch via ADB:
```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.spoonsharemeal/.MainActivity
```

---

## License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) for details.
