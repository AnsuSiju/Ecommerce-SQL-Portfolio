--=======================================================================================================================================================
-- 1. CUSTOMER REVENUE ANALYSIS
-- Revenue and completed orders by customer
--=======================================================================================================================================================

SELECT
    CustomerID,
    Region,
    Total_Orders,
    Total_Units,
    ROUND(Total_Net_Sales, 2) AS Total_Net_Sales,
    Average_Order_Value
FROM VW_PORT_CUSTOMERS_REV
ORDER BY Total_Net_Sales DESC;
--=======================================================================================================================================================
-- CUSTOMER PURCHASE BEHAVIOUR
-- Repeat, one-time and no-purchase customers
--========================================================================================================================================================
WITH SEGMENT AS (
    SELECT
        CustomerID,
        Total_Orders,
        Total_Net_Sales,
        CASE
            WHEN Total_Orders = 0 THEN 'No Completed Purchase'
            WHEN Total_Orders = 1 THEN 'One-Time Customer'
            ELSE 'Repeat Customer'
        END AS Cus_Seg
    FROM VW_PORT_CUSTOMERS_REV
)
SELECT
    Cus_Seg,
    COUNT(*) AS Customer_Count,
    SUM(Total_Orders) AS Total_Orders,
    ROUND(SUM(Total_Net_Sales), 2) AS Total_Revenue,
    ROUND(
        SUM(Total_Net_Sales) * 100 /
        NULLIF(
            (SELECT SUM(Total_Net_Sales)
             FROM VW_PORT_CUSTOMERS_REV), 0
        ), 2
    ) AS Revenue_Share_Pct,
    ROUND(
        SUM(Total_Net_Sales) / NULLIF(COUNT(*), 0), 2
    ) AS Avg_Revenue_Per_Customer
FROM SEGMENT
GROUP BY Cus_Seg;

--=======================================================================================================================================
------------------------------------Regional revenue--------------------------------------------------
--====================================================================================================================================

select * from VW_PORT_CUSTOMERS_REV;
select region,count(customerid)Total_Customers,sum(Total_Orders),round(sum(total_net_sales),2)tot_reg_revenue,
count(case when total_orders>=1 then Customerid end)as Purchasing_Customers,
round(sum(total_net_sales)*100/(select sum(total_net_sales) from VW_PORT_CUSTOMERS_REV),2) as Revenue_Share_Pct,
round(sum(total_net_sales)/nullif(count(customerid),0),2)Avg_regRevenue_Per_Customer
from VW_PORT_CUSTOMERS_REV
group by region;

--===========================================================================================================================================
---SLIPPING AWAY CUSTOMERS
--===========================================================================================================================================
with a as(
SELECT C.CUSTOMERID,count(DISTINCT ORDERID)as Total_Completed_Orders ,max(orderdate)Last_Purchase_Date,sum(net_sales)Total_net_sales
from PORT_CUSTOMERS C LEFT JOIN vw_port_orders_clean O ON C.CUSTOMERID=O.CUSTOMErid and status='Completed'
where orderdate<Date '2026-01-01'
group by c.customerid)
select distinct customerid,Total_Completed_Orders,Last_Purchase_DATE,Total_Net_Sales,Date'2025-12-31'-Last_Purchase_Date as Days_Since_Last_Purchase from a
where (Date'2025-12-31'-Last_Purchase_Date) >60 and Total_Completed_Orders>=3 and Total_Net_Sales>2000
order by (Date'2025-12-31'-Last_Purchase_Date) desc;
