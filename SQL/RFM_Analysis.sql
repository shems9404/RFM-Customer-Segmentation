
/* =========================================================
   RFM Customer Segmentation
   Database: AdventureWorks2022
   ========================================================= */


/* 1. تعیین تاریخ مرجع بر اساس آخرین سفارش موجود */

DECLARE @ReferenceDate DATE;

SELECT
    @ReferenceDate = DATEADD(DAY, 1, MAX(OrderDate))
FROM Sales.SalesOrderHeader;


/* 2. محاسبه شاخص‌های اولیه RFM برای هر مشتری */

WITH CustomerRFM AS
(
    SELECT
        H.CustomerID,
        MAX(H.OrderDate) AS LastOrderDate,

        -- تعداد سفارش‌های متمایز مشتری
        COUNT(DISTINCT H.SalesOrderID) AS Frequency,

        -- مجموع مبلغ فروش اقلام خریداری‌شده
        SUM(D.LineTotal) AS Monetary

    FROM Sales.SalesOrderHeader H
    INNER JOIN Sales.SalesOrderDetail D
        ON H.SalesOrderID = D.SalesOrderID

    GROUP BY
        H.CustomerID
),

/* 3. محاسبه Recency و آماده‌سازی شاخص‌های RFM */

RFM AS
(
    SELECT
        CustomerID,

        -- فاصله روز بین آخرین سفارش و تاریخ مرجع
        DATEDIFF(DAY, LastOrderDate, @ReferenceDate) AS Recency,

        Frequency,
        Monetary

    FROM CustomerRFM
),

/* 4. امتیازدهی به شاخص‌های RFM */

CustomerScoring AS
(
    SELECT
        CustomerID,
        Recency,
        Frequency,
        Monetary,

        -- Recency: مقدار کمتر بهتر است
        NTILE(5) OVER
        (
            ORDER BY Recency DESC
        ) AS R_Score,

        -- Frequency: امتیازدهی بر اساس تعداد واقعی سفارش‌ها
        CASE
            WHEN Frequency = 1 THEN 1
            WHEN Frequency = 2 THEN 2
            WHEN Frequency = 3 THEN 3
            WHEN Frequency BETWEEN 4 AND 5 THEN 4
            ELSE 5
        END AS F_Score,

        -- Monetary: مقدار بیشتر بهتر است
        NTILE(5) OVER
        (
            ORDER BY Monetary ASC
        ) AS M_Score

    FROM RFM
),

/* 5. ساخت امتیاز ترکیبی RFM و تعیین سگمنت اصلی مشتریان */

CustomerSegment AS
(
    SELECT
        *,
        CONCAT(R_Score, F_Score, M_Score) AS RFM_Score,

        CASE
            WHEN R_Score >= 4
                 AND F_Score >= 4
                 AND M_Score >= 4
                THEN 'High Value'

            WHEN R_Score >= 3
                 AND F_Score >= 4
                THEN 'Loyal'

            WHEN R_Score <= 2
                 AND (F_Score >= 4 OR M_Score >= 4)
                THEN 'At Risk'

            WHEN R_Score <= 2
                 AND F_Score <= 2
                 AND M_Score <= 2
                THEN 'Low Value'

            ELSE 'Others'
        END AS CustomerSegment

    FROM CustomerScoring
),

/* 6. تقسیم‌بندی تکمیلی مشتریان گروه Others */

CustomerSubSegment AS
(
    SELECT
        *,

        CASE
            WHEN CustomerSegment <> 'Others'
                THEN NULL

            WHEN F_Score BETWEEN 2 AND 3
                 AND M_Score = 4
                THEN 'Potential High Value'

            WHEN R_Score BETWEEN 1 AND 2
                 AND F_Score BETWEEN 1 AND 2
                 AND M_Score = 3
                THEN 'Dormant Customers'

            WHEN F_Score BETWEEN 2 AND 3
                 AND M_Score BETWEEN 1 AND 2
                THEN 'Low Engagement'

            ELSE 'Other Customers'
        END AS OtherSubSegment

    FROM CustomerSegment
)

/* 7. گزارش نهایی سگمنت‌ها و شاخص‌های عملکردی */

SELECT
    CustomerSegment,
    OtherSubSegment,

    COUNT(CustomerID) AS CustomerCount,

    -- میانگین شاخص‌های واقعی RFM
    ROUND(AVG(Recency * 1.0), 1) AS AvgRecency,
    ROUND(AVG(Frequency * 1.0), 1) AS AvgFrequency,
    ROUND(AVG(Monetary), 1) AS AvgMonetary,

    -- سهم هر سگمنت از کل درآمد
    SUM(Monetary) * 100.0
        / SUM(SUM(Monetary)) OVER () AS RevenueShare,

    -- سهم هر سگمنت از کل مشتریان
    COUNT(CustomerID) * 100.0
        / SUM(COUNT(CustomerID)) OVER () AS CustomerShare

FROM CustomerSubSegment

GROUP BY
    CustomerSegment,
    OtherSubSegment

ORDER BY
    CustomerCount DESC;
