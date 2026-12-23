
--===================================================================================================================================
--                                            1. CATEGORY DISCOUNT AND PROFITABILITY
--====================================================================================================================================

select P.category,count(distinct ORDERID)total_completed_orders,sum(QUANTITY)total_units_sold,
sum(Gross_Sales)Total_Gross_Sales,round(sum(net_sales),2)total_netsales,Round(sum(Gross_Sales)-sum(Net_Sales),2)total_discount_value,
ROUND((sum(Gross_Sales)-Sum(Net_Sales))*100/NULLIF(sum(Gross_Sales),0),2)as Effective_Discount_PCT,round(SUM(NET_SALES)-SUM(UNITCOST*QUANTITY),2)
AS GROSS_PROFIT,ROUND((SUM(NET_SALES)-SUM(UNITCOST*QUANTITY))*100/NULLIF(SUM(NET_SALES),0),2)Gross_Profit_Margin_Pct
from port_products p left join VW_PORT_ORDERS_CLEAN vS on p.productid=vs.productid AND STATUS='Completed'
GROUP BY P.category;
--====================================================================================================================================
               -- 2. PRODUCT-LEVEL PROFITABILITY/identify products that are generating sales but have relatively low profit margins.
--====================================================================================================================================               
WITH A AS(
select p.productid,P.PRODUCTNAME,SUM(O.QUANTITY)Total_Units_sold,coalesce(sum(net_sales),0)total_netsales,
count(case when O.status='Completed' then O.orderid enD)AS cOMPLETED_cOUNT,
coalesce(sum(net_sales),0)-coalesce(sum(unitcost*quantity),0)gross_profit,
round((coalesce(sum(net_sales),0)-coalesce(sum(unitcost*quantity),0))*100/nullif(sum(net_sales),0),2)gross_profit_margin_PCT
from port_products p left
join  vw_port_orders_clean o on p.productid=o.productid and status='Completed'
group by p.productid,P.PRODUCTNAME
order by gross_profit_margin_PCT)SELECT PRODUCTID,PRODUCTNAME,Total_Units_SOLD,Total_Netsales,GROSS_PROFIT,GROSS_PROFIT_MARGIN_PCT FROM(
SELECT PRODUCTID,PRODUCTNAME,Total_Units_SOLD,Total_Netsales,GROSS_PROFIT,GROSS_PROFIT_MARGIN_PCT,dense_rank()over(order by total_netsales desc)netsales_dr,
dense_rank()over(order by gross_profit_margin_PCT desc)GPM_DR,cOMPLETED_cOUNT FROM A)
WHERE COMPLETED_COUNT>=1
ORDER BY gross_profit_margin_PCT;
--==================================================================================================================================================
                                               -- 3. PRODUCT REVENUE CONTRIBUTION
--==================================================================================================================================================
with a as(
select vs.productid,productname,category,count(distinct orderid)Completed_Orders,sum(quantity)Units_Sold,sum(gross_sales)Gross_Sales,sum(net_sales)Net_Sales
from VW_PORT_ORDERS_CLEAN vs 
left join port_products pp on vs.productid=pp.productid where status='Completed'
group by vs.productid,productname,category),b as(
select sum(net_sales)total_cns from VW_PORT_ORDERS_CLEAN where status='Completed')
select productid,productname,category,Completed_Orders,Units_Sold,round(Gross_Sales,2)Gross_Sales,round(Net_Sales,2)Net_Sales,round(Net_Sales*100/total_cns,2)
Revenue_Contribution_Pct
from a cross join b
order by net_sales desc;
--===========================================================================================================================================================
--                                       4.HIGHEST AND LOWEST DISCOUNTED PRODUCTS
--===========================================================================================================================================================
with a as(select   productname,category,sum(net_sales),sum(quantity)units_sold,sum(unitcost)unitcost,round((sum(gross_sales)-sum(net_sales))*100/nullif(sum(gross_sales),0),2)disc
from VW_PORT_ORDERS_CLEAn vc join port_products pp on vc.productid=pp.productid 
where status='Completed' group by productname,category,status
order by category desc),max as(
select category,max(disc)highest_disc from a group by category),min as(
select category,min(disc)lowest_disc from a group by category)
select a.productname,a.category,a.units_sold,a.disc from a join max on a.category=max.category join min on a.category=min.category
where a.disc=max.highest_disc or a.disc=min.lowest_disc;
--===========================================================================================================================================================
--                                   5.Gross_Profit_Margin BY CATEGORY
--===========================================================================================================================================================
with a as(
select vs.productid,pp.productname,vs.net_sales,pp.category,pp.unitcost,vs.quantity,unitcost*quantity as TOTal_Production,vs.net_sales-(pp.unitcost*vs.quantity) as Total_GrossProfit
from VW_PORT_ORDERS_CLEAN vs join port_products pp on vs.productid=pp.productid 
where status='Completed'
order by vs.productid)
,b as(
select productid,productname,sum(net_sales)net_sales,sum(Total_Production)Total_Production,round(sum(net_sales)-sum(Total_Production),2) as Gross_Profit,
round((sum(net_sales)-sum(Total_Production))*100/nullif(sum(net_sales),0),2)gross_profit_margin
from a
group by productid,productname
order by gross_profit desc)
select category,sum(net_sales)total_net_sales,sum(total_production)total_product_cost,round(sum(net_sales)-sum(total_production),2) as Gross_Profit,
round((sum(net_sales)-sum(total_production))*100/nullif(sum(net_sales),0),2)gross_profit_margin from a
group by category
order by gross_profit desc;