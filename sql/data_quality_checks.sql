create or replace procedure OLIST_DW.RAW.RUN_DATA_QUALITY_CHECKS() 
RETURNS VARCHAR 
LANGUAGE SQL 
AS
$$ 
BEGIN 
-- test 1 duplicate
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,comments)
select 'duplication customer_id','customers',case
when count(*)=0 then 'pass' else 'fail' end,count(*), 'checks duplicate customer_ids' from (SELECT CUSTOMER_ID
        FROM OLIST_DW.RAW.CUSTOMERS
        GROUP BY CUSTOMER_ID
        HAVING COUNT(*) > 1
);
-- test 2 missing
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,comments)
select'null validation','customers',case 
when count(*)=0 then 'pass' else 'fail' end,count(*),'check null validation check' from(select customer_id from OLIST_DW.RAW.CUSTOMERS where customer_id is null);
-- test 3 RECORD COUNT
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,comments) select 'record count','customers',case when count(*)=99441 then 'pass' else 'fail' end , ABS(COUNT(*)-99441) ,'check the record count' from OLIST_DW.RAW.CUSTOMERS;
-- test 4 zip code format validation
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,comments) select 'zipcode format','customers',case when count(*)=0 then 'pass' else 'fail' end,count(*),'check the zip code format' from(select customer_id,customer_zip_code_prefix from olist_dw.RAW.CUSTOMERS where not regexp_like(customer_zip_code_prefix,'^[0-9]{5}$'));
-- TEST 5 row count validation orders
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,comments) select 'items row count','orders',case when count(*)=99441 then 'pass' else 'fail' end ,count(*),'check orders row count ' from olist_dw.raw.orders;
-- test 6 items null validation
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'orders null validation','orders',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'check null validation' from (select order_id from olist_dw.raw.orders where order_id is null);
--test 7 items duplicate validation
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'orders duplicate validation','orders',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'orders duplicate validation' from (select order_id,count(*) from olist_dw.raw.orders group by order_id having count(*)>1);
-- test 8 referentail integrity
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'referential integrity','orders',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'referential integrity' from (select o.order_id,o.customer_id from olist_dw.raw.orders o left join olist_dw.raw.customers c on o.customer_id=c.customer_id where c.customer_id is null);
--test 9 range check 
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'range check','orders',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'range check' from olist_dw.raw.orders where order_purchase_timestamp> current_timestamp();
-- test 10 date validation
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'date validation','orders',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'check date validation' from olist_dw.raw.orders where order_delivered_customer_date <order_purchase_timestamp;
--test 11 status validation
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'status validation','orders',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'check status validation' from (select * from olist_dw.raw.orders where order_approved_at <order_purchase_timestamp);
-- test 12 order items row count
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'order items row count','order_items',case when count(*)=112650 then 'pass' 
else 'fail' end,count(*),'check order items row count validation' from olist_dw.raw.order_items;
-- test 13 order items null validation
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'order items null validation','order_items',case when
            NULL_ORDER_ITEM_ID
           + NULL_PRODUCT_ID
           + NULL_SELLER_ID
           + NULL_SHIPPING_LIMIT_DATE
           + NULL_PRICE
           + NULL_FREIGHT_VALUE = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END,
    NULL_ORDER_ITEM_ID
       + NULL_PRODUCT_ID
       + NULL_SELLER_ID
       + NULL_SHIPPING_LIMIT_DATE
       + NULL_PRICE
       + NULL_FREIGHT_VALUE,
'check order items null validation' from (select count_if(order_item_id is null) as null_order_item_id ,count_if(product_id is null) as null_product_id, count_if(seller_id is null) as null_seller_id,count_if(shipping_limit_date is null) as null_shipping_limit_date ,count_if(price is null) as null_price,count_if(freight_value is null) as null_freight_value from olist_dw.raw.order_items);
-- test 14 duplicate check
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'order items duplicate validation','order_items',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'check order items duplicate validation' from (select order_item_id,order_id from olist_dw.raw.order_items group by order_item_id,order_id having count(*)>1);
-- test 16 referential integrity
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'order items referential integrity','order_items',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'check order items referential integrity' from (select oi.order_id from olist_dw.raw.order_items oi left join olist_dw.raw.orders o on o.order_id=oi.order_id where o.order_id is null);
-- test 17 range check
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'price and freight range validation ','order_items',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'check price and freight range' from (select price from olist_dw.raw.order_items where price<=0 or freight_value<0);
-- --test 18 date validation
insert into olist_dw.RAW.DQ_validation_result(test_name,table_name,test_status,failure_count,
comments) select 'date validation','order_items',case when count(*)=0 then 'pass' 
else 'fail' end,count(*),'check date validation' from (select oi.order_id,oi.SHIPPING_LIMIT_DATE,o.ORDER_PURCHASE_TIMESTAMP from
olist_dw.raw.order_items oi join olist_dw.raw.orders o on o.order_id=oi.order_id where 
o.ORDER_PURCHASE_TIMESTAMP > oi.SHIPPING_LIMIT_DATE);
RETURN 'RUN DATA QUALITY CHECKS';
END;
$$;