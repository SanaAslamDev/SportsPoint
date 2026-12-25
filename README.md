# 🎾 SportsPoint – Padel Court Booking App

**SportsPoint** is a mobile application developed using **Flutter and Firebase** that simplifies the process of booking padel courts. It allows customers to explore sports venues, view individual courts, check real-time slot availability, make hourly bookings, and receive digital booking bills.

The application aims to replace manual booking processes with a convenient, organized, and reliable digital booking experience.

---

## Project Overview

| Detail           | Information                    |
| ---------------- | ------------------------------ |
| Project Name     | SportsPoint                    |
| Project Type     | Mobile Application             |
| Domain           | Sports & Recreation            |
| Platform         | Android                        |
| Frontend         | Flutter & Dart                 |
| Backend          | Firebase                       |
| Database         | Cloud Firestore                |
| Authentication   | Firebase Authentication        |
| Development Tool | Android Studio                 |
| Course           | Mobile Application Development |
| University       | NUML University                |

## Key Features

### 1. User Authentication

- User registration with email and password.
- Secure login using Firebase Authentication.
- Automatic navigation after account creation.
- Authenticated access to booking features.

### 2. Venue and Court Exploration

- Browse available sports venues.
- View venue photographs and descriptions.
- Access venue locations and opening hours.
- Explore individual courts and their hourly prices.

### 3. Court-Wise Slot Availability

- View available booking slots for the next seven days.
- Check availability separately for each court.
- Identify already-booked time slots.
- Prevent overlapping bookings.

### 4. Hourly Booking System

- Select one or more consecutive hourly slots.
- Book up to four hours in a single booking.
- Automatically calculate the total booking price.
- Confirm bookings based on slot availability.

### 5. Digital Booking Bill

After a successful booking, customers can view a digital bill containing:

- Customer information.
- Venue and court details.
- Booking date.
- Start and end times.
- Total booked hours.
- Total price.
- Booking status.

### 6. My Bookings

- View upcoming bookings.
- Access previous bookings.
- Open individual booking bills.
- Cancel existing bookings.
- Release previously reserved slots after cancellation.

---
## 📸 Application Screenshots

SportsPoint provides a clean and intuitive interface for discovering venues, booking courts, and managing reservations.

### Welcome Screen
![Welcome Screen](screenshots/welcome.webp)

### Explore Venues
![Home Screen](screenshots/home.webp)

### Venue & Court Selection
![Venue and Courts](screenshots/venue_courts.webp)

### Court Booking & Slot Selection
![Court Booking](screenshots/court_booking.webp)

### Digital Booking Bill
![Digital Bill](screenshots/digital_bill.webp)

### My Bookings
![My Bookings](screenshots/my_bookings.webp)


## Technology Stack

| Technology               | Purpose                            |
| ------------------------ | ---------------------------------- |
| Flutter                  | Mobile application development     |
| Dart                     | Application programming language   |
| Firebase Authentication  | User registration and login        |
| Cloud Firestore          | Cloud database and data management |
| Firestore Security Rules | Database access control            |
| Google Fonts             | Application typography             |
| Intl                     | Date and time formatting           |
| Android Studio           | Development environment            |

---

## ️Application Architecture

SportsPoint follows a Firebase-backed mobile application architecture.

```text
          USER
           |
           ▼
     FLUTTER APPLICATION
       (Dart / UI)
           |
           ▼
    FIREBASE SERVICES
           |
     ┌─────┴──────────┐
     ▼                ▼
 FIREBASE AUTH    CLOUD FIRESTORE
     |                |
     ▼                ▼
 User Login       Application Data
 Registration     Venues
                  Courts
                  Bookings
                  Slots
                       |
                       ▼
                FIRESTORE SECURITY
                     RULES
                       |
                       ▼
                 DATA ACCESS
                   CONTROL
```

**Architecture Components:**

- **Flutter:** Handles application screens, navigation, and booking logic.
- **Firebase Authentication:** Manages user registration and login.
- **Cloud Firestore:** Stores venue, court, booking, and slot information.
- **Firestore Security Rules:** Control access to application data and protect user-specific booking information.

---

## ️Database Design

SportsPoint uses **Cloud Firestore**, a NoSQL cloud database, to manage application data through five collections.

| Collection | Main Fields                                                                                                             |
| ---------- | ----------------------------------------------------------------------------------------------------------------------- |
| `users`    | userId, name, email                                                                                                     |
| `venues`   | venueId, name, location, description, openingTime, closingTime, imageUrl                                                |
| `courts`   | courtId, venueId, courtName, pricePerHour                                                                               |
| `bookings` | bookingId, userId, customerName, venueName, courtName, date, startTime, endTime, hours, price, bookingStatus, createdAt |
| `slots`    | courtId, date, startTime, bookingId                                                                                     |

### Collection Relationships

- A venue can contain multiple courts.
- Each court belongs to a particular venue.
- Each booking belongs to an authenticated customer.
- Slot documents represent individual reserved hours for specific courts and dates.

**Why a separate `slots` collection?**

The slots collection makes court availability accessible without exposing customers' private booking details. It separates public availability information from individual booking records.

---

##  Double-Booking Prevention

One of the most important features of SportsPoint is its mechanism for preventing two customers from booking the same court at the same time.

The application uses **Cloud Firestore Transactions** to manage slot reservations.

### How It Works

**1. Unique Slot ID**

Every reserved hour has a unique document ID based on the court, date, and time.

Example:

```text
v1c1_2026-12-20_10:00
```

**2. Availability Check**

Before confirming a booking, the transaction checks every requested hourly slot.

**3. Atomic Booking**

If all requested slots are available, the booking document and corresponding slot documents are saved together.

If even one slot is already reserved, the entire booking is rejected.

**4. Cancellation**

When a customer cancels a booking:

- The booking status changes to `cancelled`.
- Its reserved slot documents are deleted.
- The released hours become available for other customers.

This transaction-based approach helps maintain consistent booking availability and prevents conflicting reservations.

---

##  Application Workflow

```text
Welcome Screen
      |
      ▼
Register / Login
      |
      ▼
Home Screen
      |
      ▼
Browse Venues
      |
      ▼
Select a Court
      |
      ▼
Choose Booking Date
      |
      ▼
Check Available Slots
      |
      ▼
Select Hourly Slots
      |
      ▼
Confirm Booking
      |
      ▼
Generate Digital Bill
      |
      ▼
My Bookings
      |
      ▼
View / Cancel Booking
```

---

##  Getting Started

Follow these instructions to run SportsPoint locally.

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio
- Android Emulator or a physical Android device
- Firebase account

### 1. Clone the Repository

```bash
git clone https://github.com/zohawho/SportsPoint.git
```

### 2. Navigate to the Project Directory

```bash
cd SportsPoint
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

The application requires a Firebase project with the following services:

- Firebase Authentication (Email/Password provider enabled).
- Cloud Firestore.
- Appropriate Firestore Security Rules.

If configuring Firebase for a new environment, install and configure the FlutterFire CLI, then run:

```bash
flutterfire configure
```

Ensure that the generated Firebase configuration matches your Firebase project and platform.

### 5. Run the Application

Connect an Android device or start an emulator, then execute:

```bash
flutter run
```

---

## ⚠️ Current Limitations

The current version focuses on the core court-booking experience.

- Online payment integration is not implemented.
- Map integration is not included.
- The application does not currently include an administrative management panel.
- Push notifications are not implemented.

---

## 🔮 Future Enhancements

Potential improvements for future versions include:

- **Online Payments:** Integrate a payment gateway for digital transactions.
- **Admin Panel:** Allow venue administrators to manage venues, courts, and bookings.
- **Push Notifications:** Send booking confirmations, reminders, and cancellation updates.
- **Map Integration:** Display venue locations and navigation.
- **QR Check-in:** Introduce QR-based customer check-in at venues.

---

## Project Owners & Developers

SportsPoint is jointly owned and developed by:

| Co-Owner | Role |
|---|---|
| Zoha Malik | Co-Owner & Developer |
| Sana Aslam | Co-Owner & Developer |

Both contributors collaborated on the planning, design, development, and implementation of SportsPoint.

**Course:** Mobile Application Development  
**University:** National University of Modern Languages (NUML)

---

## License

This project was developed for academic and learning purposes. All rights reserved by the project contributors unless otherwise specified.

---

SportsPoint – Book Your Court. Play Your Game. 🎾Built with Flutter & Firebase
