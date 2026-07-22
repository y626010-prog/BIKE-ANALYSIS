USE bike;
GO

/*
📢 NOTE ON DATA SCOPE:
تم استبعاد بيانات سنة 2018 عمداً من التحليل نظراً لعدم اكتمال أشهر السنة في الداتا المتاحة.
تم التركيز بالكامل على سنتي 2016 و 2017 لضمان دقة المؤشرات المالية والبيعية وعدم تشويه النتائج.
*/

-- 1. المبيعات الإجمالية وعدد الأوردرات السنوية للشركة
SELECT 
    YEAR(o.order_date) AS Sales_Year,                  
    SUM(oi.total_order_item_price) AS Total_Sales,
    COUNT(DISTINCT o.order_id) AS Total_Orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE YEAR(o.order_date) IN (2016, 2017) 
GROUP BY YEAR(o.order_date)                            
ORDER BY Total_Sales DESC;



-- 2. نسبة مساهمة كل فرع من إجمالي مبيعات الشركة لكل سنة (2016 - 2017)
SELECT 
    YEAR(o.order_date) AS Sales_Year,
    s.store_name AS Store_Name,
    CAST(SUM(oi.total_order_item_price) AS DECIMAL(10,2)) AS Store_Sales,
    
    CAST((SUM(oi.total_order_item_price) / SUM(SUM(oi.total_order_item_price)) OVER(PARTITION BY YEAR(o.order_date))) * 100 AS DECIMAL(5,2)) AS Percentage_Of_Year_Total
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE YEAR(o.order_date) IN (2016, 2017)
GROUP BY YEAR(o.order_date), s.store_name
ORDER BY Sales_Year ASC, Percentage_Of_Year_Total DESC;


-- 3. مبيعات فرع Baldwin Bikes وتوزيعها على الفئات (2016 - 2017)
-- 3. مبيعات فرع Baldwin Bikes وتوزيعها على الفئات لكل سنة (2016 - 2017)
SELECT 
    YEAR(o.order_date) AS Sales_Year,
    c.category_name AS Category_Name,
    CAST(SUM(oi.total_order_item_price) AS DECIMAL(10,2)) AS Category_Sales,
  
    CAST((SUM(oi.total_order_item_price) / SUM(SUM(oi.total_order_item_price)) OVER(PARTITION BY YEAR(o.order_date))) * 100 AS DECIMAL(5,2)) AS Category_Percentage_Of_Year_Total
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
WHERE s.store_name = 'Baldwin Bikes' 
  AND YEAR(o.order_date) IN (2016, 2017)
GROUP BY YEAR(o.order_date), c.category_name
ORDER BY Sales_Year ASC, Category_Percentage_Of_Year_Total DESC;


-- 4. مقارنة نسب قطع المخزون الحالي بالقطع المباعة فعلياً (2016 - 2017)
WITH CombinedQuantities AS (
    SELECT 
        s.store_name AS Store_Name,
        c.category_name AS Category_Name,
        b.brand_name AS Brand_Name,
        ISNULL(Sales_Qty.Total_Units_Sold, 0) AS Total_Units_Sold,
        ISNULL(Stock_Qty.Total_Stock_Quantity, 0) AS Total_Stock_Quantity
    FROM stores s
    CROSS JOIN categories c
    CROSS JOIN brands b
    LEFT JOIN (
        SELECT o.store_id, p.category_id, p.brand_id, SUM(oi.quantity) AS Total_Units_Sold
        FROM orders o
        JOIN order_items oi ON o.order_id = oi.order_id
        JOIN products p ON oi.product_id = p.product_id
        WHERE YEAR(o.order_date) IN (2016, 2017) 
        GROUP BY o.store_id, p.category_id, p.brand_id
    ) Sales_Qty ON s.store_id = Sales_Qty.store_id AND c.category_id = Sales_Qty.category_id AND b.brand_id = Sales_Qty.brand_id
    LEFT JOIN (
        SELECT stk.store_id, p.category_id, p.brand_id, SUM(stk.quantity) AS Total_Stock_Quantity
        FROM stocks stk
        JOIN products p ON stk.product_id = p.product_id
        GROUP BY stk.store_id, p.category_id, p.brand_id
    ) Stock_Qty ON s.store_id = Stock_Qty.store_id AND c.category_id = Stock_Qty.category_id AND b.brand_id = Stock_Qty.brand_id
    WHERE Sales_Qty.Total_Units_Sold IS NOT NULL OR Stock_Qty.Total_Stock_Quantity IS NOT NULL
)
SELECT 
    Store_Name, Category_Name, Brand_Name, Total_Units_Sold,
    CAST((CAST(Total_Units_Sold AS DECIMAL(10,2)) / NULLIF(SUM(Total_Units_Sold) OVER(PARTITION BY Store_Name), 0)) * 100 AS DECIMAL(5,2)) AS Sales_Qty_Percentage_Of_Store,
    Total_Stock_Quantity,
    CAST((CAST(Total_Stock_Quantity AS DECIMAL(10,2)) / NULLIF(SUM(Total_Stock_Quantity) OVER(PARTITION BY Store_Name), 0)) * 100 AS DECIMAL(5,2)) AS Stock_Qty_Percentage_Of_Store
FROM CombinedQuantities
ORDER BY Store_Name ASC, Sales_Qty_Percentage_Of_Store DESC;


-- 5. تحليل أداء وتأثير الموظفين على مستوى المبيعات والأوردرات (2016 - 2017)
SELECT 
    s.store_name AS Store_Name,
    CONCAT(stf.first_name, ' ', stf.last_name) AS Employee_Name,
    COUNT(DISTINCT o.order_id) AS Total_Orders_By_Staff,
    CAST(SUM(oi.total_order_item_price) AS DECIMAL(10,2)) AS Employee_Total_Sales,
    CAST((SUM(oi.total_order_item_price) / SUM(SUM(oi.total_order_item_price)) OVER()) * 100 AS DECIMAL(5,2)) AS Sales_Percentage_Of_Grand_Total
FROM stores s
JOIN staffs stf ON s.store_id = stf.store_id
JOIN orders o ON stf.staff_id = o.staff_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE YEAR(o.order_date) IN (2016, 2017)
GROUP BY s.store_id, s.store_name, stf.staff_id, stf.first_name, stf.last_name
ORDER BY Store_Name ASC, Employee_Total_Sales DESC;


-- 6. فحص تفصيلي لتنوع وعدد المنتجات والبراندات المتاحة بالمخازن (المرتبطة بفترة 2016 - 2017)
SELECT 
    s.store_name AS Store_Name,
    COUNT(DISTINCT p.brand_id) AS Total_Brands_Available, 
    COUNT(DISTINCT st.product_id) AS Total_Unique_Products, 
    SUM(st.quantity) AS Total_Items_In_Stock 
FROM stores s
JOIN stocks st ON s.store_id = st.store_id
JOIN products p ON st.product_id = p.product_id
WHERE st.product_id IN (
    
    SELECT DISTINCT oi.product_id 
    FROM orders ord
    JOIN order_items oi ON ord.order_id = oi.order_id
    WHERE YEAR(ord.order_date) IN (2016, 2017)
)
GROUP BY s.store_id, s.store_name;



-- 7. دراسة تذبذب وموسمية المبيعات حسب شهور السنة (مقارنة دقيقة ومفصولة بين 2016 و 2017)
SELECT 
    YEAR(o.order_date) AS Sales_Year, 
    s.store_name AS Store_Name,
    COUNT(CASE WHEN MONTH(o.order_date) = 1 THEN o.order_id END) AS [Jan_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 2 THEN o.order_id END) AS [Feb_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 3 THEN o.order_id END) AS [Mar_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 4 THEN o.order_id END) AS [Apr_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 5 THEN o.order_id END) AS [May_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 6 THEN o.order_id END) AS [Jun_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 7 THEN o.order_id END) AS [Jul_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 8 THEN o.order_id END) AS [Aug_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 9 THEN o.order_id END) AS [Sep_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 10 THEN o.order_id END) AS [Oct_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 11 THEN o.order_id END) AS [Nov_Orders],
    COUNT(CASE WHEN MONTH(o.order_date) = 12 THEN o.order_id END) AS [Dec_Orders],
    COUNT(o.order_id) AS Total_Year_Orders
FROM stores s
JOIN orders o ON s.store_id = o.store_id
WHERE YEAR(o.order_date) IN (2016, 2017) AND o.order_status = 4 
GROUP BY YEAR(o.order_date), s.store_id, s.store_name
ORDER BY Sales_Year ASC, Total_Year_Orders DESC;


-- 1. إضافة عمود الشريحة التسويقية لجدول العملاء (لو مش موجود)
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('customers') AND name = 'customer_segment')
BEGIN
    ALTER TABLE customers ADD customer_segment VARCHAR(50);
END;
GO

-- 2. تصنيف وتحديث العملاء بناءً على إجمالي الإنفاق الفعلي (2016 - 2017)
WITH CustomerTotalSpending AS (
    SELECT 
        o.customer_id,
        SUM(oi.total_order_item_price) AS Total_Spent
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 4 
      AND YEAR(o.order_date) IN (2016, 2017) 
    GROUP BY o.customer_id
)
UPDATE c
SET c.customer_segment = CASE 
    WHEN cts.Total_Spent < 1500 THEN 'Low-Ticket Casual'
    WHEN cts.Total_Spent BETWEEN 1500 AND 4999.99 THEN 'Mid-Range Buyer'
    WHEN cts.Total_Spent BETWEEN 5000 AND 9999.99 THEN 'High-Ticket VIP'
    WHEN cts.Total_Spent >= 10000 THEN 'Whale / Super VIP'
    ELSE 'No Purchases' 
END
FROM customers c
LEFT JOIN CustomerTotalSpending cts ON c.customer_id = cts.customer_id;
GO

-- 3. توزيع وعدد شرائح العملاء على مستوى كل فرع (2016 - 2017)
SELECT 
    s.store_name AS Store_Name,
    ISNULL(c.customer_segment, 'No Purchases') AS Customer_Segment,
    COUNT(DISTINCT c.customer_id) AS Total_Customers
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 4 
  AND YEAR(o.order_date) IN (2016, 2017) 
GROUP BY s.store_name, c.customer_segment
ORDER BY Store_Name, Total_Customers DESC;


-- 1. قياس العلاقة بين كفاءة الكاش الصافي، عدد الفواتير، ومتوسط قيمة الفاتورة (2016 - 2017)
WITH OrderTotals AS (
    SELECT o.store_id, o.order_id, SUM(oi.total_order_item_price) AS Order_Grand_Total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE YEAR(o.order_date) IN (2016, 2017) AND o.order_status = 4
    GROUP BY o.store_id, o.order_id
)
SELECT 
    s.store_name AS Store_Name,
    CAST(SUM(ot.Order_Grand_Total) AS DECIMAL(10,2)) AS Total_Sales,
    COUNT(DISTINCT ot.order_id) AS Total_Orders_Count,
    CAST(AVG(ot.Order_Grand_Total) AS DECIMAL(10,2)) AS Average_Order_Value
FROM stores s
JOIN OrderTotals ot ON s.store_id = ot.store_id
GROUP BY s.store_id, s.store_name
ORDER BY Total_Sales DESC;


-- 2. فحص اللوجستيات: توزيع قطع المخزون ومتوسط أيام شحن الطلبات (2016 - 2017)
WITH StoreShipping AS (
    SELECT store_id, AVG(DATEDIFF(DAY, order_date, shipped_date)) AS Avg_Days_To_Ship
    FROM orders
    WHERE YEAR(order_date) IN (2016, 2017) AND shipped_date IS NOT NULL 
    GROUP BY store_id
),
StoreStocks AS (
    SELECT store_id, COUNT(DISTINCT product_id) AS Unique_Products_In_Stock, SUM(quantity) AS Total_Items_In_Stock
    FROM stocks
    GROUP BY store_id
)
SELECT 
    s.store_name AS Store_Name,
    stk.Unique_Products_In_Stock,
    stk.Total_Items_In_Stock,
    shp.Avg_Days_To_Ship
FROM stores s
LEFT JOIN StoreStocks stk ON s.store_id = stk.store_id
LEFT JOIN StoreShipping shp ON s.store_id = shp.store_id;


-- 3. تتبع وتحليل الفواتير الملغاة أو المعلقة (Order Status Check) (2016 - 2017)
SELECT 
    s.store_name AS Store_Name,
    o.order_status AS Order_Status_Code,
    COUNT(o.order_id) AS Total_Orders
FROM stores s
JOIN orders o ON s.store_id = o.store_id
WHERE YEAR(o.order_date) IN (2016, 2017)
GROUP BY s.store_name, o.order_status
ORDER BY Store_Name, Order_Status_Code;


-- 4. فحص استراتيجية تسعير العجل والخصومات الممنوحة للفواتير المكتملة (2016 - 2017)
WITH InvoiceVals AS (
    SELECT order_id, SUM(total_order_item_price) AS Order_Invoice_Value
    FROM order_items
    GROUP BY order_id
)
SELECT 
    s.store_name AS Store_Name,
    CAST(AVG(iv.Order_Invoice_Value) AS DECIMAL(10,2)) AS Avg_Invoice_Value,
    CAST(MIN(oi.list_price) AS DECIMAL(10,2)) AS Min_Bike_Price_Sold,
    CAST(MAX(oi.list_price) AS DECIMAL(10,2)) AS Max_Bike_Price_Sold,
    CAST(AVG(oi.discount) * 100 AS DECIMAL(5,2)) AS Avg_Discount_Percentage
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN InvoiceVals iv ON o.order_id = iv.order_id
WHERE YEAR(o.order_date) IN (2016, 2017) AND o.order_status = 4
GROUP BY s.store_id, s.store_name;


-- 5. كشف العجز الإستراتيجي للمخزون: الطرح الفعلي للكميات المباعة من المتاحة (2016 - 2017)
WITH SalesSummary AS (
    SELECT o.store_id, p.category_id, ISNULL(SUM(oi.quantity), 0) AS Total_Units_Sold
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status = 4
      AND YEAR(o.order_date) IN (2016, 2017) 
    GROUP BY o.store_id, p.category_id
),
StockSummary AS (
    SELECT st.store_id, p.category_id, ISNULL(SUM(st.quantity), 0) AS Current_Stock
    FROM stocks st
    JOIN products p ON st.product_id = p.product_id
    GROUP BY st.store_id, p.category_id
)
SELECT 
    s.store_name AS Store_Name,
    c.category_name AS Category_Name,
    ISNULL(sl.Total_Units_Sold, 0) AS Total_Units_Sold,
    ISNULL(sk.Current_Stock, 0) AS Current_Stock,
    (ISNULL(sl.Total_Units_Sold, 0) - ISNULL(sk.Current_Stock, 0)) AS [Sold_Minus_Stock]
FROM stores s
CROSS JOIN categories c
LEFT JOIN SalesSummary sl ON s.store_id = sl.store_id AND c.category_id = sl.category_id
LEFT JOIN StockSummary sk ON s.store_id = sk.store_id AND c.category_id = sk.category_id
ORDER BY Store_Name, [Sold_Minus_Stock] ASC;


-- 6. مقارنة حجم سحب ومبيعات البراندات بين الفروع الثلاثة (2016 - 2017)
SELECT 
    b.brand_name AS Brand_Name,
    SUM(CASE WHEN s.store_name = 'Baldwin Bikes' THEN oi.quantity ELSE 0 END) AS Baldwin_Sales,
    SUM(CASE WHEN s.store_name = 'Santa Cruz Bikes' THEN oi.quantity ELSE 0 END) AS Santa_Cruz_Sales,
    SUM(CASE WHEN s.store_name = 'Rowlett Bikes' THEN oi.quantity ELSE 0 END) AS Rowlett_Sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN brands b ON p.brand_id = b.brand_id
JOIN stores s ON o.store_id = s.store_id
WHERE o.order_status = 4 
  AND YEAR(o.order_date) IN (2016, 2017) 
GROUP BY b.brand_id, b.brand_name
ORDER BY Baldwin_Sales DESC;









