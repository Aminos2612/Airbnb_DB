# Airbnb_DB
IU International University of Applied Sciences: educational project, a database for an Airbnb-style platform.

A relational database inspired by the core functionality of the Airbnb platform. The project covers schema design, referential integrity, data seeding, integrity tests and analytical queries for an accommodation marketplace.

[![MySQL](https://img.shields.io/badge/MySQL-8.0-blue.svg)](https://www.mysql.com/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

# Design
<img width="1275" height="750" alt="image" src="https://github.com/user-attachments/assets/85154590-7309-4208-9ac3-3ba103a78ab3" />



---

## 📋 Table of Contents

- [Purpose & Scope](#purpose--scope)
- [Key Features](#key-features)
- [Repository Structure](#repository-structure)
- [Schema Overview](#schema-overview)
- [Technologies](#technologies)
- [Installation & Usage](#installation--usage)
- [Example Queries](#example-queries)
- [Data Consistency](#data-consistency)
- [Future Enhancements](#future-enhancements)
- [Use Cases](#use-cases)
- [Contributing](#contributing)
- [Contact & Feedback](#contact--feedback)
- [License](#license)

---

## 🎯 Purpose & Scope

This project models the core operational entities and workflows of a booking marketplace, simulating the relationship between **guests**, **hosts**, and **properties**.

### Core Entities Modeled:

- **Users** (Hosts & Guests)
- **Property Listings**
- **Amenities**
- **Availability Calendars**
- **Bookings**
- **Payments & Commissions**
- **Reviews & Ratings**
- **Messaging System**
- **Complaints Management**
- **Wishlists & Favorites**
- **Social Profiles**
- **Referrals & Verifications**

### Implementation Focus:

✔ **Normalized relational schema**  
✔ **Foreign key integrity & cascading rules**  
✔ **Logical constraints based on real booking flows**  
✔ **Synthetic but realistic seed data**  
✔ **Query examples for business analytics**

---

## ⭐ Key Features

### ✓ Realistic Domain Modeling

The schema encodes real-world constraints such as:

- One user can be both host & guest
- Properties belong to hosts
- Guests create bookings
- Payments map to bookings
- Messaging between users
- Host verification workflows
- Review & rating system
- Wishlist + favorites UX features

### ✓ High Referential Integrity

Implemented via:

- `FOREIGN KEY` constraints
- `ON DELETE CASCADE` rules
- Unique indexes for many-to-many tables
- `CHECK` constraints (valid dates, prices, ratings and booking status)

### ✓ Clean Data Seeding

The `seed.sql` file provides consistent demo data:

- **20 users** (passwords stored as bcrypt hashes; demo password: `password123`)
- **10 hosts** and **20 guests** (users 1–10 are both host and guest)
- **20 properties** in 14 cities
- **24 bookings** (20 completed, 2 cancelled, 2 upcoming), with prices calculated as nights × nightly rate
- **24 payments** and **24 commission records** (one per booking)
- **20 reviews**, each written by a guest after a completed stay
- Amenities, calendars, wishlists, favorites, messages, complaints, verifications, social profiles and referrals (20+ rows each)

The script can be re-run at any time: it empties all tables first.

### ✓ Business Logic Coverage

Includes financial and operational entities:

- `platform_commissions` (platform earnings)
- `incomes` (host earnings)
- `payments` (guest → platform)
- `complaints` (customer support)
- `host_verifications` (trust & safety)

---

## 📁 Repository Structure

```
Airbnb_DB/
│
├── Docs/           # Phase 1 (conception) and Phase 2 (development) reports
├── schema.sql      # Full relational schema with constraints
├── seed.sql        # Data seeding for demo + testing
├── queries.sql     # Integrity test cases + business & analytical queries
├── LICENSE         # MIT License
└── README.md       # Project documentation
```

---

## 🗄️ Schema Overview

Below is a high-level conceptual view of the database layers:

### **Users Layer**
- `users`
- `hosts`
- `guests`
- `social_profiles`
- `referrals`

### **Property Layer**
- `properties`
- `amenities`
- `property_amenities`
- `calendars`

### **Transaction Layer**
- `bookings`
- `payments`
- `platform_commissions`
- `incomes`

### **Community Layer**
- `reviews`
- `favorites`
- `wishlists`
- `wishlist_items`
- `messages`
- `complaints`
- `host_verifications`

---

## 🛠️ Technologies

No frameworks or stored procedures are required. The system is implemented using:

- **SQL** (MySQL dialect)
- **InnoDB** storage engine for FK support

### Compatibility:
- ✅ Tested on **MySQL 8.0** (8.0.16+ is required for `CHECK` constraints)
- Should also run on **MariaDB 10.4+** (not tested with the current version)

---

## 🚀 Installation & Usage

### Prerequisites

- MySQL 8.0.16+ or MariaDB 10.4+
- Command-line access to MySQL client

### Step 1: Create & Load Schema

```bash
mysql -u root -p < schema.sql
```

### Step 2: Seed the Database

```bash
mysql -u root -p < seed.sql
```

### Step 3: Run Example Queries

```bash
mysql -u root -p < queries.sql
```

---

## 📊 Example Queries

`queries.sql` is split into two parts.

**Part A: integrity test cases.** Tests 4–8 should return no rows:

1. Every completed booking has a payment
2. Host → property → booking chain is intact
3. Commission matches the booking total
4. Booking price = nights × nightly rate
5. Payments match the booking total
6. No overlapping bookings for the same property
7. Reviews come only from guests with a completed stay
8. Booked nights are never shown as available

**Part B: business & analytical queries**

- 🏙️ **Listings in a given city**
- 🏆 **Top-rated property per city**
- 💰 **Most profitable hosts** (net of platform fees)
- 📈 **Monthly platform revenue**
- 📅 **Guest booking frequency**
- 💬 **Messaging activity**
- 🔁 **Commission vs. host payout per booking**
- 🗓️ **Availability check for a date range**
- ⭐ **Review rating distribution**

---

## ✅ Data Consistency

The database ensures:

- `AUTO_INCREMENT` identities for primary keys
- Cascading deletions for cleanup
- One host profile and one guest profile per user
- Unique guest-property favorite & wishlist pairs
- One calendar entry per property per day
- One commission record per booking
- Many-to-many amenity relationships
- Check constraints on ratings, prices, booking dates and booking status

---

## 🔮 Future Enhancements

Possible extensions:

- **Postgres migration** + partitioning
- **Read replicas** for analytics
- **Search indexing** (Elasticsearch)
- **Payments ledger** with double-entry accounting
- **GDPR-compliant** user data retention rules
- **Fraud & abuse analytics** models

---

## 💼 Use Cases

This project is ideal for:

- 📂 **Portfolio presentation**
- 🎯 **Technical interviews**
- 🖥️ **Backend/data engineering demos**
- 📚 **Academic/educational usage**

> ⚠️ **Note:** This project is not intended for commercial marketplace deployment without additional infrastructure, security hardening, and compliance measures.

---

## 🤝 Contributing

Contributions and improvements via Pull Requests are welcome, especially around:

- Advanced analytical queries
- Schema evolution and optimization
- Performance tuning
- Additional real-world constraints
- Migration scripts for other databases (PostgreSQL, etc.)

Please feel free to:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

---

## 📬 Contact & Feedback

For questions, suggestions, or professional use cases:

- 🐛 **Open an Issue** on GitHub
- 🔧 **Submit a Pull Request**
- 💼 **Reach out** via professional channels (LinkedIn/GitHub)

---

## 👨‍💻 Maintainer

Created and maintained by **[Aminos2612](https://github.com/Aminos2612)**

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

**⭐ If you find this project useful, please consider giving it a star on GitHub!**
