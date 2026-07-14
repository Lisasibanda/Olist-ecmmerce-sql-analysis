# Olist E-Commerce SQL Analysis

## Overview
This is my second self-taught data analytics project, following on from my [PaySim mobile money analysis](#) which I did in Excel. For this one, I wanted to push myself further and actually build a relational database from scratch in MySQL, rather than working with one flat file — mainly because joins across multiple tables were a weak spot for me going into my DP-600 exam, and I wanted real practice, not just theory.

I used the Olist Brazilian e-commerce dataset (about 1.5 million rows across 9 tables) and worked through the whole process myself: designing the schema, loading the data, hitting (and fixing) a bunch of real errors along the way, and writing queries to answer actual business questions about delivery performance, revenue, customer retention, payment methods, and regional satisfaction.

## Dataset
Source: [Olist Brazilian E-Commerce Public Dataset (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
9 CSV files covering customers, orders, order items, products, sellers, payments, reviews, and geolocation — imported into a normalized MySQL schema with enforced foreign key relationships.

## Tools
- MySQL 8.0 / MySQL Workbench
- `LOAD DATA INFILE` for bulk import (~1.5M rows total)

## Database Design
Full schema and import script: [`schema_and_import.sql`](./schema_and_import.sql)

9 tables, normalized with foreign key constraints:
`customers`, `orders`, `order_items`, `order_payments`, `order_reviews`, `products`, `sellers`, `geolocation`, `product_category_name_translation`

Notable data handling decisions:
- Used `NULLIF()` to convert blank CSV fields into proper NULLs for numeric and date columns (rather than letting imports fail).
- Temporarily disabled foreign key checks during the `products` import to accommodate a small number of category-name inconsistencies in the raw Kaggle file — a known, documented quirk of this dataset.
- Used `OPTIONALLY ENCLOSED BY` and adjusted escape handling for the `order_reviews` import, since free-text customer comments contain irregular quoting.

## Key Findings

**1. Review coverage**
768 orders (0.77%) have no associated customer review.

**2. Revenue by category**
Top 5 categories by total revenue: Health & Beauty (R$1.26M), Watches & Gifts (R$1.21M), Bed/Bath/Table (R$1.04M), Sports & Leisure (R$988K), Computers & Accessories (R$912K). Watches & Gifts earns nearly as much as the top category from roughly half the item volume, indicating a high price-per-item category compared to volume-driven categories like Bed/Bath/Table.

**3. Delivery performance by category**
Highest late-delivery rates: Audio (12.71%), Fashion/Underwear/Beach (12.60%), Christmas Supplies (12.00%), Books/Technical (11.03%), Home Comfort (10.26%). None of the top-revenue categories appear among the least reliable for delivery.

**4. Customer retention**
Only 3.12% of customers (2,997 of 96,096) placed more than one order. Consistent with Olist's structure as a multi-seller marketplace, where buyers often shop by product/seller rather than returning to "Olist" as a brand.

**5. Payment behavior**
Credit card dominates at 73.92% of transactions, averaging 3.5 installments per purchase — reflecting Brazil's common "parcelamento" (interest-free installment) purchasing culture. Boleto (a cash-voucher payment method) still accounts for 19.04% of transactions, suggesting a meaningful share of customers without card access or preference.

**6. Regional satisfaction**
The lowest average review scores are concentrated in North/Northeast Brazilian states (Alagoas, Maranhão, Sergipe, Pará, Ceará) — all geographically distant from São Paulo, where most sellers are based. This aligns with the delivery-performance finding, suggesting shipping distance may be a contributing factor to lower satisfaction in these regions.

## Queries
Full set of analysis queries: [`analysis_queries.sql`](./analysis_queries.sql)

## Author's Note
I've spent the last few years working in merchant onboarding in fintech, so the payment method breakdown was the part I was genuinely most curious about going in — specifically whether boleto (Brazil's cash-voucher payment method) still held any real share against credit card. Turns out it does, at almost a fifth of transactions, which was more than I expected.

Building this database also forced me to actually understand join types and foreign keys properly, instead of just knowing the syntax. I hit real errors along the way (foreign key constraints blocking imports, duplicate data from re-running scripts, data type mismatches) and had to work through each one — which honestly taught me more than if everything had just worked first try.
