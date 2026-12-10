# Olist E-Commerce Business Intelligence Dashboard

An end-to-end Business Intelligence project that turns the **Olist Brazilian E-Commerce Public Dataset** into sales, customer, payment and delivery insights using PostgreSQL, Power Query and Power BI.

**Author:** Subhendu Tewary | **Roll No.:** SU24BCA221

## Objectives
- Store and organise source tables in PostgreSQL
- Prepare data using Power Query
- Build relationships and DAX measures in Power BI
- Create a three-page interactive dashboard
- Identify sales, customer, payment and delivery trends

## Tech Stack
| Stage | Tool |
|---|---|
| Dataset | Olist CSV files (9 tables) |
| Database | PostgreSQL + pgAdmin (`ecommerce_analytics`) |
| Preparation | Power Query |
| Analysis | Data model + DAX |
| Reporting | Power BI (3-page dashboard) |

## Data Model
`orders` is the main table. It links to `customers` (customer_id), `order_items` and `order_payments` (order_id). `order_items` links to `products` (product_id) and `sellers` (seller_id). Products link to English category translations. Geolocation is kept separate because postal-code prefixes repeat.

## Dashboards
1. **Sales Overview:** product sales BRL 13.59M, ~99K orders, average order value BRL 136.68
2. **Product & Customer Analysis:** 33K products, 74 categories, average price 120.65, repeat customer rate 3%
3. **Payment, Delivery & Satisfaction:** payment value BRL 16.01M, 92% on-time delivery, average review 4.09 / 5, ~8K late orders

## Key Insights
- Health & Beauty leads category sales (~BRL 1.26M)
- São Paulo (SP) has the largest customer concentration
- Credit cards make up ~BRL 12.54M (78.34%) of payment value
- Repeat customer rate is only ~3%, a retention opportunity

## Limitations
- Historical Brazilian data (mainly 2016–2018), not current performance
- Currency is BRL, not INR
- Product IDs are used because product names are not available
- No cost data, so profit cannot be calculated
- Different table granularities need care to avoid double-counting

## Repository Structure
```
├── README.md
├── presentation/
│   └── Olist_BI_Presentation.pptx
├── database/        # add your PostgreSQL .sql scripts here
├── powerbi/         # add your .pbix file here
└── dataset/         # add or link the Olist CSV files here
```

## Project Files (Google Drive)
Large project files (dataset, Power BI `.pbix`, database backups) are stored on Google Drive:
[Open Google Drive folder](https://drive.google.com/drive/folders/1QxrvlUyS6yxyHgQFlgjcWAs1kVKzd2nI)

## Dataset
[Olist Brazilian E-Commerce Public Dataset on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
