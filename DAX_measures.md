# Power BI DAX measures

Import `data/powerbi_sales_clean_sample.csv` as table **Sales** (or regenerate the full cleaned file by running the notebook), add a Date table, relate `Sales[Date]` to `Date[Date]`, then create these measures:

```DAX
Total Revenue = SUM ( Sales[Revenue] )

Total Orders = DISTINCTCOUNT ( Sales[Invoice] )

Total Customers = DISTINCTCOUNT ( Sales[CustomerID] )

Units Sold = SUM ( Sales[Quantity] )

Average Order Value = DIVIDE ( [Total Revenue], [Total Orders] )

Revenue per Customer = DIVIDE ( [Total Revenue], [Total Customers] )

Repeat Customers =
COUNTROWS (
    FILTER (
        VALUES ( Sales[CustomerID] ),
        CALCULATE ( DISTINCTCOUNT ( Sales[Invoice] ) ) > 1
    )
)

Repeat Customer Rate = DIVIDE ( [Repeat Customers], [Total Customers] )

Revenue Previous Month =
CALCULATE ( [Total Revenue], DATEADD ( 'Date'[Date], -1, MONTH ) )

Revenue MoM Growth % =
DIVIDE ( [Total Revenue] - [Revenue Previous Month], [Revenue Previous Month] )

Revenue YTD = TOTALYTD ( [Total Revenue], 'Date'[Date] )
```

Suggested visuals: KPI cards (Total Revenue, Total Orders, Average Order Value, Repeat Customer Rate), line chart of Total Revenue by month, bar chart of Total Revenue by Description (top 10 filter), bar chart by Country, and a table of customers by Revenue per Customer.
