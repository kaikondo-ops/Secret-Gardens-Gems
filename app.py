# Python libraries
import json
import os
import secrets
from datetime import datetime, timedelta
from decimal import Decimal, InvalidOperation
from zoneinfo import ZoneInfo

# Flask handles web pages and sessions; MySQL stores business data.
import mysql.connector
from flask import Flask, abort, redirect, render_template, request, session, url_for
from werkzeug.security import check_password_hash

# Database Configuration
DB_CONFIG = {
    'user': 'root',
    'password': '',
    'host': '127.0.0.1',
    'port': 3306,
    'database': 'Secret_Gardens_Gems'
}
app = Flask(__name__)
app.secret_key = os.environ.get('FLASK_SECRET_KEY') or os.urandom(32)


# Open a MySQL connection; return None if the connection fails.
def get_db_connection():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        return conn
    except mysql.connector.Error as err:
        print(f"Error connecting to MySQL: {err}")
        return None


# Customer portal: display featured products and filter by price.
@app.route('/', methods=['GET', 'POST'])
def index():
    products = None
    min_price = 0
    max_price = 99999
    error_message = None
    try:
        if request.method == 'POST':
            min_price = float(request.form.get('min_price', 0))
            max_price = float(request.form.get('max_price', 99999))
            if min_price < 0 or max_price < 0:
                raise ValueError("Prices cannot be negative.")
            if min_price > max_price:
                min_price, max_price = max_price, min_price
        conn = get_db_connection()
        if conn is None:
            error_message = "Could not connect to the database."
        else:
            try:
                cursor = conn.cursor(dictionary=True)
                query = """
       SELECT PRODUCT.Product_ID,
       PRODUCT.Product_Name,
       PRODUCT.Category,
       PRODUCT.List_Price,
       V_AVAILABLE.Available_Qty AS Qty_On_Hand,
       PRODUCT.Image_File,
       PRODUCT.Gift_Description
FROM PRODUCT
JOIN V_AVAILABLE
    ON PRODUCT.Product_ID = V_AVAILABLE.Product_ID
WHERE PRODUCT.List_Price BETWEEN %s AND %s
AND PRODUCT.Is_Active = 1
AND PRODUCT.Image_File IN (
    'orchid_lei.jpg',
    'plumeria_lei.jpg',
    'rose_bouquet.jpg',
    'red_rose.jpg'
);
"""
                cursor.execute(query, (min_price, max_price))
                products = cursor.fetchall()
                cursor.close()
            finally:
                conn.close()
    except ValueError:
        error_message = "Please enter valid prices."
    except Exception as e:
        error_message = f"An error occurred: {e}"
    return render_template(
        'index.html',
        products=products,
        min_price=min_price,
        max_price=max_price,
        error=error_message
    )


# Load active products for the customer order form.
@app.route('/order')
def order():
    products = []
    error_message = None
    try:
        conn = get_db_connection()
        if conn is None:
            error_message = "Could not connect to the database."
        else:
            cursor = conn.cursor(dictionary=True)
            query = """
            SELECT Product_ID, Product_Name,
                   List_Price, Qty_On_Hand
            FROM PRODUCT
            WHERE Is_Active = 1;
            """
            cursor.execute(query)
            products = cursor.fetchall()
            cursor.close()
            conn.close()
    except Exception as e:
        error_message = str(e)
    return render_template(
        'order.html',
        products=products,
        error=error_message
    )


# Validate the cart and save customer, order and line-item records in one transaction.
@app.route('/confirmation', methods=['POST'])
def confirmation():
    conn = None
    cursor = None
    try:

        # Receive customer information
        f_name = request.form['f_name'].strip()
        l_name = request.form['l_name'].strip()
        email = request.form['email'].strip()
        phone = request.form['phone'].strip()
        customer_type = request.form['customer_type']
        fulfillment = request.form['fulfillment']
        due_datetime = request.form['due_datetime']
        payment_method = request.form['payment_method']
        delivery_address = request.form.get('delivery_address', '')
        if fulfillment == 'Pickup':
            delivery_address = None
        marketing_opt_in = 1 if request.form.get('marketing_opt_in') else 0
        cart = json.loads(request.form.get('cart', '[]'))
        if not cart:
            raise ValueError("Please select at least one product.")
        if not all([f_name, l_name, email, phone]):
            raise ValueError("Please complete your customer information.")
        if fulfillment == 'Delivery' and not delivery_address.strip():
            raise ValueError("Please enter a delivery address.")
        conn = get_db_connection()
        if conn is None:
            raise ValueError("Could not connect to MySQL.")
        cursor = conn.cursor(dictionary=True)

        # 1. Check whether the customer already exists
        query = """
        SELECT Customer_ID
        FROM CUSTOMER
        WHERE Cust_Email = %s;
        """
        cursor.execute(query, (email,))
        customer = cursor.fetchone()
        if customer:
            customer_id = customer['Customer_ID']
        else:

            # Create a new customer
            query = """
            INSERT INTO CUSTOMER
            (F_Name, L_Name, Cust_Email, Customer_Type,
             Marketing_Opt_In, Created_Date)
            VALUES (%s, %s, %s, %s, %s, NOW());
            """
            cursor.execute(query, (
                f_name,
                l_name,
                email,
                customer_type,
                marketing_opt_in
            ))
            customer_id = cursor.lastrowid

        # 2. Save customer phone number if not already recorded
        query = """
        SELECT Cust_Phone
        FROM CUSTOMER_PHONE
        WHERE Customer_ID = %s
        AND Cust_Phone = %s;
        """
        cursor.execute(query, (customer_id, phone))
        if cursor.fetchone() is None:
            query = """
            INSERT INTO CUSTOMER_PHONE
            (Customer_ID, Cust_Phone)
            VALUES (%s, %s);
            """
            cursor.execute(query, (customer_id, phone))

        # 3. Validate products and calculate total using MySQL prices
        total = Decimal('0.00')
        order_items = []
        quantities = {}
        for item in cart:
            product_id = int(item['id'])
            quantity = int(item['quantity'])
            if quantity < 1:
                raise ValueError("Invalid quantity.")
            quantities[product_id] = (
                quantities.get(product_id, 0) + quantity
            )
        for product_id, quantity in quantities.items():
            query = """
            SELECT Product_Name, List_Price, Qty_On_Hand
            FROM PRODUCT
            WHERE Product_ID = %s
            AND Is_Active = 1;
            """
            cursor.execute(query, (product_id,))
            product = cursor.fetchone()
            if product is None:
                raise ValueError("Product not found.")
            if quantity > product['Qty_On_Hand']:
                raise ValueError(
                    "Not enough stock for " +
                    product['Product_Name']
                )
            unit_price = Decimal(str(product['List_Price']))
            total += quantity * unit_price
            order_items.append((
                product_id,
                quantity,
                unit_price
            ))

        # 4. Create the sales order
        query = """
        INSERT INTO SALES_ORDER
        (Customer_ID, Order_Date, Order_Channel,
         Fulfillment, Due_DateTime, Delivery_Address,
         Order_Status, Amount_Paid, Payment_Method)
        VALUES (%s, NOW(), %s, %s, %s, %s, %s, %s, %s);
        """
        cursor.execute(query, (
            customer_id,
            'Online',
            fulfillment,
            due_datetime,
            delivery_address,
            'Pending',
            0,
            payment_method
        ))
        order_id = cursor.lastrowid

        # 5. Save each product in ORDER_ITEM
        for product_id, quantity, unit_price in order_items:
            query = """
            INSERT INTO ORDER_ITEM
            (Order_ID, Product_ID, Quantity, Unit_Price)
            VALUES (%s, %s, %s, %s);
            """
            cursor.execute(query, (
                order_id,
                product_id,
                quantity,
                unit_price
            ))

        # 6. Save the transaction permanently
        conn.commit()
    except Exception as e:
        if conn:
            conn.rollback()
        print("Order error:", e)
        return "Unable to place order. Check the Flask terminal.", 400
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

    # 7. Display order confirmation
    return render_template(
        'confirmation.html',
        preview=False,
        order_id=order_id,
        total=total,
        payment_status='Pending',
        approval_code=None
    )


# Look up customer order history by email using joined tables.
@app.route('/my-orders', methods=['GET', 'POST'])
def my_orders():
    orders = []
    email = ''
    searched = False
    error_message = None
    if request.method == 'POST':
        email = request.form.get('email', '').strip()
        searched = True
        try:
            conn = get_db_connection()
            if conn is None:
                error_message = "Could not connect to the database."
            else:
                try:
                    cursor = conn.cursor(dictionary=True)
                    query = """
                    SELECT SALES_ORDER.Order_ID,
                           SALES_ORDER.Order_Date,
                           SALES_ORDER.Fulfillment,
                           SALES_ORDER.Due_DateTime,
                           SALES_ORDER.Order_Status,
                           GROUP_CONCAT(
                               CONCAT(ORDER_ITEM.Quantity, ' × ',
                                      PRODUCT.Product_Name)
                               SEPARATOR ', '
                           ) AS Items,
                           SUM(ORDER_ITEM.Quantity *
                               ORDER_ITEM.Unit_Price) AS Total
                    FROM CUSTOMER
                    JOIN SALES_ORDER
                        ON CUSTOMER.Customer_ID =
                           SALES_ORDER.Customer_ID
                    JOIN ORDER_ITEM
                        ON SALES_ORDER.Order_ID =
                           ORDER_ITEM.Order_ID
                    JOIN PRODUCT
                        ON ORDER_ITEM.Product_ID =
                           PRODUCT.Product_ID
                    WHERE CUSTOMER.Cust_Email = %s
                    GROUP BY SALES_ORDER.Order_ID,
                             SALES_ORDER.Order_Date,
                             SALES_ORDER.Fulfillment,
                             SALES_ORDER.Due_DateTime,
                             SALES_ORDER.Order_Status
                    ORDER BY SALES_ORDER.Order_Date;
                    """
                    cursor.execute(query, (email,))
                    orders = cursor.fetchall()
                    cursor.close()
                finally:
                    conn.close()
        except Exception as e:
            print(e)
            error_message = "Unable to retrieve orders."
    return render_template(
        'my_orders.html',
        orders=orders,
        email=email,
        searched=searched,
        error=error_message
    )


# Staff dashboard: orders due today, expiring stock and reorder recommendations.
@app.route('/employee')
def employee():
    if not session.get('staff_id'):
        return redirect('/staff')
    if session.get('role') not in ['Employee', 'Manager']:
        return "Access denied", 403
    orders = []
    expiring = []
    reorder = []
    error_message = None
    current_date = datetime.now(
        ZoneInfo('Pacific/Honolulu')
    ).date()
    today = current_date.strftime('%A, %b %d')
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        if conn is None:
            raise ValueError("Could not connect to MySQL.")
        cursor = conn.cursor(dictionary=True)

     # 1. Orders due today with payment status
        query = """
        SELECT SALES_ORDER.Order_ID,
               SALES_ORDER.Due_DateTime,
               CUSTOMER.F_Name,
               CUSTOMER.L_Name,
               SALES_ORDER.Order_Channel,
               SALES_ORDER.Fulfillment,
               SALES_ORDER.Delivery_Address,
               SALES_ORDER.Order_Status,
               V_PAYMENT_STATUS.Payment_Status,
               GROUP_CONCAT(
                   CONCAT(ORDER_ITEM.Quantity, ' × ',
                          PRODUCT.Product_Name)
                   SEPARATOR ', '
               ) AS Items
        FROM SALES_ORDER
        JOIN CUSTOMER
            ON SALES_ORDER.Customer_ID = CUSTOMER.Customer_ID
        JOIN ORDER_ITEM
            ON SALES_ORDER.Order_ID = ORDER_ITEM.Order_ID
        JOIN PRODUCT
            ON ORDER_ITEM.Product_ID = PRODUCT.Product_ID
        LEFT JOIN V_PAYMENT_STATUS
            ON SALES_ORDER.Order_ID = V_PAYMENT_STATUS.Order_ID
        WHERE DATE(SALES_ORDER.Due_DateTime) = %s
        AND SALES_ORDER.Order_Status <> 'Cancelled'
        GROUP BY SALES_ORDER.Order_ID,
                 SALES_ORDER.Due_DateTime,
                 CUSTOMER.F_Name,
                 CUSTOMER.L_Name,
                 SALES_ORDER.Order_Channel,
                 SALES_ORDER.Fulfillment,
                 SALES_ORDER.Delivery_Address,
                 SALES_ORDER.Order_Status,
                 V_PAYMENT_STATUS.Payment_Status
        ORDER BY SALES_ORDER.Due_DateTime;
        """
        cursor.execute(query, (current_date,))
        orders = cursor.fetchall()
               # 2. Expiring stock using MySQL view
        query = """
        SELECT Product_ID,
               Product_Name,
               Qty_On_Hand,
               Sell_By_Date AS Sell_By,
               Days_Left
        FROM V_EXPIRING_STOCK
        ORDER BY Sell_By;
        """
        cursor.execute(query)
        expiring = cursor.fetchall()

        # 3. Products at reorder point
        query = """
        SELECT PRODUCT.Product_ID,
               PRODUCT.Product_Name,
               PRODUCT.Qty_On_Hand,
               PRODUCT.Reorder_Point,
               SUPPLIER.Supplier_Name,
               SUPPLIER_PRODUCT.Supplier_Price
        FROM PRODUCT
        LEFT JOIN SUPPLIER_PRODUCT
            ON PRODUCT.Product_ID = SUPPLIER_PRODUCT.Product_ID
            AND SUPPLIER_PRODUCT.Supplier_Price = (
                SELECT MIN(SP.Supplier_Price)
                FROM SUPPLIER_PRODUCT SP
                WHERE SP.Product_ID = PRODUCT.Product_ID
            )
        LEFT JOIN SUPPLIER
            ON SUPPLIER_PRODUCT.Supplier_ID = SUPPLIER.Supplier_ID
        WHERE PRODUCT.Qty_On_Hand <= PRODUCT.Reorder_Point
        AND PRODUCT.Is_Active = 1
        ORDER BY PRODUCT.Product_Name;
        """
        cursor.execute(query)
        reorder = cursor.fetchall()
    except Exception as e:
        print("Employee dashboard error:", e)
        error_message = "Unable to retrieve dashboard data."
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()
    return render_template(
        'employee.html',
        today=today,
        orders=orders,
        expiring=expiring,
        reorder=reorder,
        staff_name=session.get('staff_name', 'Staff'),
        staff_role=session.get('role'),
        error=error_message
    )


# Authenticate staff and redirect to the appropriate role-based portal.
@app.route('/staff', methods=['GET', 'POST'])
def staff_login():
    error_message = None
    if request.method == 'POST':
        username = request.form.get('username', '').strip()
        password = request.form.get('password', '')
        conn = None
        cursor = None
        try:
            conn = get_db_connection()
            if conn is None:
                raise ValueError("Could not connect to database.")
            cursor = conn.cursor(dictionary=True)
            query = """
            SELECT Staff_ID, F_Name, L_Name,
                   Username, Password_Hash, Role
            FROM STAFF
            WHERE Username = %s;
            """
            cursor.execute(query, (username,))
            staff = cursor.fetchone()
            if staff and check_password_hash(
                staff['Password_Hash'], password
            ):
                if staff['Role'] not in ['Employee', 'Manager']:
                    return "Access denied", 403
                session.clear()
                session['staff_id'] = staff['Staff_ID']
                session['staff_name'] = (
                    staff['F_Name'] + ' ' + staff['L_Name']
                )
                session['role'] = staff['Role']
                session['username'] = staff['Username']
                session['last_name'] = staff['L_Name']
                if staff['Role'] == 'Manager':
                    return redirect('/manager')
                return redirect('/employee')
            else:
                error_message = "Invalid username or password."
        except Exception as e:
            print("Login error:", e)
            error_message = "Unable to sign in."
        finally:
            if cursor:
                cursor.close()
            if conn:
                conn.close()
    return render_template(
        'login.html',
        error=error_message
    )


# Clear the current login session.
@app.route('/logout')
def logout():
    session.clear()
    return redirect('/staff')


# Record spoiled or damaged products and reduce inventory in one transaction.
@app.route('/waste', methods=['GET', 'POST'])
def waste():

    # Verify staff access
    if not session.get('staff_id'):
        return redirect('/staff')
    if session.get('role') not in ['Employee', 'Manager']:
        return "Access denied", 403
    products = []
    waste_records = []
    success_message = session.pop('waste_success', None)
    error_message = None
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        if conn is None:
            raise ValueError("Could not connect to MySQL.")
        cursor = conn.cursor(dictionary=True)
        if request.method == 'POST':
            product_id = int(request.form['product_id'])
            quantity = int(request.form['quantity'])
            reason = request.form['reason']
            if quantity <= 0:
                raise ValueError("Quantity must be greater than zero.")
            if reason not in [
                'Expired', 'Wilted', 'Damaged', 'Customer return'
            ]:
                raise ValueError("Invalid waste reason.")

            # 1. Retrieve and lock the selected product
            query = """
            SELECT Product_ID, Product_Name,
                   Qty_On_Hand, Unit_Cost
            FROM PRODUCT
            WHERE Product_ID = %s
            AND Is_Active = 1
            FOR UPDATE;
            """
            cursor.execute(query, (product_id,))
            product = cursor.fetchone()
            if product is None:
                raise ValueError("Product not found.")
            if quantity > product['Qty_On_Hand']:
                raise ValueError("Waste quantity exceeds available stock.")

            # 2. Generate the next Waste_No for this product
            query = """
            SELECT COALESCE(MAX(Waste_No), 0) + 1
                   AS Next_Waste_No
            FROM WASTE
            WHERE Product_ID = %s;
            """
            cursor.execute(query, (product_id,))
            waste_no = cursor.fetchone()['Next_Waste_No']

            # 3. Insert the waste record
            query = """
            INSERT INTO WASTE
            (Product_ID, Waste_No, Waste_Date,
             Qty_Wasted, Waste_Reason)
            VALUES (%s, %s, CURDATE(), %s, %s);
            """
            cursor.execute(query, (
                product_id,
                waste_no,
                quantity,
                reason
            ))

            # 4. Update product inventory
            query = """
            UPDATE PRODUCT
            SET Qty_On_Hand = Qty_On_Hand - %s
            WHERE Product_ID = %s;
            """
            cursor.execute(query, (
                quantity,
                product_id
            ))

            # 5. Calculate waste cost
            waste_cost = quantity * product['Unit_Cost']

            # Commit both changes
            conn.commit()
            session['waste_success'] = (
                f"Recorded {quantity} × "
                f"{product['Product_Name']} "
                f"({reason}), cost ${waste_cost:.2f}. "
                f"Stock updated."
            )
            return redirect('/waste')
    except ValueError as e:
        if conn:
            conn.rollback()
        error_message = str(e)
    except Exception as e:
        if conn:
            conn.rollback()
        print("Waste error:", e)
        error_message = "Unable to record waste."

    # 6. Retrieve available products and waste history
    try:
        if cursor:
            query = """
            SELECT Product_ID, Product_Name, Qty_On_Hand
            FROM PRODUCT
            WHERE Is_Active = 1
            AND Qty_On_Hand > 0
            ORDER BY Product_Name;
            """
            cursor.execute(query)
            products = cursor.fetchall()
            query = """
SELECT Waste_Date, Product_Name,
       Qty_Wasted, Waste_Reason, Waste_Cost
FROM V_WASTE_COST
ORDER BY Waste_Date DESC
LIMIT 10;
"""
            cursor.execute(query)
            waste_records = cursor.fetchall()
    except Exception as e:
        print("Waste history error:", e)
        error_message = "Unable to retrieve waste records."
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()
    return render_template(
        'waste.html',
        products=products,
        waste_records=waste_records,
        success=success_message,
        error=error_message,
        staff_name=session.get('staff_name', 'Staff'),
        staff_role=session.get('role')
    )


# Manager dashboard: calculate sales, waste, stock and promotion metrics.
@app.route('/manager')
def manager():
    if not session.get('username'):
        return redirect('/staff')
    if str(session.get('role', '')).lower() != 'manager':
        abort(403)
    now = datetime.now(ZoneInfo("Pacific/Honolulu"))
    current_date = now.date()
    username = session.get('username')
    last_name = session.get('last_name', 'Lieu')
    if now.hour < 12:
        greeting = 'morning'
    elif now.hour < 18:
        greeting = 'afternoon'
    else:
        greeting = 'evening'
    revenue = 0
    waste_total = 0
    out_of_stock = 0
    reorder_count = 0
    order_count = 0
    online_percentage = 0
    weekly_sales = []
    waste_report = []
    promotions = []
    reorder_products = []
    costly_item = None
    error_message = None
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        if conn is None:
            raise Exception("Could not connect to the database.")
        cursor = conn.cursor(dictionary=True)

        # 1. Monthly revenue
        # Uses recorded payments, excluding cancelled orders.
        cursor.execute("""
            SELECT COALESCE(SUM(Amount_Paid), 0) AS Revenue
            FROM SALES_ORDER
            WHERE MONTH(Order_Date) = MONTH(%s)
            AND YEAR(Order_Date) = YEAR(%s)
            AND DATE(Order_Date) <= %s
            AND Order_Status NOT IN ('Cancelled', 'Canceled');
        """, (current_date, current_date, current_date))
        revenue = cursor.fetchone()['Revenue']

        # 2. Monthly waste cost using the view
        cursor.execute("""
            SELECT COALESCE(SUM(Waste_Cost), 0) AS Total
            FROM V_WASTE_COST
            WHERE MONTH(Waste_Date) = MONTH(%s)
            AND YEAR(Waste_Date) = YEAR(%s)
            AND Waste_Date <= %s;
        """, (current_date, current_date, current_date))
        waste_total = cursor.fetchone()['Total']

        # 3. Best sellers out of stock
        # Best sellers defined as the top 5 products
        # by quantity ordered in the last 30 days.
        cursor.execute("""
            SELECT COUNT(*) AS Total
            FROM PRODUCT
            JOIN (
                SELECT ORDER_ITEM.Product_ID
                FROM ORDER_ITEM
                JOIN SALES_ORDER
                ON ORDER_ITEM.Order_ID = SALES_ORDER.Order_ID
                WHERE DATE(Order_Date) BETWEEN
                      DATE_SUB(%s, INTERVAL 29 DAY) AND %s
                AND Order_Status NOT IN ('Cancelled', 'Canceled')
                GROUP BY ORDER_ITEM.Product_ID
                ORDER BY SUM(Quantity) DESC, ORDER_ITEM.Product_ID
                LIMIT 5
            ) AS Best_Sellers
            ON PRODUCT.Product_ID = Best_Sellers.Product_ID
            WHERE Qty_On_Hand = 0;
        """, (current_date, current_date))
        out_of_stock = cursor.fetchone()['Total']

        # 4. Number of products at reorder point
        cursor.execute("""
            SELECT COUNT(*) AS Total
            FROM PRODUCT
            WHERE Qty_On_Hand <= Reorder_Point
            AND Is_Active = 1;
        """)
        reorder_count = cursor.fetchone()['Total']

        # 5. Online and concierge orders
        cursor.execute("""
            SELECT COUNT(*) AS Total_Orders,
                   SUM(
                       CASE
                           WHEN Order_Channel IN ('Online', 'Concierge')
                           THEN 1
                           ELSE 0
                       END
                   ) AS Online_Orders
            FROM SALES_ORDER
            WHERE MONTH(Order_Date) = MONTH(%s)
            AND YEAR(Order_Date) = YEAR(%s)
            AND DATE(Order_Date) <= %s
            AND Order_Status NOT IN ('Cancelled', 'Canceled');
        """, (current_date, current_date, current_date))
        result = cursor.fetchone()
        order_count = result['Total_Orders']
        online_orders = result['Online_Orders'] or 0
        if order_count > 0:
            online_percentage = round(
                online_orders / order_count * 100
            )

        # 6. Weekly sales by channel
        cursor.execute("""
            SELECT
                DATE_SUB(
                    DATE(Order_Date),
                    INTERVAL WEEKDAY(Order_Date) DAY
                ) AS Week_Start,
                Order_Channel,
                SUM(Amount_Paid) AS Sales
            FROM SALES_ORDER
            WHERE DATE(Order_Date) BETWEEN
                  DATE_SUB(%s, INTERVAL 41 DAY) AND %s
            AND Order_Status NOT IN ('Cancelled', 'Canceled')
            GROUP BY Week_Start, Order_Channel
            ORDER BY Week_Start;
        """, (current_date, current_date))
        sales_data = cursor.fetchall()
        weeks = {}
        for row in sales_data:
            week = row['Week_Start']
            if week not in weeks:
                weeks[week] = {
                    'label': week.strftime('%b %d'),
                    'walkin': 0,
                    'phone': 0,
                    'online': 0,
                    'concierge': 0,
                    'total': 0
                }
            channel = row['Order_Channel'].lower()
            channel = channel.replace('-', '').replace(' ', '')
            amount = float(row['Sales'] or 0)
            if channel in ['walkin', 'phone', 'online', 'concierge']:
                weeks[week][channel] += amount
            weeks[week]['total'] += amount
        max_sales = max(
            (week['total'] for week in weeks.values()),
            default=0
        )
        for week in weeks.values():
            if max_sales > 0:
                for channel in [
                    'walkin', 'phone', 'online', 'concierge'
                ]:
                    week[channel] = round(
                        week[channel] / max_sales * 100,
                        2
                    )
            weekly_sales.append(week)

        # 7. Waste by reason using V_WASTE_COST
        cursor.execute("""
            SELECT Waste_Reason,
                   SUM(Qty_Wasted) AS Units,
                   SUM(Waste_Cost) AS Cost
            FROM V_WASTE_COST
            WHERE Waste_Date BETWEEN
                  DATE_SUB(%s, INTERVAL 29 DAY) AND %s
            GROUP BY Waste_Reason
            ORDER BY Cost DESC;
        """, (current_date, current_date))
        waste_report = cursor.fetchall()

        # 8. Product with highest waste cost
        cursor.execute("""
            SELECT Product_Name,
                   SUM(Waste_Cost) AS Cost
            FROM V_WASTE_COST
            WHERE Waste_Date BETWEEN
                  DATE_SUB(%s, INTERVAL 29 DAY) AND %s
            GROUP BY Product_Name
            ORDER BY Cost DESC
            LIMIT 1;
        """, (current_date, current_date))
        costly_item = cursor.fetchone()

        # 9. Promotion results
        cursor.execute("""
            SELECT PROMOTION.Promo_Name,
                   PROMOTION.Promo_Type,

                   (
                       SELECT COUNT(*)
                       FROM PROMOTION_SENT
                       WHERE PROMOTION_SENT.Promo_ID =
                             PROMOTION.Promo_ID
                   ) AS Sent,

                   (
                       SELECT COUNT(*)
                       FROM SALES_ORDER
                       WHERE SALES_ORDER.Promo_ID =
                             PROMOTION.Promo_ID
                       AND Order_Status NOT IN ('Cancelled', 'Canceled')
                   ) AS Orders,

                   (
                       SELECT COALESCE(SUM(Amount_Paid), 0)
                       FROM SALES_ORDER
                       WHERE SALES_ORDER.Promo_ID =
                             PROMOTION.Promo_ID
                       AND Order_Status NOT IN ('Cancelled', 'Canceled')
                   ) AS Sales

            FROM PROMOTION
            ORDER BY Start_Date DESC;
        """)
        promotions = cursor.fetchall()

        # 10. Inventory reorder recommendations
        # Selects the cheapest supplier for each product.
        cursor.execute("""
            SELECT PRODUCT.Product_Name,
                   PRODUCT.Qty_On_Hand,
                   PRODUCT.Reorder_Point,
                   PRODUCT.Reorder_Qty,

                   SUPPLIER.Supplier_Name,
                   SUPPLIER_PRODUCT.Supplier_Price,

                   PRODUCT.Reorder_Qty *
                   SUPPLIER_PRODUCT.Supplier_Price
                   AS Reorder_Cost

            FROM PRODUCT

            JOIN SUPPLIER_PRODUCT
            ON PRODUCT.Product_ID =
               SUPPLIER_PRODUCT.Product_ID

            JOIN SUPPLIER
            ON SUPPLIER_PRODUCT.Supplier_ID =
               SUPPLIER.Supplier_ID

            WHERE PRODUCT.Qty_On_Hand <=
                  PRODUCT.Reorder_Point

            AND PRODUCT.Is_Active = 1

            AND SUPPLIER_PRODUCT.Supplier_ID = (

                SELECT SP.Supplier_ID
                FROM SUPPLIER_PRODUCT SP
                WHERE SP.Product_ID =
                      PRODUCT.Product_ID
                ORDER BY SP.Supplier_Price, SP.Supplier_ID
                LIMIT 1

            )

            ORDER BY PRODUCT.Product_Name;
        """)
        reorder_products = cursor.fetchall()
    except Exception as e:
        print("Manager dashboard error:", e)
        error_message = "Could not load all dashboard data."
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()
    return render_template(
        'manager.html',
        username=username,
        last_name=last_name,
        greeting=greeting,
        today=now.strftime('%A, %B %d, %Y'),
        revenue=revenue,
        waste_total=waste_total,
        out_of_stock=out_of_stock,
        reorder_count=reorder_count,
        order_count=order_count,
        online_percentage=online_percentage,
        weekly_sales=weekly_sales,
        waste_report=waste_report,
        costly_item=costly_item,
        promotions=promotions,
        reorder_products=reorder_products,
        error=error_message
    )


# Choose a saved report and execute its corresponding query or database view.
@app.route('/reports/<report_name>')
def reports_page(report_name):

    # Manager access only
    if not session.get('staff_id'):
        return redirect('/staff')
    if session.get('role') != 'Manager':
        return "Access denied", 403

    # Current date in Hawaii
    now = datetime.now(ZoneInfo('Pacific/Honolulu'))
    current_date = now.date()

    # Report definitions
    reports = {
        'daily-sales': {
            'label': 'Daily sales',
            'title': 'Daily Sales Report',
            'description':
                'Review daily sales performance by order channel.',
            'source': 'V_DAILY_SALES',
            'query': """
                SELECT *
                FROM V_DAILY_SALES;
            """,
            'params': ()
        },
        'best-sellers': {
            'label': 'Best sellers',
            'title': 'Best Sellers Report',
            'description':
                'Compare product sales and waste over the last 30 days.',
            'source': 'V_BEST_SELLERS_30',
            'query': """
                SELECT *
                FROM V_BEST_SELLERS_30;
            """,
            'params': ()
        },
        'pickup-delivery': {
            'label': 'Pickup & delivery',
            'title': 'Daily Pickup and Delivery Schedule',
            'description':
                'View customer orders scheduled for pickup or delivery today.',
            'source': 'V_DUE_TODAY',
            'query': """
                SELECT *
                FROM V_DUE_TODAY;
            """,
            'params': ()
        },
        'inventory': {
            'label': 'Inventory & reorder',
            'title': 'Inventory and Reorder Report',
            'description':
                'Identify products at their reorder point and compare supplier costs.',
            'source': 'V_REORDER',
            'query': """
                SELECT *
                FROM V_REORDER;
            """,
            'params': ()
        },
        'monthly-waste': {
            'label': 'Monthly waste',
            'title': 'Monthly Waste Report',
            'description':
                'Review the quantity and cost of products wasted during the current month.',
            'source': 'V_WASTE_COST',
            'query': """
                SELECT Product_Name,
                       Waste_Reason,
                       SUM(Qty_Wasted) AS Total_Units_Wasted,
                       SUM(Waste_Cost) AS Total_Waste_Cost
                FROM V_WASTE_COST
                WHERE MONTH(Waste_Date) = MONTH(%s)
                AND YEAR(Waste_Date) = YEAR(%s)
                AND DATE(Waste_Date) <= %s
                GROUP BY Product_Name, Waste_Reason
                ORDER BY Total_Waste_Cost DESC;
            """,
            'params': (
                current_date,
                current_date,
                current_date
            )
        },
        'promotions': {
            'label': 'Promotion results',
            'title': 'Marketing Promotion Results',
            'description':
                'Evaluate marketing promotions based on customer reach, associated orders, and sales.',
            'source': 'V_PROMO_RESULTS',
            'query': """
                SELECT *
                FROM V_PROMO_RESULTS;
            """,
            'params': ()
        }
    }

    # Check that the requested report exists
    if report_name not in reports:
        return "Report not found", 404
    report = reports[report_name]
    rows = []
    columns = []
    error_message = None
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        if conn is None:
            raise Exception("Could not connect to database.")
        cursor = conn.cursor(dictionary=True)

        # Execute the selected report query
        cursor.execute(
            report['query'],
            report['params']
        )

        # Retrieve column names and records
        columns = cursor.column_names
        rows = cursor.fetchall()
    except Exception as e:
        print("Report error:", e)
        error_message = "Could not retrieve the report."
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()
    return render_template(
        'report.html',
        report_title=report['title'],
        description=report['description'],
        source=report['source'],
        columns=columns,
        rows=rows,
        reports=reports,
        report_name=report_name,
        username=session.get('username', 'Manager'),
        generated_date=now.strftime('%B %d, %Y %I:%M %p'),
        error=error_message
    )


# Find eligible customers and save promotions, products and simulated distribution.
@app.route('/marketing', methods=['GET', 'POST'])
def marketing():

    # Manager access only
    if not session.get('staff_id'):
        return redirect('/staff')
    if session.get('role') != 'Manager':
        return "Access denied", 403
    today = datetime.now(
        ZoneInfo('Pacific/Honolulu')
    ).date()
    end_date = today + timedelta(days=14)
    products = []
    categories = []
    customers = []
    error_message = None
    success_message = session.pop('marketing_success', None)
    conn = None
    cursor = None

    # Protect form submissions
    if 'marketing_csrf' not in session:
        session['marketing_csrf'] = secrets.token_hex(32)

    # Customer search filters
    if request.method == 'POST':
        category = request.form.get('category', 'All')
        days = request.form.get('days', 90)
    else:
        category = request.args.get('category', 'All')
        days = request.args.get('days', 90)
    try:
        days = int(days)
        if days < 1 or days > 3650:
            raise ValueError()
    except (ValueError, TypeError):
        days = 90
        error_message = "Please enter a valid number of days."
    cutoff_date = today - timedelta(days=days - 1)
    tomorrow = today + timedelta(days=1)
    try:
        conn = get_db_connection()
        if conn is None:
            raise Exception("Could not connect to database.")
        cursor = conn.cursor(dictionary=True)

        # 1. Retrieve product categories
        cursor.execute("""
            SELECT DISTINCT Category
            FROM PRODUCT
            WHERE Is_Active = 1
            AND Category IS NOT NULL
            ORDER BY Category;
        """)
        categories = cursor.fetchall()

        # 2. Retrieve active products
        cursor.execute("""
            SELECT Product_ID,
                   Product_Name,
                   List_Price
            FROM PRODUCT
            WHERE Is_Active = 1
            AND (%s = 'All' OR Category = %s)
            ORDER BY Product_Name;
        """, (category, category))
        products = cursor.fetchall()

        # 3. Find eligible customers
        # Only customers who opted into marketing
        # and purchased matching products.
        cursor.execute("""
            SELECT CUSTOMER.Customer_ID,
                   CUSTOMER.F_Name,
                   CUSTOMER.L_Name,
                   CUSTOMER.Cust_Email,
                   CUSTOMER.Customer_Type,

                   COUNT(DISTINCT SALES_ORDER.Order_ID)
                   AS Order_Count,

                   MAX(SALES_ORDER.Order_Date)
                   AS Last_Order

            FROM CUSTOMER

            JOIN SALES_ORDER
            ON CUSTOMER.Customer_ID =
               SALES_ORDER.Customer_ID

            JOIN ORDER_ITEM
            ON SALES_ORDER.Order_ID =
               ORDER_ITEM.Order_ID

            JOIN PRODUCT
            ON ORDER_ITEM.Product_ID =
               PRODUCT.Product_ID

            WHERE CUSTOMER.Marketing_Opt_In = 1

            AND CUSTOMER.Cust_Email IS NOT NULL
            AND TRIM(CUSTOMER.Cust_Email) <> ''

            AND SALES_ORDER.Order_Date >= %s
            AND SALES_ORDER.Order_Date < %s

            AND SALES_ORDER.Order_Status
                NOT IN ('Cancelled', 'Canceled')

            AND (%s = 'All' OR PRODUCT.Category = %s)

            GROUP BY CUSTOMER.Customer_ID,
                     CUSTOMER.F_Name,
                     CUSTOMER.L_Name,
                     CUSTOMER.Cust_Email,
                     CUSTOMER.Customer_Type

            ORDER BY Order_Count DESC, Last_Order DESC;
        """, (
            cutoff_date,
            tomorrow,
            category,
            category
        ))
        customers = cursor.fetchall()

        # 4. Create promotion when form is submitted
        if request.method == 'POST':
            if error_message:
                raise ValueError(error_message)
            token = request.form.get('csrf_token', '')
            if not secrets.compare_digest(
                token, session['marketing_csrf']
            ):
                raise ValueError("Invalid form submission.")
            promo_name = request.form.get(
                'promo_name', ''
            ).strip()
            promo_type = request.form.get(
                'promo_type', ''
            )
            start_date = datetime.strptime(
                request.form.get('start_date', ''),
                '%Y-%m-%d'
            ).date()
            finish_date = datetime.strptime(
                request.form.get('end_date', ''),
                '%Y-%m-%d'
            ).date()
            selected_customers = set(
                request.form.getlist('customer_ids')
            )

            # Validate promotion information
            if not promo_name or len(promo_name) > 100:
                raise ValueError(
                    "Please enter a valid promotion name."
                )
            if promo_type not in [
                'Email', 'Flyer', 'Catalog', 'Markdown'
            ]:
                raise ValueError("Invalid promotion type.")
            if finish_date < start_date:
                raise ValueError(
                    "End date cannot be before start date."
                )

            # Validate selected products and prices
            featured_products = []
            for product in products:
                product_id = product['Product_ID']
                price = request.form.get(
                    'price_' + str(product_id), ''
                ).strip()
                if price:
                    try:
                        promo_price = Decimal(price)
                    except InvalidOperation:
                        raise ValueError(
                            "Please enter a valid promotional price."
                        )
                    if (
                        not promo_price.is_finite()
                        or promo_price < 0
                        or promo_price > product['List_Price']
                        or promo_price != promo_price.quantize(Decimal('0.01'))
                    ):
                        raise ValueError(
                            "Promotional prices must be between "
                            "zero and the regular list price, "
                            "with no more than two decimal places."
                        )
                    featured_products.append(
                        (product_id, promo_price)
                    )
            if not featured_products:
                raise ValueError(
                    "Enter a promotional price for at least one product."
                )

            # Validate selected customers against database results
            eligible_customers = {
                str(customer['Customer_ID'])
                for customer in customers
            }
            if not selected_customers.issubset(
                eligible_customers
            ):
                raise ValueError(
                    "One or more selected customers are not eligible."
                )
            if promo_type in ['Email', 'Flyer', 'Catalog']:
                if not selected_customers:
                    raise ValueError(
                        "Please select at least one customer."
                    )

            # 5. Insert promotion into database
            cursor.execute("""
                INSERT INTO PROMOTION
                (
                    Promo_Name,
                    Promo_Type,
                    Start_Date,
                    End_Date
                )
                VALUES (%s, %s, %s, %s);
            """, (
                promo_name,
                promo_type,
                start_date,
                finish_date
            ))
            promo_id = cursor.lastrowid

            # 6. Insert featured products and promotional prices
            for product_id, promo_price in featured_products:
                cursor.execute("""
                    INSERT INTO PROMOTION_PRODUCT
                    (
                        Promo_ID,
                        Product_ID,
                        Promo_Price
                    )
                    VALUES (%s, %s, %s);
                """, (
                    promo_id,
                    product_id,
                    promo_price
                ))

            # 7. Simulate distribution
            # No actual emails are sent.
            sent_count = 0
            if promo_type != 'Markdown':
                for customer_id in selected_customers:
                    cursor.execute("""
                        INSERT INTO PROMOTION_SENT
                        (
                            Promo_ID,
                            Customer_ID,
                            Sent_Date
                        )
                        SELECT %s, Customer_ID, %s
                        FROM CUSTOMER
                        WHERE Customer_ID = %s
                        AND Marketing_Opt_In = 1
                        AND Cust_Email IS NOT NULL
                        AND TRIM(Cust_Email) <> '';
                    """, (
                        promo_id,
                        today,
                        int(customer_id)
                    ))
                    sent_count += cursor.rowcount

            # Save all records as one transaction
            conn.commit()
            if promo_type == 'Markdown':
                session['marketing_success'] = (
                    f"Promotion '{promo_name}' created successfully "
                    f"with {len(featured_products)} featured products."
                )
            else:
                session['marketing_success'] = (
                    f"Promotion '{promo_name}' created successfully. "
                    f"Distribution simulated for {sent_count} customers."
                )
            return redirect(url_for(
                'marketing',
                category=category,
                days=days
            ))
    except ValueError as e:
        if conn:
            conn.rollback()
        error_message = str(e)
    except Exception as e:
        if conn:
            conn.rollback()
        print("Marketing error:", e)
        error_message = "Unable to process the promotion."
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()
    return render_template(
        'marketing.html',
        username=session.get('username', 'Manager'),
        categories=categories,
        category=category,
        days=days,
        products=products,
        customers=customers,
        today=today.isoformat(),
        end_date=end_date.isoformat(),
        csrf_token=session['marketing_csrf'],
        success=success_message,
        error=error_message
    )


# Maintain supplier prices and display reorder recommendations.
@app.route('/products-suppliers', methods=['GET', 'POST'])
def products_suppliers():
    if session.get('role', '').lower() != 'manager':
        return redirect('/staff')
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    if request.method == 'POST':
        supplier_id = request.form['supplier_id']
        product_id = request.form['product_id']
        supplier_price = request.form['supplier_price']
        try:
            from decimal import Decimal
            price = Decimal(supplier_price)
            if not price.is_finite() or price < 0:
                raise ValueError("Invalid supplier price.")
            cursor.execute("""
                UPDATE SUPPLIER_PRODUCT
                SET Supplier_Price = %s
                WHERE Supplier_ID = %s
                AND Product_ID = %s;
            """, (price, supplier_id, product_id))
            conn.commit()
        except Exception as e:
            conn.rollback()
            cursor.close()
            conn.close()
            return "Could not update supplier price.", 400
        cursor.close()
        conn.close()
        return redirect('/products-suppliers')

    # Retrieve products and supplier prices
    cursor.execute("""
        SELECT PRODUCT.Product_ID,
               PRODUCT.Product_Name,
               PRODUCT.Qty_On_Hand,
               PRODUCT.Reorder_Point,
               SUPPLIER.Supplier_ID,
               SUPPLIER.Supplier_Name,
               SUPPLIER.Supplier_Email,
               SUPPLIER.Supplier_Phone,
               SUPPLIER_PRODUCT.Supplier_Price
        FROM PRODUCT
        JOIN SUPPLIER_PRODUCT
            ON PRODUCT.Product_ID = SUPPLIER_PRODUCT.Product_ID
        JOIN SUPPLIER
            ON SUPPLIER_PRODUCT.Supplier_ID = SUPPLIER.Supplier_ID
        ORDER BY PRODUCT.Product_Name,
                 SUPPLIER_PRODUCT.Supplier_Price;
    """)
    products = cursor.fetchall()

    # Use existing view for reorder recommendations
    cursor.execute("""
        SELECT *
        FROM V_REORDER;
    """)
    reorder_items = cursor.fetchall()
    reorder_columns = cursor.column_names
    cursor.close()
    conn.close()
    return render_template(
        'products_suppliers.html',
        products=products,
        reorder_items=reorder_items,
        reorder_columns=reorder_columns
    )


# Validate incoming stock against supplier-product records and update inventory.
@app.route('/receive-shipment', methods=['GET', 'POST'])
def receive_shipment():
    if not session.get('staff_id'):
        return redirect('/staff')
    if session.get('role') not in ['Employee', 'Manager']:
        return "Access denied", 403
    products = []
    success_message = session.pop('shipment_success', None)
    error_message = None
    today = datetime.now(
        ZoneInfo('Pacific/Honolulu')
    ).date()
    conn = None
    cursor = None
    try:
        conn = get_db_connection()
        if conn is None:
            raise ValueError("Could not connect to MySQL.")
        cursor = conn.cursor(dictionary=True)
        if request.method == 'POST':
            product_id = int(request.form['product_id'])
            supplier_id = int(request.form['supplier_id'])
            quantity = int(request.form['quantity'])
            received_date = datetime.strptime(
                request.form['received_date'],
                '%Y-%m-%d'
            ).date()
            if quantity <= 0:
                raise ValueError("Quantity must be greater than zero.")
            if received_date > today:
                raise ValueError("Arrival date cannot be in the future.")

            # Verify product and supplier relationship
            query = """
            SELECT PRODUCT.Product_Name,
                   SUPPLIER.Supplier_Name
            FROM PRODUCT
            JOIN SUPPLIER_PRODUCT
                ON PRODUCT.Product_ID =
                   SUPPLIER_PRODUCT.Product_ID
            JOIN SUPPLIER
                ON SUPPLIER_PRODUCT.Supplier_ID =
                   SUPPLIER.Supplier_ID
            WHERE PRODUCT.Product_ID = %s
            AND SUPPLIER.Supplier_ID = %s
            AND PRODUCT.Is_Active = 1;
            """
            cursor.execute(query, (product_id, supplier_id))
            shipment = cursor.fetchone()
            if shipment is None:
                raise ValueError("Invalid product or supplier.")

            # Update product inventory
            query = """
            UPDATE PRODUCT
            SET Qty_On_Hand = Qty_On_Hand + %s,
                Last_Received_Date = CASE
                    WHEN Last_Received_Date IS NULL
                    OR Last_Received_Date < %s
                    THEN %s
                    ELSE Last_Received_Date
                END
            WHERE Product_ID = %s;
            """
            cursor.execute(query, (
                quantity,
                received_date,
                received_date,
                product_id
            ))
            conn.commit()
            session['shipment_success'] = (
                f"Received {quantity} × "
                f"{shipment['Product_Name']} from "
                f"{shipment['Supplier_Name']}. "
                f"Inventory updated successfully."
            )
            return redirect('/receive-shipment')
    except ValueError as e:
        if conn:
            conn.rollback()
        error_message = str(e)
    except Exception as e:
        if conn:
            conn.rollback()
        print("Shipment error:", e)
        error_message = "Unable to receive shipment."
    try:
        if cursor:
            query = """
            SELECT PRODUCT.Product_ID,
                   PRODUCT.Product_Name,
                   PRODUCT.Qty_On_Hand,
                   SUPPLIER.Supplier_ID,
                   SUPPLIER.Supplier_Name
            FROM PRODUCT
            JOIN SUPPLIER_PRODUCT
                ON PRODUCT.Product_ID =
                   SUPPLIER_PRODUCT.Product_ID
            JOIN SUPPLIER
                ON SUPPLIER_PRODUCT.Supplier_ID =
                   SUPPLIER.Supplier_ID
            WHERE PRODUCT.Is_Active = 1
            ORDER BY PRODUCT.Product_Name,
                     SUPPLIER.Supplier_Name;
            """
            cursor.execute(query)
            products = cursor.fetchall()
    except Exception as e:
        print(e)
        error_message = "Unable to retrieve products."
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()
    return render_template(
        'receive_shipment.html',
        products=products,
        today=today.isoformat(),
        success=success_message,
        error=error_message,
        staff_name=session.get('staff_name', 'Staff'),
        staff_role=session.get('role')
    )


# Start the local Flask development server.
if __name__ == '__main__':
    app.run(debug=True, port=5001)
