-- Business Request-1: City-Level Fare and Trip Summary Report

create view `City-Level Fare and Trip Summary Report` as
select 
	city_name,
	count(*) as 'total_trips',
	round(avg(b.fare_amount/ b.distance_travelled_km),0) as 'avg_fare_per_km',
	round(avg(b.fare_amount),0) as 'avg_fare_per_trip',
	round(((count(*)/ (select count(*) from trips_db.fact_trips))*100),2) as  '%_contribution_to_total_trips'
from trips_db.dim_city a
Join trips_db.fact_trips b
	on a.city_id = b.city_id
group by city_name
order by total_trips desc
; 


-- Business Request-2: Monthly City-Level Trips Target Performance Report

create view `Monthly City-Level Trips Target Performance Report` as
Select
	city_name,
    date_format(c.month, '%M') as 'month_name',
    count(*) as 'actual_trips',
    total_target_trips as 'target_trips',
    case
		when count(*) > total_target_trips
		then 'Above Target'
        else 'Below Target'
	end as 'performance_status',
    round(((count(*) -  total_target_trips)/ count(*))*100,2) as '%_difference'
from trips_db.dim_city a
join trips_db.fact_trips b
	on a.city_id = b.city_id
join targets_db.monthly_target_trips c
	on a.city_id = c.city_id and date_format(b.date, '%M') = date_format(c.month, '%M')
group by 
	city_name,
	month_name,
    target_trips
order by city_name
;

-- Business Request-3: City-Level Repeat Passenger Trip Frequency Report

create view `City-Level Repeat Passenger Trip Frequency Report` as
select
	city_name,
    round(sum(case when trip_count = '2-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '2_Trips',
    round(sum(case when trip_count = '3-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '3_Trips',
    round(sum(case when trip_count = '4-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '4_Trips',
    round(sum(case when trip_count = '5-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '5_Trips',
    round(sum(case when trip_count = '6-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '6_Trips',
    round(sum(case when trip_count = '7-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '7_Trips',
    round(sum(case when trip_count = '8-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '8_Trips',
    round(sum(case when trip_count = '9-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '9_Trips',
    round(sum(case when trip_count = '10-Trips' then repeat_passenger_count else 0 end)/ sum(repeat_passenger_count) * 100,2) as '10_Trips'
from trips_db.dim_city a
join trips_db.dim_repeat_trip_distribution b
	on a.city_id = b.city_id
group by
	city_name
;

-- Business Request-4: City-Level New Passenger Summary Report

create view `City-Level New Passenger Summary Report` as
with top3 as(
select 
	city_name,
    sum(new_passengers) as 'total_new_passengers'
from trips_db.dim_city a
join trips_db.fact_passenger_summary b
	on a.city_id=b.city_id
group by
	city_name
order by `total_new_passengers` desc
limit 3
),
bottom3 as(
select 
	city_name,
    sum(new_passengers) as 'total_new_passengers'
from trips_db.dim_city a
join trips_db.fact_passenger_summary b
	on a.city_id=b.city_id
group by
	city_name
order by `total_new_passengers`
limit 3
)

select 
	city_name,
    sum(new_passengers) as 'total_new_passengers',
    case
		when city_name in (
			select city_name from top3)
		then 'top3'
        when city_name in (
			select city_name from bottom3)
		then 'bottom3'
        else 'middle'
	end as 'city_category'
from trips_db.dim_city a
join trips_db.fact_passenger_summary b
	on a.city_id=b.city_id
group by
	city_name
order by `total_new_passengers` desc
;


-- Business Request-5: Highest Revenue Month For Each City

create view `Highest Revenue Month For Each City` as
with revenue_per_month as(
select 
	city_name,
    date_format(date, '%M') as 'month',
    sum(fare_amount) as 'revenue'
from trips_db.dim_city a
join trips_db.fact_trips b
	on a.city_id = b.city_id
group by
	city_name,
    `month`
),
max_revenue as(
select
	city_name,
    max(revenue) as max
from revenue_per_month
group by
	city_name
),
total_revenue as (
select 
	city_name,
    sum(fare_amount) as 'total_revenue'
from trips_db.dim_city a
join trips_db.fact_trips b
	on a.city_id = b.city_id
group by
	city_name
)
select 
	a.city_name,
    c.month as 'highest_revenue_month',
    c.revenue as 'Revenue',
    (c.revenue/ a.total_revenue)*100 as 'Percentage_contribution (%)'
from total_revenue a
join max_revenue b
	on a.city_name =b.city_name
join revenue_per_month c
	on a.city_name = c.city_name and b.max = c.revenue
order by 
	`Revenue` desc
;


-- Business Request-6: Repeat Passenger Rate Analysis


create view `Repeat Passenger Rate Analysis` as
with cte as (
select 
	city_name,
    round(sum(repeat_passengers)/sum(total_passengers) * 100,2) as 'city_rpr'
from trips_db.dim_city a
join trips_db.fact_passenger_summary b
	on a.city_id = b.city_id
group by
	city_name
)
select 
	a.city_name,
    date_format(b.month, '%M') as 'month',
    total_passengers,
    repeat_passengers,
    round((repeat_passengers/total_passengers)*100, 2) as 'monthly_repeat_passenger_rate (%)',
    c.city_rpr as 'city_repeat_passenger_rate'
from trips_db.dim_city a
join trips_db.fact_passenger_summary b
	on a.city_id = b.city_id
join cte c
	on a.city_name=c.city_name
;



