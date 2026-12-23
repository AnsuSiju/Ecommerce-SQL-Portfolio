--=====================================================================================================================================
---- 1. CUSTOMER RECENCY, FREQUENCY & MONETARY ANALYSIS
--======================================================================================================================================
select customerid,Total_orders_cnt as Frequency,net_sales as monetary,days_since_last_purchase as Recency from  VW_Port_customer_RFM;
--======================================================================================================================================
------------------Customer RFM- score through ntile or percent_rank--------------------------
--======================================================================================================================================
select customerid,recency_days,frequency,monetary,r,f,m,rfm_total,rfm_code from VW_PORT_SCORE;
--============================================================================================================================================
------------- 3. CUSTOMER SEGMENTATION & REVENUE CONTRIBUTION------------------------
With a as(
SELECT customerid,Recency_Days,Frequency,Monetary,case 
when r>=4 and f>=4 and m>=4 then 'Champions' 
when r<=2 and f>=3 and m>=3 then 'At Risk' 
when r>=3 and f>=3 then 'Loyal Customers' 
when r>=4 then 'Potential Loyalists' 
else 'Needs Attention'end as Customer_Segment
from VW_PORT_SCORE)
select Customer_Segment,count(customerid)Customer_Count,round(sum(Monetary),2)Total_Revenue,
round(sum(Monetary)*100/nullif((select sum(Monetary) from a),0),2)Revenue_Share_Pct from a
group by Customer_Segment;

