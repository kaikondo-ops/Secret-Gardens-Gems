# Secret Gardens & Gems

ITM 354 – Database Systems Development Project  
Hammahs Consulting Group

### Employee Portal
- Username: employee
- Password: Employee123

### Manager Portal
- Username: jameslieu
- Password: Manager123

## How to Run

1. Install Python 3.x.
2. Install XAMPP or MySQL.
3. Start the MySQL server.
4. Open phpMyAdmin and create a database named `Secret_Gardens_Gems`.
5. Import the provided SQL database file.
6. Install the required Python libraries:

   ```bash
   pip install flask mysql-connector-python werkzeug
   ```


7. Verify the database configuration in `app.py` matches your local
   MySQL server settings.
8. Run the application:

   ```bash
   python3 app.py
   ```

9. Open a browser and go to:

   http://127.0.0.1:5001

## Features

### Customer Portal
- Online product catalog with live inventory information
- Online order placement
- Shopping cart and order confirmation
- Customer order history and status lookup
- Pickup and delivery options

### Employee Portal
- Employee login and role-based access
- Employee dashboard
- Counter order processing
- Inventory and expiring stock monitoring
- Waste recording and automatic inventory updates

### Manager Portal
- Manager login and role-based access
- Dashboard displaying business performance indicators
- Sales and inventory monitoring
- Six management reports
- Marketing promotion creation
- Customer targeting based on purchase history
- Promotion distribution and results tracking

### Database
- Centralized MySQL relational database
- Normalized relational tables
- Primary and foreign key constraints
- SQL queries, joins, and subqueries
- Ten database views
- Password hashing
- Dynamic retrieval and updating of business data

## Management Reports

1. Daily Sales Report
2. Best Sellers Report
3. Pickup and Delivery Report
4. Inventory and Reorder Report
5. Monthly Waste Report
6. Promotion Results Report

## Technologies Used

- Python (Flask)
- MySQL
- MySQL Connector for Python
- HTML / CSS
- JavaScript
- Jinja2 Templates
- Werkzeug
- XAMPP / phpMyAdmin

## Business Objectives

1. Increase sales by improving order processing and customer service.
2. Reduce financial losses caused by flower spoilage and waste.
3. Prevent stockouts through improved inventory monitoring and
   purchasing decisions.

## System Implementation

Python and Flask are used for the backend of the application, while
HTML, CSS, and JavaScript are used for the frontend.

Flask connects the website to the MySQL database through MySQL Connector.
This allows the system to retrieve, insert, and update information
directly from the database.

Jinja2 templates are used to display database results dynamically on
the website. JavaScript provides interactive features such as shopping
cart management, quantity selection, and automatic price calculations.

SQL views are used to simplify data retrieval and support management
reporting without unnecessarily storing derived information in
additional tables.

## Important Notes

This system was developed as an academic prototype using mock business
and customer data.

Payment processing and marketing email delivery are simulated for
demonstration purposes. No actual financial transactions are processed,
and no real marketing emails are delivered.

AI assistance and online learning resources were used to support
application development, debugging, and the implementation of
JavaScript and Flask features.

The application is intended to demonstrate the integration of database
design, SQL, transaction processing, and web application development
within a practical business information system.