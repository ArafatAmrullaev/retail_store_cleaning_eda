# 🛒 Retail Store Sales — Data Cleaning & EDA Project

## 📌 Project Overview
This project demonstrates a **full data cleaning and exploratory data analysis (EDA) workflow** using the same messy retail sales dataset across **three tools**:

- **Python (Pandas)**
- **SQL**
- **Microsoft Excel**

The goal is to showcase how identical data quality issues can be identified, cleaned, and analyzed using different technologies — a common real-world analytics requirement.

---

## 📂 Dataset Description
The dataset contains transactional data from a retail store, including:

- Transaction and customer identifiers  
- Product categories and items  
- Pricing, quantity, and total spend  
- Payment method and sales channel  
- Transaction date  
- Discount information  

The raw data intentionally includes:
- Missing values  
- Inconsistent data types  

**Source:** https://www.kaggle.com/datasets/ahmedmohamed2003/retail-store-sales-dirty-for-data-cleaning/data

---

## 🧹 Data Cleaning Steps
The following cleaning steps were applied consistently across tools:

- Converted date columns to proper datetime format, discount column to boolean type 
- Identified and handled missing values  

---

## 🔍 Exploratory Data Analysis (EDA)
Key analyses performed:

- 📈 Revenue by product category  
- 🏷️ Impact of Discounts on Sales Behavior
- 🏬 Location-Based Spending Patterns (Online vs In-store)  
- 💳 Payment Method Distribution  
- 📅 Monthly Revenue Trend (2022–2025)

Visualizations were created using:
- **Matplotlib, Seaborn (Python)**
- **Pivot Tables & Charts (Excel)**

---

## 🛠 Tools & Technologies
- **Python**: pandas, matplotlib, seaborn  
- **SQL**: postgresql
- **Excel**: formulas, Pivot Tables, charts  

---

## 📊 Key Insights

- **Revenue by Category**  
   *Furniture* and *Electric Household Essentials* are the highest revenue-generating categories.  
   Although *Milk Products* have a higher number of transactions, *Furniture* contributes more to total revenue due to a significantly higher **price per unit**, indicating value-driven rather than volume-driven sales.

- **Impact of Discounts on Sales Behavior**  
   The **median quantity purchased remains stable** regardless of whether a discount is applied.  
   This suggests that discounts do not significantly alter customers’ typical purchase size or central spending behavior.

- **Location-Based Spending Patterns**  
   The **median spending** for *Online* and *In-store* transactions is nearly identical, indicating similar customer spending behavior across both sales channels.

- **Payment Method Distribution**  
   Market share is relatively evenly distributed among **Cash, Credit Card, and Digital Wallet** payments.  
   While no single payment method dominates, **Cash is the most preferred option**, accounting for approximately **34.3%** of all transactions.

- **Monthly Revenue Trend**  
   Revenue remains relatively stable over time with **mild seasonal fluctuations** and recurring peaks at the **beginning of each year**.  
   The sharp decline observed in the final period is caused by **incomplete data** and should not be interpreted as a business downturn.


---

## 🎯 Purpose of This Project
This project was created as a **portfolio piece** to demonstrate:
- Practical data cleaning skills  
- Tool-agnostic analytical thinking  
- Clear documentation and reproducibility  
- Business-oriented insights from raw data 

