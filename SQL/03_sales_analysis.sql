--==========================================================================================================================================
 -- 1.Company Sales KPIs      
 -- Business question:
 -- How is the company performing overall?
--==========================================================================================================================================
select count(distinct(orderid))Total_Completed_Orders,coalesce(SUM(Quantity),0)Total_Units_Sold,coalesce(sum(GROSS_SALES),0)Total_Gross_Sales,
round(coalesce(sum(NET_SALES),0),2)Total_NetSales,
round(coalesce(sum(GROSS_SALES),0)-coalesce(sum(NET_SALES),0),2)Total_Discount_Value,
round(coalesce(sum(NET_SALES),0)/nullif(count(distinct(orderid)),0),2)Average_Order_Value  from VW_PORT_ORDERS_CLEAN WHERE STATUS='Completed';


--============================================================================================================================================
--                                                          MONTHLY SALES REPORT
--
--============================================================================================================================================
-- 2. MONTHLY SALES TRENDS
-- Business question:
-- How does sales performance change over time?
---Months and order details with maximum and minimum revenue
--============================================================================================================================================
------------------------------------------Sales Performance Change over time-----------------------------------------------------------------
with a as(
select trunc(ORDERDATE,'mm')Sales_Month,count(distinct(orderid))Total_Completed_Orders,
coalesce(SUM(Quantity),0)Total_Units_Sold,
coalesce(sum(GROSS_SALES),0)Total_Gross_Sales,
round(coalesce(sum(NET_SALES),0),2)Total_NetSales,
round(coalesce(sum(GROSS_SALES),0)-coalesce(sum(NET_SALES),0),2)Total_Discount_Value,
round(coalesce(sum(NET_SALES),0)/nullif(count(distinct(orderid)),0),2)Average_Order_Value  from VW_PORT_ORDERS_CLEAN vw 
WHERE STATUS='Completed'
group by trunc(ORDERDATE,'mm')---OR EXTRACT extract(year from orderdate)
)
SELECT * FROM A ORDER BY Sales_Month;

---------------------------------------MIN AND MAX REVENUE MONTH AND ORDER DETAILS----------------------------------------------------------

with a as(
select trunc(ORDERDATE,'mm')Sales_Month,count(distinct(orderid))Total_Completed_Orders,
coalesce(SUM(Quantity),0)Total_Units_Sold,
coalesce(sum(GROSS_SALES),0)Total_Gross_Sales,
round(coalesce(sum(NET_SALES),0),2)Total_NetSales,
round(coalesce(sum(GROSS_SALES),0)-coalesce(sum(NET_SALES),0),2)Total_Discount_Value,
round(coalesce(sum(NET_SALES),0)/nullif(count(distinct(orderid)),0),2)Average_Order_Value  from VW_PORT_ORDERS_CLEAN vw 
WHERE STATUS='Completed'
group by trunc(ORDERDATE,'mm')---OR EXTRACT extract(year from orderdate)
order by total_netsales desc)

-------------------------------MONTH AND ORDER DATEILS WITH MAX NETSALES ----------------------------
(select Sales_Month,Total_Completed_Orders,Total_NetSales,Total_Units_Sold,Average_Order_Value from a 
order by Total_NetSales desc
Fetch first 1 rows only)Union All
-----------------------------MONTH AND ORDER DATEILS WITH MIN NETSALES-----------------------------
(select Sales_Month,Total_Completed_Orders,Total_NetSales,Total_Units_Sold,Average_Order_Value from a 
order by Total_NetSales 
Fetch first 1 rows only);
--==========================================================================================================================                                       
-- 3. SALES PERFORMANCE BY CHANNEL
-- Business question:
-- Which sales channels generate the most revenue?
--============================================================================================================================
With a AS(SELECT CHANNEL,SUM(net_sales)CHANNEL_DIS FROM VW_PORT_ORDERS_CLEAN where status='Completed'
GROUP BY CHANNEL),B AS(
select VWS.channel,count(distinct orderid)Completed_Orders,round(coalesce(sum(quantity),0),2)Units_Sold,round(coalesce(sum(gross_sales),0),2)Gross_Sales,
round(coalesce(sum(net_sales),0),2)Net_Sales,
round(coalesce(sum(net_sales),0)/nullif(count(distinct orderid),0),2)Average_Order_ValuE
from VW_PORT_ORDERS_CLEAN VWS
Where status='Completed'
group by VWS.channel)
, c as(
select sum(net_sales)net_sales from b)
SELECT B.CHANNEL,B.Completed_Orders,B.Units_Sold,B.Gross_Sales,B.Net_Sales,B.Average_Order_Value,
round(coalesce(a.channel_dis,0)*100/nullif(c.net_sales,0),2)Revenue_Contribution_Pct
FROM A JOIN B ON A.CHANNEL=B.CHANNEL cross join c 
;