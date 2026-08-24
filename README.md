# 📊 Supply Chain Analysis — SQL & Power BI

An end-to-end **Supply Chain & E-Commerce Analytics** project using **MySQL, SQL, Power BI, and DAX** to analyze sales, customers, products, shipping performance, order status, and delivery delays.

---

## 📌 Project Overview

This project analyzes supply-chain and e-commerce order data to generate actionable business insights.

The project covers:

- 📈 Sales performance
- 👥 Customer behavior and revenue contribution
- 🛍️ Product and category performance
- 🚚 Shipping and delivery performance
- 📦 Order status analysis
- ⏱️ Delivery delay analysis
- ❌ Cancellation and fraud analysis
- ⭐ Dimensional / Star-schema data modeling
- 📊 Power BI KPI and dashboard reporting

The SQL layer includes analytical queries, reusable views, business analysis, and a **fact and dimension data model** used for analytical reporting.

---

## 🛠️ Tools & Technologies

| Technology | Purpose |
|---|---|
| **MySQL** | Data exploration, transformation, analytical queries, views, and dimensional modeling |
| **Microsoft Power BI** | Interactive dashboards and business reporting |
| **DAX** | KPI calculations and analytical measures |
| **Data Modeling** | Fact and dimension / Star-schema design |
| **Git & GitHub** | Version control and project documentation |

---

## 📁 Project Structure

```text
Supply_Chain_Analysis/
│
├── PowerBI/
│   └── Supply_Chain_Analysis.pbix
│
├── SQL/
│   └── supply_db.sql
│
├── Screenshots/
│   ├── Overview.png
│   ├── Customer_analysis.png
│   ├── Product_analysis.png
│   └── Delayed_orders.png
│
└── README.md
```

---

# 🗄️ SQL Analysis

The SQL script works with the `supply_db` database and analyzes the main source tables.

### Source Tables

- `orders`
- `ordered_items`
- `customer_information`
- `departments`
- `product_categories`
- `products_info`
- `data_dictionary`

### Source Data

| Table | Rows |
|---|---:|
| `orders` | 2,152 |
| `data_dictionary` | 999 |
| `ordered_items` | 4,783 |
| `customer_information` | 4,461 |
| `departments` | 12 |
| `product_categories` | 51 |
| `products_info` | 72 |

The SQL script also validates core data counts, including:

- **2,152 distinct orders**
- **72 distinct products**

---

## 🔎 SQL Business Analysis

### Transaction Analysis

The project performs transaction-level analysis including:

- Order count by transaction type
- Filtering specific cities from analysis
- Excluding suspected-fraud orders where required
- Order status analysis

### 👥 Customer Analysis

Customer-level analysis includes:

- Customer order aggregation
- Completed-order analysis
- Top customers based on completed orders
- Customer city and state analysis
- Total sales by customer

A reusable `customer_orders` view is created by joining:

```text
orders
   │
   ├── ordered_items
   │
   └── customer_information
```

---

## 🚚 Shipping Compliance

A `shipment_status` view is created to classify shipments into different delivery categories:

| Shipment Category |
|---|
| `Cancelled_shipment` |
| `within_schedule` |
| `On_Time` |
| `Upto 2 days of delay` |
| `Beyond 2 days of delay` |

Delayed orders are further analyzed based on **shipping mode**.

---

## ❌ Cancellation Analysis

Cancellation percentage is calculated at the state level using:

```text
Cancellation % =
Cancelled Orders / Total Orders
```

For this analysis, the following statuses are treated as cancelled:

- `CANCELED`
- `SUSPECTED_FRAUD`

---

## 🏢 Department & Shipping Analysis

The project analyzes order performance by:

- Department
- Shipping mode
- Closed / completed order status

Departments are filtered based on a minimum number of closed / completed orders for meaningful analysis.

---

# ⭐ Dimensional Data Model

The SQL script builds a dimensional model for analytical reporting using a **Star Schema** approach.

### Dimension Tables

- `Dim_Date`
- `Dim_Customer`
- `Dim_Product`
- `Dim_Geography`
- `Dim_Shipping`

### Fact Table

- `Fact_Order_Sales`

The fact table contains operational and business metrics including:

- Order ID
- Order Item ID
- Quantity Sold
- Sales Amount
- Real Shipping Days
- Scheduled Shipping Days
- Shipping Delay Days

Surrogate keys are used to connect the fact table with the dimension tables.

### Data Model

```text
                     Dim_Date
                        │
                        │
Dim_Customer ─── Fact_Order_Sales ─── Dim_Product
                        │
                        │
                 Dim_Geography
                        │
                        │
                  Dim_Shipping
```

---

# 📈 Analytical SQL Queries

The SQL script includes analytical queries for:

- Revenue by department and quarter
- Top products by revenue
- Average shipping delay by shipping mode
- Percentage of late deliveries by shipping mode
- Revenue by customer segment
- Top states by revenue

### Analytical Flow

```text
Fact_Order_Sales
       ↓
Dimension Tables
       ↓
Business Analysis
       ↓
Power BI Reporting
```

---

# 📊 Power BI Dashboard

The Power BI report contains four analytical pages:

1. **Overview**
2. **Customer Analysis**
3. **Product Analysis**
4. **Delayed Orders**

---

## 1️⃣ Overview

The Overview dashboard provides a high-level view of business performance.

### KPIs

- Total Orders
- Total Sales
- Total Customers
- Total Products
- % Delayed Orders

### Visualizations

- Sales & Orders Trend
- Sales by Segment
- Orders by Shipping Mode
- Orders by Status

---

## 2️⃣ 👥 Customer Analysis

The Customer Analysis page focuses on customer behavior and sales contribution.

### KPIs

- Total Customers
- Average Order Value

### Visualizations

- Sales by Segment
- Top 10 Customers
- Total Customers by State
- Orders per Customer Distribution

### Top 10 Customers

The customer table provides:

- First Name
- Last Name
- City
- State
- Total Sales

---

## 3️⃣ 🛍️ Product Analysis

The Product Analysis page focuses on product, category, and department performance.

### KPIs

- Total Products
- Total Sales

### Visualizations

- Top 10 Products by Sales
- Sales by Category → Product
- Top 10 Products by Revenue
- Price vs Quantity Sold
- Sales by Department

This analysis helps identify:

- High-revenue products
- Top-performing categories
- High-performing departments
- Product price and quantity relationships

---

## 4️⃣ 🚚 Delayed Orders

The Delayed Orders page focuses on shipping performance and delivery delays.

### KPIs

- Total Orders
- % Delayed Orders

### Visualizations

- Delayed Order Detail
- Total Orders by Order State
- % Delayed Orders Trend
- Delayed Orders by Status
- Average Delay by Shipping Mode
- Delayed Orders by Shipping Mode

### Delayed Order Details

The detailed table includes:

- Order ID
- First Name
- Last Name
- Order City
- Shipping Mode
- Delay Days

---

# 📌 Key Dashboard Metrics

The current Power BI report presents approximately:

| KPI | Value |
|---|---:|
| **Total Orders** | 2,152 |
| **Total Sales** | ₹9,62,397 |
| **Total Products** | 72 |
| **Total Customers** | ~2K |
| **Average Order Value** | 447.21 |
| **Delayed Orders** | 26.3% |

> **Note:** KPI values reflect the current Power BI report configuration and may change based on filters, data refreshes, or model updates.

---

# 🧮 Power BI Measures

The report uses DAX measures for core business KPIs and operational analysis.

### Measures Used

- Total Sales
- Total Orders
- Total Customers
- Total Products
- Total Quantity Sold
- Delayed Orders
- % Delayed Orders
- Average Shipping Delay
- Cancelled Orders
- Fraud Suspected Orders
- Repeat Customers
- Repeat Customer Rate
- Average Order Value

### Example DAX Measures

#### Cancelled Orders

```DAX
Canceled Orders =
CALCULATE(
    [Total Orders],
    orders[Order_Status] = "CANCELED"
)
```

#### Fraud Suspected Orders

```DAX
Fraud Suspected Orders =
CALCULATE(
    [Total Orders],
    orders[Order_Status] = "SUSPECTED_FRAUD"
)
```

#### Delay Days

```DAX
Delay Days =
SUMX(
    orders,
    orders[Real_Shipping_Days] -
    orders[Scheduled_Shipping_Days]
)
```

---

# 🎯 Business Questions Addressed

This project can be used to answer questions such as:

- What is the overall sales and order performance?
- Which customer segment generates the most revenue?
- Which products generate the highest revenue?
- Which departments contribute the most sales?
- Which customers are the top contributors to revenue?
- How are customers distributed across states?
- Which shipping modes have higher delivery delays?
- What percentage of orders are delayed?
- How do delays vary by order status?
- Which states have higher cancellation percentages?
- What is the relationship between product price and quantity sold?
- How does revenue vary across departments and time?

---

# 🚀 How to Run the Project

## 🗄️ SQL Setup

### 1. Install MySQL

Install and open **MySQL Server / MySQL Workbench**.

### 2. Load the SQL Script

Open:

```text
SQL/supply_db.sql
```

### 3. Create and Use the Database

The script starts with the `supply_db` database.

Execute the SQL sections in sequence.

The script contains:

- Database setup
- Source-data exploration
- Data validation
- Analytical queries
- SQL views
- Business analysis
- Dimensional table creation
- Fact table creation
- Dimension table creation
- Data loading
- Analytical queries using the dimensional model

---

## 📊 Power BI Setup

### 1. Install Power BI Desktop

Open:

```text
PowerBI/Supply_Chain_Analysis.pbix
```

### 2. Configure Data Source

If Power BI prompts for a database connection, configure the required **MySQL data source**.

### 3. Refresh the Model

Refresh the Power BI model after connecting to the source database.

### 4. Explore the Dashboard

Interact with:

- Filters
- Slicers
- Cross-highlighting
- KPI cards
- Charts
- Tables
- Maps
- Visual interactions

---

# 📷 Dashboard Preview

### Overview

<img width="593" height="328" alt="Overview" src="https://github.com/user-attachments/assets/f5d52e95-f6c8-4d8a-bb91-8ad8d38307f7" />

### Customer Analysis

<img width="591" height="331" alt="Customer_analysis" src="https://github.com/user-attachments/assets/1c82854b-d7bd-46ab-aed0-5e4ee0ce48b0" />

### Product Analysis

<img width="598" height="333" alt="Product_analysis" src="https://github.com/user-attachments/assets/aab8caf3-008a-4943-bf1a-e222ea782ea1" />

### Delayed Orders

<img width="595" height="333" alt="Delayed_orders" src="https://github.com/user-attachments/assets/21d681e6-04fd-4253-93d4-81f5ec4ef73a" />

---

# 💡 Project Highlights

- SQL-based business analysis
- Complex joins across multiple source tables
- Reusable SQL views
- Shipment compliance classification
- Cancellation and fraud analysis
- Dimensional / Star-schema data modeling
- Fact and dimension table design
- Surrogate key implementation
- Power BI KPI development
- DAX-based business measures
- Interactive sales dashboard
- Customer analytics
- Product analytics
- Shipping and delivery analytics
- Geographic analysis
- Time-based analysis
- Git and GitHub version control

---

# 📂 Repository Contents

| Folder / File | Description |
|---|---|
| `PowerBI/` | Power BI dashboard file |
| `SQL/` | MySQL database and analytical SQL script |
| `Screenshots/` | Dashboard preview images |
| `README.md` | Project documentation |

---

# 👩‍💻 Author

### Shrutika

**Data Science | Data Analytics | SQL | Power BI | Python**

---

## 📄 License

This project is intended for **learning, portfolio, and demonstration purposes**.
