-- ========================================================================================================================================
--                                                          FINANCIAL RECONCILIATION
-- ========================================================================================================================================                                           

------Calculate completed sales before joining customer information-----------------------------
with a as(
SELECT count(distinct o.orderid)Source_completed_orders,count(*)source_order_items,sum((quantity*unitprice)*(1-discountpct))source_net_sales
FROM port_ORDERITEMS OI JOIN PORT_ORDERS o ON OI.ORDERID=O.ORDERID  where STATUS='Completed'),
-------------Calculate completed sales after joining customer information-------------------------
b as(
select count(distinct o.orderid)joined_completed_orders,count(*)joined_order_items,sum((quantity*unitprice)*(1-discountpct))joined_net_sales
FROM port_ORDERITEMS OI
JOIN PORT_ORDERS o ON OI.ORDERID=O.ORDERID  
left join port_customers c on o.customerid=c.customerid
where status='Completed')
--------------comparing order counts,items rows and net sales to detect discrepencies----------------------------------------------
select Source_completed_orders,source_order_items,round(source_net_sales,2)source_net_sales,
joined_completed_orders,joined_order_items,round(joined_net_sales,2)joined_net_sales,joined_net_sales-source_net_sales as Revenu_Diff
from a cross join b
; 