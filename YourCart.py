import pandas as pd

# Load datasets
customers = pd.read_csv("customers.csv")
products = pd.read_csv("products.csv")
orders = pd.read_csv("orders.csv")
order_items = pd.read_csv("order_items.csv")
payments = pd.read_csv("payments.csv")
ratings = pd.read_csv("ratings.csv")

# Convert date column
orders["order_date"] = pd.to_datetime(orders["order_date"])

# Merge datasets for analysis
sales_data = orders.merge(order_items, on="order_id") \
                   .merge(products, on="product_id")

# Create sales column
sales_data["sales"] = sales_data["quantity"] * sales_data["item_price"]

# -----------------------------
# Total Sales
# -----------------------------
total_sales = sales_data["sales"].sum()
print("Total Sales:", total_sales)

# -----------------------------
# Customers Purchased
# -----------------------------
customers_purchased = orders["customer_id"].nunique()
print("Customers Purchased:", customers_purchased)

# -----------------------------
# Happy Customers (Rating >=4)
# -----------------------------
happy_customers = ratings[ratings["rating"] >= 4].shape[0]
print("Happy Customers:", happy_customers)

# -----------------------------
# Sales Comparison (Current vs Last Year)
# -----------------------------
current_year = pd.Timestamp.now().year
last_year = current_year - 1

current_sales = sales_data[
    sales_data["order_date"].dt.year == current_year
]["sales"].sum()

last_year_sales = sales_data[
    sales_data["order_date"].dt.year == last_year
]["sales"].sum()

print("Current Year Sales:", current_sales)
print("Last Year Sales:", last_year_sales)

# -----------------------------
# Payment Status Analysis
# -----------------------------
payment_status = payments.groupby("payment_status")["amount"].sum()
print("\nPayment Status:\n", payment_status)

# -----------------------------
# Last Year Sales by Category
# -----------------------------
last_year_category = sales_data[
    sales_data["order_date"].dt.year == last_year
].groupby("category")["sales"].sum().sort_values(ascending=False)

print("\nLast Year Sales by Category:\n", last_year_category)

# -----------------------------
# Top 5 Customers
# -----------------------------
customer_sales = customers.merge(orders, on="customer_id") \
                          .merge(order_items, on="order_id")

customer_sales["sales"] = customer_sales["quantity"] * customer_sales["item_price"]

top_customers = customer_sales.groupby("customer_name")["sales"] \
                              .sum() \
                              .sort_values(ascending=False) \
                              .head(5)

print("\nTop Customers:\n", top_customers)

# -----------------------------
# Total Sales by Brand
# -----------------------------
brand_sales = sales_data.groupby("brand")["sales"] \
                        .sum() \
                        .sort_values(ascending=False)

print("\nSales by Brand:\n", brand_sales)

# -----------------------------
# Sales by Quarter
# -----------------------------
sales_data["quarter"] = sales_data["order_date"].dt.quarter

sales_by_quarter = sales_data.groupby("quarter")["sales"].sum()

print("\nSales by Quarter:\n", sales_by_quarter)

# -----------------------------
# Average Order Value
# -----------------------------
total_orders = sales_data["order_id"].nunique()

avg_order_value = total_sales / total_orders

print("\nAverage Order Value:", avg_order_value)
