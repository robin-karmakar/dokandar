# 🏪 Dokandar

**Dokandar** is a mobile shop management application built with Flutter and Firebase, designed for small and medium business owners to digitize their daily operations — tracking sales, managing inventory, monitoring expenses, and generating digital receipts, all from their smartphone.

---

## 📱 Overview

Small shop owners often manage their entire business using paper notebooks — tracking daily sales, expenses, and stock manually. **Dokandar** solves this by providing a simple, mobile-first point-of-sale (POS) and business management system that works even without a stable internet connection.

---

## 📱 Download APK

Download and install the latest version of **Dokandar** on your Android device.

**Latest Version: v2.0.0**

[![Download APK](https://img.shields.io/badge/Download%20APK-v2.0.0-brightgreen?style=for-the-badge&logo=android)](https://github.com/robin-karmakar/dokandar/releases/latest/download/app-release.apk)

[View All Releases](https://github.com/robin-karmakar/dokandar/releases)

### ✨ What's New in v2.0.0

- Redesigned and polished user interface.
- Improved security and authentication.
- Enhanced profile screen.
- Bug fixes and performance improvements.

---
## ✨ Key Features

### Authentication & Security
- Email-based sign up and login (Firebase Authentication)
- Mandatory email verification with a 6-digit code before app access
- Three-step password reset: email, 6-digit code, new password
- Codes expire in 10 minutes, work only once, and are rate limited
- Secure password change with re-authentication
- Full account and data deletion

### Shop Profile
- Editable shop name, owner name, address, and phone number
- Profile information reflected on generated receipts

### Product & Inventory Management
- Add, edit, and delete products
- Barcode-linked product records
- Real-time stock tracking with automatic deduction on sale
- Low-stock warning alerts

### Point of Sale (POS)
- Barcode scanning (`mobile_scanner`) to add products to cart
- Product search as an alternative to scanning
- Adjustable quantities, discounts, and payment method selection (Cash/Card)
- Sequential invoice numbering
- Automatic inventory deduction after each completed sale

### Digital Receipts
- Auto-generated, professionally styled receipts (torn-paper design)
- Shop details, itemized product list, totals, and barcode
- PDF export for printing or sharing (80mm thermal receipt format)

### Dashboard & Reporting
- Real-time daily summary — items sold, revenue, expenses, and net amount (revenue minus expenses)
- Complete sales history (searchable, filterable by date)
- Complete expense history with categorized tracking

### Offline Support
- Sales, product updates, and expense entries remain available during temporary network interruptions
- Firestore's local cache keeps the app responsive without a live connection
- Pending changes automatically synchronize with the server once connectivity is restored
- Sign up, email verification, and password reset need an internet connection

### Modern UI/UX
- Bottom navigation with dedicated tabs: Home, Products, History, Profile
- Raised center **New Sale** button for quick sale entry
- Curved green headers and soft wave backgrounds
- Clean, consistent Material Design 3 interface

---

## 🛠️ Tech Stack

| Category | Technology |
|---|---|
| Framework | Flutter (Dart) |
| Backend / Database | Firebase Cloud Firestore |
| Authentication | Firebase Authentication |
| Barcode Scanning | `mobile_scanner` |
| PDF Generation | `pdf`, `printing` |
| Barcode Rendering | `barcode_widget` |
| Date Formatting | `intl` |
| State Management | `setState`, `StreamBuilder`, `FutureBuilder` |
| HTTP Requests | `http` |
| OTP Server | Node.js serverless functions on Vercel |
| OTP Emails | Firebase Admin SDK, Nodemailer (Gmail SMTP) |

---

## 🏗️ Architecture

```text
                     User
                      │
                      ▼
              Flutter Mobile UI
        (Screens, Widgets, Navigation)
                      │
                      ▼
               Services Layer
        (AuthService, FirestoreService, OtpService)
                      │
        ┌─────────────┴─────────────┐
        ▼                           ▼
Firebase Authentication      Cloud Firestore
   (Login / Signup)                 │
                                     ▼
                          Shop Data (per user)
                     ┌───────┬───────┬─────────┐
                     ▼       ▼       ▼         ▼
                 Products  Invoices  Expenses  Profile


   OtpService ──► OTP Server (Vercel) ──► Gmail (6-digit code)
                          │
                          └──► Firebase Admin (verify email, reset password)
```

Each shop's data is isolated by the authenticated user's UID, so every business using the app only ever sees and modifies its own data.

---

## 📂 Project Structure

```
lib/
├── main.dart                     # App entry point
├── firebase_options.dart         # Firebase configuration (not committed)
│
├── models/                       # Data models
│   ├── product.dart
│   ├── invoice.dart
│   ├── expense.dart
│   └── cart_item.dart
│
├── services/                     # Firebase / Firestore service layer
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── otp_service.dart
│
├── screens/                      # All app screens
│   ├── auth_gate.dart, login_screen.dart, signup_screen.dart, verify_email_screen.dart
│   ├── forgot_password_screen.dart, reset_otp_screen.dart, new_password_screen.dart
│   ├── main_navigation_screen.dart, dashboard_tab_wrapper.dart, dashboard_screen.dart
│   ├── products_tab.dart, add_product_screen.dart, edit_product_screen.dart
│   ├── new_sale_screen.dart, product_search_sheet.dart, barcode_scanner_screen.dart, receipt_screen.dart
│   ├── history_screen.dart, sales_history_screen.dart, expense_history_screen.dart
│   ├── add_expense_screen.dart
│   └── profile_screen.dart
│
├── widgets/                      # Reusable UI components
└── theme/                        # App-wide theming and colors
```

> Note: this reflects the actual project layout — folder names and files match the codebase.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (latest stable)
- A [Firebase](https://firebase.google.com/) project
- For OTP emails: [Node.js](https://nodejs.org/), a [Vercel](https://vercel.com/) account, and a Gmail account with an app password
- Android Studio or VS Code

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/robin-karmakar/dokandar.git
   cd dokandar
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Enable **Authentication** (Email/Password) and **Cloud Firestore**
   - Install the FlutterFire CLI (one-time):
     ```bash
     dart pub global activate flutterfire_cli
     ```
   - Generate your own `firebase_options.dart` by connecting it to your Firebase project:
     ```bash
     flutterfire configure
     ```

4. **Deploy the OTP server**

   Add these environment variables to your Vercel project:

   | Variable | Value |
   |---|---|
   | `FIREBASE_SERVICE_ACCOUNT` | Service account JSON from Firebase |
   | `GMAIL_USER` | Gmail address that sends the codes |
   | `GMAIL_APP_PASSWORD` | Gmail app password |
   | `OTP_SECRET` | A long random string |

   Then deploy from the server folder:
   ```bash
   cd otp-server
   npm install
   npx vercel --prod
   ```

   Set `_baseUrl` in `lib/services/otp_service.dart` to your deployment URL.

   > Never commit the service account file, the app password, or any `.env` file.

5. **Run the app**
   ```bash
   flutter run
   ```

> **Note:** This repository does not include `firebase_options.dart` or any API keys — each developer must connect their own Firebase project.

---

## 📸 Screenshots

> Shop details in these screenshots are sample data.

### Account

| Login | Sign Up | Profile |
|:---:|:---:|:---:|
| <img src="screenshots/login.png" alt="Login" width="250"> | <img src="screenshots/signup.png" alt="Sign Up" width="250"> | <img src="screenshots/profile.png" alt="Profile" width="250"> |

### Sales

| New Sale | Barcode Scanner | Receipt |
|:---:|:---:|:---:|
| <img src="screenshots/new_sale.png" alt="New Sale" width="250"> | <img src="screenshots/scanner.png" alt="Barcode Scanner" width="250"> | <img src="screenshots/receipt.png" alt="Receipt" width="250"> |

### PDF Export

| Save as PDF |
|:---:|
| <img src="screenshots/pdf_receipt.png" alt="Save as PDF" width="250"> |

### History

| Sales History | Invoices by Date | Expense History |
|:---:|:---:|:---:|
| <img src="screenshots/history.png" alt="Sales History" width="250"> | <img src="screenshots/history2.png" alt="Invoices by Date" width="250"> | <img src="screenshots/expenses.png" alt="Expense History" width="250"> |

---

## 🎯 Project Context

**Dokandar** is a Flutter-based shop management application designed to simplify daily business operations for small and medium-sized businesses.

The application provides essential tools for managing **sales, inventory, expenses, products, customer receipts, and business records** from a single mobile platform. It also supports **offline data access and automatic synchronization** to help maintain smooth operation during temporary network interruptions.

The project demonstrates the practical implementation of **Flutter, Firebase, POS workflows, inventory management, barcode scanning, offline data synchronization, and digital PDF receipt generation** in a real-world business application.

---

## 📄 License

This project is independently developed and owned by the author. The author reserves the right to use, modify, distribute, and maintain this project for any personal, commercial, educational, or other lawful purpose.

---

## 👤 Author

Developed by **Robin Karmakar**  
Flutter Developer  
[GitHub Profile](https://github.com/robin-karmakar)
