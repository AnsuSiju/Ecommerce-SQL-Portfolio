 --==============================================================================================================================
 --                                  E-COMMERCE ANALYTICS PORTFOLIO
 --                                   CLEANED AND ANALYTICAL VIEWS
 --==============================================================================================================================
 
 CREATE OR REPLACE VIEW VW_PORT_ORDERS_CLEAN AS 
  with a as(
select oi.orderitemID,oi.ORDERID,o.CUSTOMERID,o.ORDERDATE,o.STATUS,o.CHANNEL,oi.PRODUCTID,oi.QUANTITY,oi.UNITPRICE,oi.DISCOUNTPCT,
count(*)over(partition by oi.ORDERID,o.CUSTOMERID,o.ORDERDATE,o.STATUS,o.CHANNEL,oi.PRODUCTID,oi.QUANTITY,oi.UNITPRICE,oi.DISCOUNTPCT)dup_cnt,
(oi.QUANTITY*oi.UNITPRICE)GROSS_SALES,(oi.QUANTITY*oi.UNITPRICE)*(1-oi.DISCOUNTPCt)net_sales
from port_orders o join port_orderitems oi on o.orderid=oi.orderid),B AS(
select orderitemID,ORDERID,CUSTOMERID,ORDERDATE,STATUS,CHANNEL,PRODUCTID,QUANTITY,UNITPRICE,DISCOUNTPCT,GROSS_SALES,NET_SALES,
CASE WHEN DISCOUNTPCT IS NULL THEN 'Missing Discount' 
when dup_cnt>1 then 'Potential Duplicate'
ELSE 'No Flag' END as Quality_Flag FROM A)
SELECT "ORDERITEMID","ORDERID","CUSTOMERID","ORDERDATE","STATUS","CHANNEL","PRODUCTID","QUANTITY","UNITPRICE","DISCOUNTPCT","GROSS_SALES","NET_SALES",
"QUALITY_FLAG" FROM B;

--==============================================================================================================================
--                              CUSTOMER DATA CLEANING
--==============================================================================================================================


  CREATE OR REPLACE VIEW VW_PORT_CUSTOMERS_CLEAN AS 
  With A as(select CUSTOMERID,CUSTOMERNAME,CASE WHEN REGION IS NULL THEN 'UNKNOWN' ELSE REGION END AS REGION,
EMAIL,SIGNUPDATE from PORT_CUSTOMERS),b as(
SELECT CUSTOMERID,CUSTOMERNAME,REGION,EMAIL,SIGNUPDATE,CASE WHEN REGION='UNKNOWN' THEN 'Missing Region' else 'Available' end as Region_Flag,
Case WHEN EMAIL IS NULL THEN 'Missing Email' else 'Available' end as Email_Flag FROM A)
SELECT"CUSTOMERID","CUSTOMERNAME","REGION","EMAIL","SIGNUPDATE","REGION_FLAG","EMAIL_FLAG" FROM B;
--===================================================================================================================================
--                   CUSTOMER REVENUE ANALYSIS VIEW
--===================================================================================================================================
CREATE OR REPLACE  VIEW VW_PORT_CUSTOMERS_REV AS 
  WITH A AS(
select c.customerid,vs.quantity,Case when C.REGION is null then 'Unknown' else C.region end as Region,vs.net_sales,vs.orderid from PORT_CUSTOMERS C 
left join VW_PORT_ORDERS_CLEAN Vs 
ON Vs.CUSTOMERID=C.CUSTOMERID and
vs.status='Completed'),b as(
SELECT CUSTOMERID,Region,coalesce(COUNT(DISTINCT ORDERID),0)Total_Orders,coalesce(SUM(Quantity),0)Total_Units,coalesce(sum(net_sales),0)Total_Net_Sales,
ROUND(coalesce(sum(net_sales),0)/nullif(count(distinct orderid),0),2)as Average_Order_Value,Dense_Rank()over(order by coalesce(sum(net_sales),0) desc)dr  from a
group by CUSTOMERID,region),c as(
select sum(Total_Net_Sales)matched_ns from b),unmatched as(
select Vs.CUSTOMERID,C.Region,COUNT(DISTINCT Vs.ORDERID)Total_Orders,SUM(Vs.QUANTITY)Total_Units,sum(net_sales)Total_Net_Sales,
sum(net_sales)/COUNT(Distinct Vs.ORDERID)Average_Order_Value from VW_PORT_ORDERS_CLEAN Vs left join port_customers c on Vs.Customerid=c.customerid
where c.customerid is null and status='Completed'
GROUP BY VS.CUSTOMERID,c.Region),tot_cus as(
select Customerid,Region,Total_Orders,Total_Units,Total_Net_Sales,Average_Order_Value from b
union all
select Customerid,Case when Region is null then 'Unknown' else Region end as Region,Total_Orders,Total_Units,Total_Net_Sales,Average_Order_Value 
from unmatched)
select "CUSTOMERID","REGION","TOTAL_ORDERS","TOTAL_UNITS","TOTAL_NET_SALES","AVERAGE_ORDER_VALUE" from tot_cus;

--========================================================================================================================================
--                  CUSTOMER RECENCY FREQUENCY MONETARY ANALYSIS
--========================================================================================================================================

  CREATE OR REPLACE VIEW VW_PORT_CUSTOMER_RFM AS 
  with a as(
SELECT DISTINCT c.CUSTOMERID,MIN(o.ORDERDATE)First_Purchase_Date,MAX(o.ORDERDATE)Last_Purchase_Date,COUNT(DISTINCT o.ORDERID)Total_Orders_cnt,
COALESCE(SUM(o.NET_SALES),0)NET_SALES,
last_day(DATE '2025-12-01')MONTH_END,trunc(max(o.orderdate))date_m,last_day(DATE '2025-12-01')-trunc(max(o.orderdate))Days_Since_Last_Purchase
from VW_PORT_CUSTOMERS_REV c left join VW_PORT_ORDERS_CLEAN o on c.customerid=o.customerid 
and status='Completed' AND o.ORDERDATE < DATE '2026-01-01'
group by c.customerid
)
select "CUSTOMERID","FIRST_PURCHASE_DATE","LAST_PURCHASE_DATE","TOTAL_ORDERS_CNT","NET_SALES","MONTH_END","DATE_M",
"DAYS_SINCE_LAST_PURCHASE" from a;
--===========================================================================================================================================
--        PORT SCORE IN PERCENTILE RANKS
--===========================================================================================================================================
CREATE OR REPLACE VIEW VW_PORT_SCORE AS 
  WITH A AS(
Select customerid,
Days_Since_Last_Purchase as Recency_Days,PERCENT_RANK()OVER(ORDER BY Days_Since_Last_Purchase DESC)R_PR,
coalesce(Total_Orders_CNT,0) as Frequency,PERCENT_RANK()OVER(order by Total_Orders_CNT)f_pr,
coalesce(net_sales,0) as Monetary,percent_rank()over(order by net_sales)M_PR
from VW_Port_customer_RFM
WHERE coalesce(Total_Orders_CNT,0)>0),B AS(
select CUSTOMERID,Recency_Days,Frequency,Monetary,LEAST(5,FLOOR(R_PR*5)+1)R_PR_SCORE,
LEAST(5,FLOOR(F_PR*5)+1)F_PR_SCORE,LEAST(5,FLOOR(M_PR*5)+1)M_PR_SCORE FROM A)
Select CUSTOMERID,Recency_Days,Frequency,Monetary,r_pr_score as r,f_pr_score as f,m_pr_score as m,
(r_pr_score+f_pr_score+m_pr_score)rfm_total,(r_pr_score||f_pr_score||m_pr_score)RFM_Code from b;



