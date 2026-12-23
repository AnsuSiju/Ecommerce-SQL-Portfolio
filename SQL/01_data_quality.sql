--==========================================================================================================================    ===================
---------------Missing discounts, customer regions and email address--------------------------
--==============================================================================================================================================
     select distinct vw.customerid,region,
     case when c.customerid is null then 'Customer not found' else 'No Missing Customer' END AS Customer_Status,
     CASE when c.customerid is null then 'Customer not found' when c.region is null then 'Missing Region' else 'Mo Missing Region' END as Region_Status,
     case when c.customerid is null then 'Customer not found' when c.email is null then 'Email Unknown' else 'No Unknown Email' end as Email_status,
    case WHEN discountpct is null then 'Missing Discount' else 'No Missing Discount'end as Discount_status
    from vw_port_orders_clean VW left join port_customers c on VW.customerid=c.customerid;
    
--=================================================================================================================================================
--Potential Duplicate Order Items
--==================================================================================================================================================
select * from (select poi.orderitemid,count(*)over(partition by vw.orderid,vw.productid,vw.unitprice,vw.quantity,vw.discountpct)potential_duplicate_cnt 
from port_orderitems poi 
left join vw_port_orders_clean vw
on vw.orderitemid=poi.orderitemid)where potential_duplicate_cnt>1;

--==================================================================================================================================================
--Unmatched CustomerIDs that provided revenue
--===================================================================================================================================================

select distinct o.customerid
from vw_port_orders_clean o left join port_customers c on o.customerid=c.customerid 
where c.customerid is null and status='Completed'
group by o.customerid
order by o.customerid desc;

--======================================================================================================================================================
--Missing Order Items from VW
--======================================================================================================================================================
select distinct c.orderitemid
from port_orderitems c left join vw_port_orders_clean o  on o.orderitemid=c.orderitemid 
where c.orderitemid is null 
group by c.orderitemid
order by  c.orderitemid desc;

