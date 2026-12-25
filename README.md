NovaCart Search Analytics: End-to-End Data Analyst Project

An end-to-end analysis of an e-commerce search funnel (impressions, clicks, add-to-carts, orders) using Excel, MySQL, Python (pandas, NumPy) and Power BI.

Business Problem

NovaCart wants to know which categories, products, keywords and devices turn searches into revenue, and where it is losing customers.

Dataset
Table	Rows	Description
search_events	25,000	One row per search (keyword, device, date)
search_product_performance	100,000	Products shown for each search (impressions, clicks, add-to-carts, orders, revenue)
orders	230	Order details and status
product_master	160	Product, category, brand, price
dim_calendar	181	Date table (Jan to Jun 2026)
Tools and Workflow
Excel: data cleaning (blank Customer_ID filled with "Guest", blank Order_Code filled with "NO_ORDER") and a pivot table.
MySQL: 5 tables loaded, 10 analysis queries (KPIs, categories, top products, keywords, devices, monthly trend, order status, zero-order products).
Python (pandas, NumPy): loading, data checks, grouping, merging, and exporting summary tables.
Power BI: star schema model, DAX measures, 4-page dashboard.
Key Metrics
100,000 impressions led to 2,436 clicks, then 752 add-to-carts, then 204 orders
Revenue: ₹81,02,007
CTR: 2.44% | Conversion rate: 0.20% | AOV: ₹39,715.72
Key Findings
Tablets perform best: CTR 3.84%, highest conversion and revenue per impression.
Smartphones get the most impressions but convert poorly (0.13%).
Assortment gap: there is no laptop under ₹50,000 and no smartphone under ₹30,000, yet "laptop under 50000" and "5g phone under 30000" are among the most searched keywords. Budget keywords make up about 26% of searches but give only 14 orders (about 4x lower conversion than the store average).
Mobile brings 68% of traffic but converts about 32% worse than Desktop.
53 products had zero orders but took about 30% of all impressions.
26 of 230 orders (11.3%) were cancelled or returned, which cost about ₹10.94 lakh.
June is the best month, driven by conversion rather than traffic.
Recommendations
Add products in the budget segments (laptops under ₹50,000, smartphones under ₹30,000).
Improve the mobile shopping experience (checkout flow, page speed).
Reduce impressions for zero-order products and promote high-converting ones such as tablets.
Investigate the reasons behind cancellations and returns.
Dashboard

Executive Summary Category Summary Products and Keywords Devices and Orders

Repository Structure
novacart-search-analytics/
├── data/          # cleaned CSV files
├── sql/           # MySQL scripts
├── python/        # pandas / NumPy scripts
├── output/        # exported summary tables
├── powerbi/       # .pbix dashboard file
├── screenshots/   # dashboard images
└── README.md
How to Reproduce
Create the MySQL database nova_cart_project and load the CSV files from data/.
Run the scripts in sql/ to see the SQL analysis.
Run the scripts in python/ (needs pandas and NumPy). Results are saved to output/.
Open the .pbix file in Power BI Desktop.
Author

Sk. Ajharuddin (Ayaan), M.A. Economics student GitHub: skajharuddin981-oss
