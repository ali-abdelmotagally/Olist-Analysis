# Olist E-Commerce Data Analysis

## Project Overview

A data analysis project exploring the Olist Brazilian E-Commerce Public Dataset.

The project combines SQL analysis, Python-based data cleaning and exploratory analysis, and Power BI visualizations. The EDA focuses on understanding data quality, investigating unusual values, documenting cleaning decisions, and preparing reliable data for analysis.

The notebook currently works with eight tables:

- Customers
- Sellers
- Orders
- Order Items
- Payments
- Products
- Reviews
- Product Category Name Translation

## Objectives

- Analyze sales and revenue trends.
- Identify top-performing product categories and sellers.
- Understand customer purchasing behavior.
- Investigate payment methods and payment data quality.
- Explore shipping costs and delivery performance.
- Examine customer reviews and satisfaction.
- Detect missing, inconsistent, and unusual values.
- Document appropriate cleaning decisions before building the Power BI model.

## Tools & Technologies

- **SQL Server:** Data exploration, validation, and business analysis.
- **Python:** Data cleaning and exploratory data analysis.
- **Jupyter Notebook:** Cleaning logic, outlier investigation, and EDA documentation.
- **Pandas and NumPy:** Data preparation and analysis.
- **Matplotlib and Seaborn:** Exploratory visual checks where useful.
- **Power BI:** Data modeling, DAX calculations, and interactive dashboards.

## Project Structure

- SQL queries for data exploration and business analysis.
- Jupyter Notebook for data cleaning and exploratory analysis.
- Power BI report for data modeling, calculations, and visualization.
- Cleaning decisions documented before the final reporting layer.

## EDA Findings

### Data cleaning

- Order and review date columns were converted to datetime format.
- Product column names containing spelling errors were corrected:
  - `product_name_lenght` → `product_name_length`
  - `product_description_lenght` → `product_description_length`
- Payment method labels were standardized by replacing underscores and applying consistent capitalization.
- Seller-city values contained spelling variations, accents, inconsistent spacing, abbreviations, and formatting issues. These values require standardization before reliable geographic grouping.
- Customer-city values were cleaned for consistent formatting.
- The `shipping_limit_date` field requires proper conversion from the original text column.

### Item price outliers

- Item prices are strongly right-skewed.
- The average item price is approximately **R$120.65**, while the median is approximately **R$74.99**.
- The maximum observed item price is approximately **R$6,735**.
- The IQR upper bound is approximately **R$277.40**, producing a number of high-price outlier candidates.
- These values were not automatically removed because high prices can be legitimate for categories such as computers, housewares, construction tools, and other expensive products.
- The recommended decision is to retain the values and flag them for investigation rather than deleting them.

### Freight values

- Freight value also contains extreme observations.
- Item price and freight value show a positive correlation of approximately **0.41**.
- This indicates that more expensive items may sometimes have higher freight values, but the relationship is not strong enough to treat price as the only explanation.
- Freight should remain separate from product price during analysis.

### Payment data

- Credit card is the dominant payment method in the dataset.
- The `not_defined` payment type appears only a small number of times.
- These rows should not be silently deleted from the raw data. They should be retained for audit purposes and excluded only from comparisons between clearly identified payment methods.
- `payment_value` represents the total amount recorded for a payment transaction, while `payment_installments` records the number of installments. The two fields should not be multiplied together.

### Review data

- Review scores fall within the expected one-to-five range.
- Review creation and answer timestamps require date conversion.
- Reviews may contain multiple records for the same order, so review-level and order-level analysis must be treated as different grains.

### Data-grain considerations

- Orders, order items, payments, and reviews do not have the same level of detail.
- Multiple item rows for one order are expected.
- Multiple payment rows may occur for one order.
- Multiple review rows may also occur for one order.
- Aggregations must therefore be performed at the correct grain before joining tables.

## Cleaning Decisions

- Preserve raw columns and create cleaned copies.
- Keep plausible price outliers and flag them for review.
- Keep freight outliers unless a clear business rule proves them invalid.
- Retain missing categories as missing or `Unknown` instead of inventing values.
- Preserve undefined payment records while excluding them from named-method comparisons.
- Standardize seller and customer cities in new columns without overwriting the original values.
- Use left joins when adding category translations so missing translations do not remove valid product or item records.
- Validate joins before using the cleaned data in Power BI.


## Dataset

Olist Brazilian E-Commerce Public Dataset.

Source: [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)


## Power BI Dashboard

![Dashboard overview](Dashboard_screenshots/overview.png)

![Sales analysis](Dashboard_screenshots/sales.png)

![Demographics analysis](Dashboard_screenshots/demographics.png)

![Ratings analysis](Dashboard_screenshots/ratings.png)