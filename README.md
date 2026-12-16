# CafeStock: Cafe Inventory \& Expiration Management

**CS310 Mobile Application Development – Project Step 1 Proposal**

**Sabancı University | Group 28**

**Application name:** CafeStock  
**Group number:** 28  
**Step 1 coordinator:** Eray Bahar  
**GitHub repository:** [CafeStock](https://github.com/elif-piskindemir/Cs310-Cafe-Inventory-Expiration-Management)

**Group members:**

* Umut Akın – 35291
* Eray Bahar – 35573
* Elif Pişkindemir – 34337
* Melis Atalay – 35323

## 1\. App Overview

CafeStock is a Flutter mobile application that helps independent cafes track ingredient quantities, expiration dates and storage locations (freezer, refrigerator, shelf) without relying on paper lists or memory. It addresses two everyday problems. Employees lose track of expiration dates, which leads to waste or unsafe products. Cafes also don't know precisely how much stock remains, particularly in frozen storage that is rarely checked.

The intended users are cafe owners and baristas. The app is an internal staff tool with no customer-facing component. Several staff members share one cafe inventory from their own devices, so a delivery recorded by one barista is immediately visible to everyone else.

A key design decision is batch-level tracking. For example, a cafe may have 12 L of milk, of which 5 L expire tomorrow and 7 L next week. CafeStock stores these as two separate batches instead of assigning one expiration date to the whole product.

## 2\. Core Features

|Feature|Description|
|-|-|
|Product \& inventory management|Add, edit, delete, categorize, search and filter inventory items, including their units and storage locations.|
|Expiration tracking|Track separate product batches with individual quantities and expiration dates; highlight expired and near-expiry batches.|
|Stock operations|Record deliveries, consumption, waste and adjustments while maintaining timestamped transaction histories. Consumption follows First-Expiring, First-Out (FEFO), with manual batch selection available.|
|Low-stock \& expiry alerts|Display configurable low-stock warnings and upcoming expiration alerts.|
|Inventory dashboard|Show product counts, low-stock items and expiration summaries.|
|Shared staff access|Authenticate users, provide owner-generated invitation codes, support staff membership, and synchronize inventory across devices.|

**Batch deduction policy:** Consumption automatically deducts from the earliest-expiring non-expired batch, proceeding to later batches when necessary. Staff may manually select another eligible batch. Expired batches are excluded from normal consumption and can be recorded as waste.

**Workspace access:** Owners create café workspaces and generate invitation codes. Employees sign in, enter a code, and request access. The owner approves membership before inventory access is granted. Baristas can view and update inventory and record stock operations, but cannot manage staff, invitations, or café settings. Owners have these additional administrative permissions.

**Optional features:** Local notifications, waste and consumption charts, barcode scanning, and more granular staff permissions.

## 3\. Data Requirements

The app requires a database. We will use Firebase Cloud Firestore with Firebase Authentication. No external third-party API is needed.

* **Cafes \& members:** cafe name, owner, and the list of staff with their roles.
* **Products:** name, category, unit, storage location, minimum stock threshold.
* **Batches:** product reference, quantity, expiration date, date received.
* **Stock transactions:** type (delivery, consumption, waste, adjustment), product/batch, quantity change, timestamp, and the user who made the change.

A local database such as SQLite would be simpler and would work offline, but it offers no automatic synchronization between devices. Because several staff members must see the same inventory, a cloud database is the better fit. Firestore provides local caching for viewing previously accessed inventory data during connectivity interruptions. Stock modifications requiring transactions will need an active connection to maintain inventory consistency.

## 4\. Potential Challenges

* Keeping quantities consistent when multiple employees update the same product at the same time. We plan to use Firestore transactions for this.
* Implementing FEFO batch deduction with manual overrides while maintaining accurate quantities across multiple batches.
* Computing expiration and low-stock warnings reliably and keeping the dashboard updated in real time.
* Implementing secure invitation-based workspace membership and enforcing owner/barista permissions through Firestore Security Rules.
* Designing an interface that lets busy cafe staff record stock changes in a few taps.

## 5\. Team Responsibilities

|Member|Step 1 task|
|-|-|
|Umut AKIN|App overview and core features sections|
|Melis ATALAY|Data requirements and potential challenges sections|
|Elif PISKINDEMIR|GitHub repository, README.md, Flutter .gitignore, initial commit, collaborator setup|
|Eray BAHAR|Organizing meetings, compiling the draft, team review, final PDF submission|

### Planned development ownership (will be rebalanced as the project progresses):

|Member|Main area|
|-|-|
|Melis ATALAY|Product catalog, categories, storage locations, batch entry, search and filtering|
|Umut AKIN|Stock operations (delivery, consumption, waste), quantity updates, movement history|
|Elif PISKINDEMIR|Dashboard, expiration and low-stock detection, warnings and summaries|
|Eray BAHAR|Firebase Authentication, cafe workspace and staff joining, settings|

All members write Flutter code, take part in integration and testing, and review the final submission.

\---

# Project Step 2.2 – Flutter UI Implementation

## How to Run

**Flutter version used:** Flutter 3.47.5 (Dart 3.13.4)

```bash
git clone https://github.com/elif-piskindemir/Cs310-Cafe-Inventory-Expiration-Management.git
cd Cs310-Cafe-Inventory-Expiration-Management
flutter pub get
flutter run
```

Run on an Android emulator or iOS simulator. All data is placeholder data kept in memory; Firebase integration will be added in Step 3. Login and sign-up are UI-only in this step.

## Screens

|ID|Screen|File|
|-|-|-|
|S01|Login|`lib/features/authentication/login\\\\\\\_screen.dart`|
|S02|Sign Up|`lib/features/authentication/signup\\\\\\\_screen.dart`|
|S03|Create / Join Cafe|`lib/features/authentication/create\\\\\\\_join\\\\\\\_cafe\\\\\\\_screen.dart`|
|S04|Dashboard|`lib/features/dashboard/dashboard\\\\\\\_screen.dart`|
|S05|Inventory|`lib/features/inventory/inventory\\\\\\\_screen.dart`|
|S06|Product Details|`lib/features/inventory/product\\\\\\\_details\\\\\\\_screen.dart`|
|S07|Add / Edit Product|`lib/features/inventory/add\\\\\\\_edit\\\\\\\_product\\\\\\\_screen.dart`|
|S08|Add Batch|`lib/features/stock/add\\\\\\\_batch\\\\\\\_screen.dart`|
|S09|Consume Stock (FEFO)|`lib/features/stock/consume\\\\\\\_stock\\\\\\\_screen.dart`|
|S10|Waste / Adjust|`lib/features/stock/waste\\\\\\\_adjust\\\\\\\_screen.dart`|
|S11|Transaction History|`lib/features/stock/transaction\\\\\\\_history\\\\\\\_screen.dart`|
|S12|Alerts|`lib/features/alerts/alerts\\\\\\\_screen.dart`|
|S13|Staff Management|`lib/features/staff/staff\\\\\\\_management\\\\\\\_screen.dart`|
|S14|Cafe Settings|`lib/features/staff/cafe\\\\\\\_settings\\\\\\\_screen.dart`|

## Project Structure

```
lib/
├── main.dart              App entry point
├── navigation/            Routes and bottom navigation shell
├── theme/                 Shared colors, spacing and theme
└── features/
    ├── authentication/    S01–S03
    ├── dashboard/         S04
    ├── inventory/         S05–S07
    ├── stock/             S08–S11 and shared stock data (FEFO)
    ├── alerts/            S12
    └── staff/             S13–S14
```


---

# Project Step 3 – Data Integration and Core Functionality

## Technologies

- Flutter & Dart
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Provider
- SharedPreferences

## How to Run

### Development Environment

- Flutter SDK: 3.47.9
- Dart SDK: 3.13.7
- IDE: Android Studio
- Target Platform: Android

1. Clone the GitHub repository.
2. Open the project in Android Studio.
3. Start an Android emulator.
4. Run the following commands:

```bash
flutter pub get
flutter run
```

The Firebase configuration files are included in the repository.
No additional Firebase setup is required to run the configured Android app.

## Firebase Configuration

- Firebase Project ID: `cafestock-group28`
- Authentication: Email and Password
- Database: Cloud Firestore
- Security Rules: `firestore.rules`
- Firebase Configuration: `lib/firebase_options.dart`

Android configuration is completed. Other platforms require additional configuration and testing.

## Firestore Database Structure

The planned database structure is:

```text
users/
  {userId}

cafes/
  {cafeId}
    members/
      {userId}
    products/
      {productId}
    batches/
      {batchId}
    transactions/
      {transactionId}
```

Each cafe has its own inventory and stock records.
Access is restricted through Firebase Authentication
and Firestore Security Rules.

## State Management

Provider is used to manage authentication, cafe workspaces,
and stock data across related screens.

StreamBuilder is used to display real-time product data.

Data flow:

Firestore → Services → Models → Provider / StreamBuilder → UI

## SharedPreferences

The selected alert filter on the S12 Alerts screen
is saved using SharedPreferences.

Available filters:

- All
- Expired
- Expiring
- Low Stock

The selected filter is restored when the application
is reopened.

## Dashboard and Alerts Integration

- Real-time product data from Firestore using StreamBuilder.
- Real-time batch data through StockProvider.
- Dynamic total product, low stock, expired and expiring batch counts.
- Loading, empty and error states with retry functionality.
- Persistent alert filtering using SharedPreferences.
- Dynamic Stock Watchlist based on actual inventory data.
- Removable watchlist cards without deleting Firestore products.

## Step 3 Team Responsibilities

| Member | Responsibilities |
|---|---|
| Eray Bahar | Firebase Authentication, AuthProvider, cafe creation and joining |
| Melis Atalay | Product models and Firestore CRUD operations (S05–S07) |
| Umut Akın | Batch CRUD, StockProvider and transaction history (S08–S11) |
| Elif Pişkindemir | Firebase infrastructure, Firestore structure, security rules, SharedPreferences, Dashboard (S04) and Alerts (S12) data integration |




