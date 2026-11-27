# SmartMedicine IoT — Automated Pill Dispenser & Adherence Tracker

A full-stack Java & IoT healthcare web application built with **Spring MVC 6**, **Hibernate ORM 6**, **MySQL**, and **ESP32** to manage daily medication schedules across a 4-compartment smart pill box and automatically log dose intake from hardware sensors.

## Key Features
- **4-Compartment Schedule Management:** Create, edit, and delete daily medicine reminders mapped to physical pill box bays (`Slot 1` to `Slot 4`).
- **Automatic Hardware Sensor Verification:** ESP32 compartment sensors trigger `/api/sensor/taken?box={1..4}` upon pill removal, updating the database and refreshing the dashboard automatically every 2 seconds via the JavaScript Fetch API.
- **24-Hour Daily Auto-Loop:** Automatically resets `TAKEN` schedules back to `PENDING` at 12:00 AM each day without manual intervention.
- **Live Adherence & Bay Visualizer:** Displays daily adherence scores, KPI status counters, and real-time slot occupancy.
- **Multi-User Session Security:** Includes user registration, server-side input validation, and `HttpSession`-protected dashboard routes.

## Tech Stack
- **Backend:** Java 21, Spring WebMVC 6.2, Hibernate ORM 6.6, Jakarta Servlet 6
- **Database:** MySQL 8
- **Frontend:** JSP, JSTL 3.0, HTML5, CSS3, JavaScript (Fetch API)
- **Hardware & Server:** ESP32 (`WiFi.h`, `HTTPClient.h`), Apache Tomcat 10.1+

## Project Structure
```text
SmartMedicine/
├── pom.xml
└── src/main/
    ├── java/com/tap/
    │   ├── LoginController.java       # Handles /login, /register, and /logout
    │   ├── ReminderController.java    # Dashboard CRUD & /api/sensor/taken endpoints
    │   ├── ReminderDao.java           # Hibernate persistence & midnight daily reset logic
    │   ├── Reminder.java              # Medication schedule entity
    │   ├── UserDao.java               # User authentication & duplicate username checks
    │   └── User.java                  # User account entity
    ├── resources/
    │   └── hibernate.cfg.xml          # MySQL & Hibernate configuration
    └── webapp/
        ├── css/style.css              # Control panel & authentication UI styles
        └── WEB-INF/
            ├── web.xml
            ├── dispatcher-servlet.xml
            ├── home.jsp               # Main IoT control panel
            ├── login.jsp              # User sign-in page
            └── register.jsp           # New user registration page
