-- 1. Create and select a fresh database for Saturday's practice
CREATE DATABASE IF NOT EXISTS week2_saturday;
USE week2_saturday;

-- 2. Table 1: zones
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS riders;
DROP TABLE IF EXISTS zones;

CREATE TABLE zones (
    zone_id INT PRIMARY KEY,
    zone_name VARCHAR(50)
);

INSERT INTO zones (zone_id, zone_name) VALUES
(1, 'Wakad'),
(2, 'Hinjewadi'),
(3, 'Pimple Gurav'),
(4, 'Baner'),
(5, 'Aundh'),
(6, 'Kharadi'),
(7, 'Viman Nagar');

-- 3. Table 2: riders (includes join_date + messy spaces for TRIM practice)
CREATE TABLE riders (
    rider_id INT PRIMARY KEY,
    rider_name VARCHAR(50),
    zone VARCHAR(50),
    join_date DATE
);

INSERT INTO riders (rider_id, rider_name, zone, join_date) VALUES
(101, '  Amit Sharma  ', 'Wakad', '2026-06-15'),
(102, 'Rahul Patil', 'Hinjewadi', '2026-07-01'),
(103, 'Suresh Deshmukh  ', 'Pimple Gurav', '2026-08-10'),
(104, '  Rohan Kulkarni', 'Baner', '2026-08-22'),
(105, 'Vikas Jadhav', 'Hinjewadi', '2026-09-05'),
(106, 'Sneha Joshi', 'Aundh', '2026-09-18'),
(107, 'Mahesh Shinde', 'Kharadi', '2026-10-02'),
(108, 'Ramesh Pawar', 'Wakad', '2026-10-14'),
(109, 'Priya Nair', 'Viman Nagar', '2026-11-01'),
(110, 'Akash Chavan', 'Hinjewadi', '2026-11-19');

-- 4. Table 3: deliveries (includes order_date, delivery_date, NULLs, and trailing spaces)
CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY,
    rider_id INT,
    customer_area VARCHAR(50),
    order_amount DECIMAL(10, 2),
    delivery_status VARCHAR(30),
    order_date DATE,
    delivery_date DATE
);

INSERT INTO deliveries (delivery_id, rider_id, customer_area, order_amount, delivery_status, order_date, delivery_date) VALUES
(201, 101, 'Wakad', 450.00, 'Delivered', '2026-10-05', '2026-10-05'),
(202, 101, 'Hinjewadi', 620.00, '  Delivered ', '2026-10-12', '2026-10-13'),
(203, 102, 'Hinjewadi', 320.00, 'Delivered', '2026-10-20', '2026-10-20'),
(204, 103, 'Pimple Gurav', 280.00, 'Cancelled', '2026-11-02', NULL),
(205, 104, 'Baner', 510.00, 'Delivered ', '2026-11-08', '2026-11-09'),
(206, 102, 'Wakad', 750.00, 'Delivered', '2026-11-15', '2026-11-15'),
(207, 105, 'Hinjewadi', NULL, 'Delivered', '2026-11-22', '2026-11-24'),
(208, 106, 'Aundh', 410.00, '  Delivered', '2026-11-28', '2026-11-28'),
(209, 101, 'Wakad', 550.00, 'Delivered', '2026-12-01', '2026-12-02'),
(210, 107, 'Kharadi', 620.00, 'Cancelled ', '2026-12-04', NULL),
(211, NULL, 'Baner', 480.00, 'Pending', '2026-12-10', NULL),
(212, 108, 'Wakad', 820.00, 'Delivered', '2026-12-12', '2026-12-12'),
(213, 109, 'Viman Nagar', 290.00, 'Delivered', '2026-12-14', '2026-12-15'),
(214, 110, 'Hinjewadi', 340.00, 'Delivered', '2026-12-15', '2026-12-15');

-- 5. Quick check to verify all 3 tables loaded

select rider_id ,
       trim(rider_name) as Clean_Name ,
	zone
    from riders 
    where rider_id in ( 
    select rider_id 
    from deliveries 
  where order_amount >= 600 );
  
select zone_id ,trim(zone_name) as New_Zone 
      from zones 
      where zone_name not in ( 
         select customer_area 
    from deliveries 
    where customer_area IS NOT NULL );
    
 select r.rider_id ,trim(r.rider_name) as Clean_name,
        r.zone
  from riders r
  where exists ( 
      select 1
      from deliveries d
  where d.rider_id = r.rider_id 
  and trim(d.delivery_status) ='Delivered'and
  datediff(d.delivery_date,d.order_date) = 0);
  
  select 
       avg(area_revenue) as avg_area_revenue,
       max(area_revenue) as high_area_revenue
 from (
     select customer_area,
       sum(coalesce(order_amount,0)) as area_revenue
       from deliveries
       where trim(delivery_status) ='Delivered'
       group by customer_area)
       as area_stats ;
       
 -- Comman Table Expretions With (WITH Clause)--
 
 with rider_revenue as (
			select rider_id,
                sum(coalesce(order_amount,0)) as total_revenue
          from deliveries 
          where trim(delivery_status) = 'Delivered'
          and rider_id IS NOT NULL 
          group by rider_id
          )
      select *
      from rider_revenue 
      where total_revenue >=600;
  
 with order_counts as (
           select rider_id ,
           count(*) as total_order 
	from deliveries
    where rider_id IS NOT NULL 
    group by rider_id 
    )
  select r.rider_id , 
        trim(r.rider_name) AS clean_name,
        oc.total_order
    from order_counts oc
     inner join riders r
     on oc.rider_id = r.rider_id
     order by total_order desc ;
     
    with area_stats as (
      select customer_area,
		     sum(coalesce(order_amount,0)) as total_revenue
        from deliveries 
        where trim(delivery_status) = 'Delivered'
        group by customer_area
        )
select total_revenue,customer_area
   from area_stats 
   where total_revenue > (select avg(total_revenue) 
    from area_stats);
    
   with clean_deliveries As (
          select customer_area,
          coalesce(order_amount,0) as clean_amount,
          trim(delivery_status) as clean_status 
       from deliveries
       ),
  zone_summary as (
        select customer_area,
        count(*) as total_order,
        sum(clean_amount) as delivery_revenue
      from clean_deliveries 
      where clean_status = 'Delivered' 
      group by customer_area
      )
	select *
      from zone_summary
      order by delivery_revenue desc;
      
 -- WINDOW FUMTION () 1 --
 -- RANK() , DENCE RANK(),ROW_NUMBER --
 
 select delivery_id, customer_area,
       coalesce(order_amount,0) as clean_amount,
      row_number() over (order by coalesce(order_amount,0) desc) as ROW_NUMER,
      rank() over (order by coalesce(order_amount,0) desc) as rnk,
      dense_rank () over( order by coalesce(order_amount,0) desc ) as dencernk
      from deliveries 
    where trim(delivery_status) = 'Delivered';
    
   select rider_id ,
         trim(rider_name) as clean_name ,
         join_date,
       row_number () over ( order by join_date asc ) as rider_rank
       from riders;
       
  select customer_area,delivery_id ,
         coalesce(order_amount,0) as clean_amount,
         dense_rank() over ( 
             partition by customer_area
             order by coalesce(order_amount,0) desc ) as rn
		from deliveries 
	where trim(delivery_status) = 'Delivered';
    
   with rn as (
        select customer_area , delivery_id,
		 coalesce(order_amount,0) as clean_amount,
         dense_rank () over(
          partition by customer_area
          order by coalesce(order_amount,0) desc ) as rnk
          from deliveries 
      where trim(delivery_status) = 'Delivered' )
   select * 
   from rn 
   where rnk = 1;
   
 -- Topics LEAD(),LAG(),running sum() Over()--
 
select delivery_id , order_date,
      coalesce(order_amount,0) as clean_amount,
      lag(coalesce(order_amount,0),1,0)
      over ( order by order_date, delivery_id )
      as pre_amount 
      from deliveries 
   where trim(delivery_status) = 'Delivered';   
   
select delivery_id , order_date,
       coalesce(order_amount,0) as clean_name ,
       lead(coalesce(order_amount,0),1,0)
       over ( order by order_date,delivery_id )
       as next_amount 
from deliveries 
where trim(delivery_status)= 'Delivered';

select delivery_id , order_date,
    coalesce(order_amount,0) as clean_amount,
    sum(coalesce(order_amount,0))
    over ( order by delivery_id,order_date) as New_Sum
    from deliveries 
   where trim(delivery_status) = 'Delivered';
   
select delivery_id ,order_date,
       customer_area,
	coalesce(order_amount,0)as clean_amount,
    sum(coalesce(order_amount,0))
      over (
	partition by customer_area 
	order by delivery_id ,order_date)
    as New_area_amount
  from deliveries
  where trim(delivery_status)= 'Delivered';
  
  
      
        
        