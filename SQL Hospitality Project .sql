create database Hospitality_Project;
use Hospitality_Project;
select* from dim_date;
select* from Dim_hotels;
select* from dim_rooms;
select* from fact_bookings;
select* from fact_aggregated_bookings;

# change date column from fact_aggregated_bookings to join tablee in future
UPDATE fact_aggregated_bookings
SET check_in_date = DATE_FORMAT(STR_TO_DATE(check_in_date, '%d-%b-%y'),'%Y-%m-%d');

# Generate KPI
#Total Revenue
select concat(round((sum(`revenue_realized`)/10000000),2)," Crore") as Total_Revenue from fact_bookings;
# Total Booking
select concat(round((count(`booking_id`)/1000),2)," Thousand") as Total_Bookings from fact_bookings;
#Occupancy Rate
select concat(round(((sum(successful_bookings)/sum(capacity))*100),2),"%") as `%occupancy` from fact_aggregated_bookings;
# Cancellation Rate
SELECT concat(round(((SUM(CASE WHEN booking_status = 'Cancelled' THEN 1 ELSE 0 END) * 1.0 / COUNT(*))
*100),2),"%") AS cancellation_rate
FROM fact_bookings;
# KPI Matrix
SELECT
    CONCAT(ROUND(SUM(revenue_realized) / 10000000, 2), ' Cr') AS Total_Revenue,
    CONCAT(ROUND(COUNT(booking_id) / 1000, 2), ' K') AS Total_Bookings,
    CONCAT(ROUND((SUM(successful_bookings) / SUM(capacity)) * 100, 2), '%') AS Occupancy_Rate,
    CONCAT(ROUND((SUM(CASE WHEN booking_status = 'Cancelled' THEN 1 ELSE 0 END) * 1.0 / COUNT(*)) * 100,2),'%') 
    AS Cancellation_Rate
FROM fact_bookings fb
JOIN fact_aggregated_bookings fab 
    ON fb.property_id = fab.property_id;

# Revenue Realised on weekday and Weekends
select 
if(weekday(`check_in_date`)>=5, "weekend","Weekday")Cwo,
Concat(Round((sum(revenue_realized)/10000000),2),"CR")Total_Revenue 
from fact_bookings
group by Cwo;
    
# revenue Analysis from booking Platform
SELECT booking_platform,
    -- Total Revenue in Crores
    CONCAT(ROUND(SUM(revenue_realized) / 10000000, 2), ' CR') AS Total_Revenue,
    -- Booking Count
    COUNT(booking_id) AS Total_bookings,
    -- Average Revenue Per Booking
    ROUND(AVG(revenue_realized), 2) AS Avg_revenue,
    -- Revenue Share %
    CONCAT(ROUND((SUM(revenue_realized) / (SELECT SUM(revenue_realized) FROM fact_bookings)) * 100,2),'%') AS `%Revenue`
FROM fact_bookings
GROUP BY booking_platform
ORDER BY SUM(revenue_realized) DESC;     -- descending order by revenue

# revenue by property name
Select a.property_name,CONCAT(ROUND(SUM(revenue_realized) / 10000000, 2), ' CR') as Total_Revenue
from dim_hotels as a join Fact_bookings as b
on a.property_id =b.property_id
group by Property_Name
order by sum(Revenue_realized)Desc;

# Revenue realize by room class and room category
Alter table dim_rooms change column room_id room_category varchar(20);
Select a.room_category,a.room_class, CONCAT(ROUND(SUM(b.revenue_realized) / 10000000, 2), ' CR') as Total_Revenue,
count(b.booking_id) as Total_booking
from dim_rooms as a join Fact_bookings as b
on a.room_category =b.room_category
group by room_category, room_class
order by sum(revenue_realized) desc;

#weekly trend analysis
SELECT 
    YEAR(a.check_in_date) AS Year_No,
    WEEK(a.check_in_date, 1) AS Week_No,  
    SUM(a.revenue_realized) AS Weekly_Revenue,
    COUNT(a.booking_id) AS Total_Bookings,
    SUM(b.capacity) AS Total_Capacity,
    SUM(b.successful_bookings) AS Successful_Bookings,
    ROUND((SUM(b.successful_bookings) / SUM(b.capacity)) * 100, 2) AS Occupancy_Percentage
FROM fact_bookings AS a
JOIN fact_aggregated_bookings AS b
    ON a.check_in_date = b.check_in_date
GROUP BY 
    YEAR(a.check_in_date),
    WEEK(a.check_in_date, 1)
ORDER BY 
    Year_No,
    Week_No;


SELECT 
    YEAR(check_in_date) AS Year_No,
    WEEK(check_in_date, 1) AS Week_No,
    SUM(revenue_realized) AS Weekly_Revenue,
    count(booking_id)As Total_Booking
    FROM fact_bookings
GROUP BY 
    YEAR(check_in_date),
    WEEK(check_in_date, 1)
ORDER BY 
    Year_No,
    Week_No;

