
 ------------------------ Exploring Data and EDA ----------------------------
 
-- Checking the ticket priority, type, and status


select ticket_priority, count(*) as total_tickets
from customer_support_tickets
group by Ticket_Priority
order by total_tickets desc;

select Ticket_Type, count(*) as total_tickets
from customer_support_tickets
group by Ticket_Type
order by total_tickets desc;

select Ticket_Status, count(*) as total_tickets
from customer_support_tickets
group by Ticket_Status
order by total_tickets desc;

/*
	Results (all 8,469 tickets):
	Ticket priority: 4 groups, ranging from 2,063 to 2,192 tickets.
	Ticket type: 5 groups, ranging from 1,634 to 1,752 tickets.
	Ticket status: 3 groups, ranging from 2,769 to 2,881 tickets.

	Each column is split fairly evenly, with group sizes that are similar.
	Largest vs. smallest group:
	  Priority: (2,192 - 2,063) / 2,063 = about 6% larger
	  Type:     (1,752 - 1,634) / 1,634 = about 7% larger
	  Status:   (2,881 - 2,769) / 2,769 = about 4% larger

*/

------------ Performance analysis -------------------


-- Looking into how long it take from first response time to time to resolution.

-- As we found in our data validation we need to focus on ticket that have First_Response_Time <= Time_to_Resolution
-- To avoid negative values in our findings

select
    Ticket_Priority, count(*) as total_tickets,
    round(
			avg(
				cast(
					datediff(
						minute,
						First_Response_Time,
						Time_to_Resolution
					) as float
				) / 60.0), 3
		) as Avg_Time_To_resolution
from customer_support_tickets
where First_Response_Time IS not null
	and Time_to_Resolution is not null
	and First_Response_Time <= Time_to_Resolution
group by Ticket_Priority
order by avg_time_to_resolution desc;

/*
	
	Results (1,404 closed tickets with valid timestamps; the 1,365 with a first response
	after the resolution were excluded):

	Tickets analyzed per priority: 334 to 374.
	Average hours from first response to resolution: 7.147 (Critical) to 8.075 (High).

	Highest vs. lowest average:
		8.075 - 7.147 = 0.928 hours, about 56 minutes (about 13% of the lower average)

	No priority level is clearly faster or slower than the others.

	Note: this interval can include time spent waiting on the customer, so it can't
	separate team speed from customer delay.

*/


select
    Ticket_Type, count(*) as total_tickets,
    round(
			avg(
				cast(
					datediff(
						minute,
						First_Response_Time,
						Time_to_Resolution
					) as float
				) / 60.0), 3
		) as Avg_Time_To_resolution
from customer_support_tickets
where First_Response_Time IS not null
	and Time_to_Resolution is not null
	and First_Response_Time <= Time_to_Resolution
group by Ticket_Type
order by avg_time_to_resolution desc;

/*
	
	Results (1,404 closed tickets with valid timestamps; the 1,365 with a first response
	after the resolution were excluded):

	Tickets analyzed per type: 257 to 305.
	Average hours from first response to resolution: 7.01 (Billing inquiry) to 8.118 (Refund request)

	Highest vs. lowest average:
		8.118 - 7.01 = 1.108, about 67 minutes (about 16% of the lower average)

	No type level is clearly faster or slower than the others.

	Note: this interval can include time spent waiting on the customer, so it can't
	separate team speed from customer delay.

*/


select
    Ticket_Subject, count(*) as total_tickets,
    round(
			avg(
				cast(
					datediff(
						minute,
						First_Response_Time,
						Time_to_Resolution
					) as float
				) / 60.0), 3
		) as Avg_Time_To_resolution
from customer_support_tickets
where First_Response_Time IS not null
	and Time_to_Resolution is not null
	and First_Response_Time <= Time_to_Resolution
group by Ticket_Subject
order by avg_time_to_resolution desc;

/*
	
	Results (1,404 closed tickets with valid timestamps; the 1,365 with a first response
	after the resolution were excluded):

	Tickets analyzed per subject: 68 to 108.
	Average hours from first response to resolution: 6.847 (Delivery problem) to 8.812 (Software bug)

	Highest vs. lowest average:
		8.812 - 6.847 = 1.965 about 118 minutes (about 29% of the lower average)

	No subject level is clearly faster or slower than the others.

	Note: this interval can include time spent waiting on the customer, so it can't
	separate team speed from customer delay.

*/


select
    Ticket_Channel, count(*) as total_tickets,
    round(
			avg(
				cast(
					datediff(
						minute,
						First_Response_Time,
						Time_to_Resolution
					) as float
				) / 60.0), 3
		) as Avg_Time_To_resolution
from customer_support_tickets
where First_Response_Time IS not null
	and Time_to_Resolution is not null
	and First_Response_Time <= Time_to_Resolution
group by Ticket_Channel
order by avg_time_to_resolution desc;

/*
	
	Results (1,404 closed tickets with valid timestamps; the 1,365 with a first response
	after the resolution were excluded):

	Tickets analyzed per channel: 327 to 374.
	Average hours from first response to resolution: 7.264 (Phone) to 7.912 (Social media)

	Highest vs. lowest average:
		7.912 - 7.264 = 0.648 about 39 minutes (about 9% of the lower average)

	No channel level is clearly faster or slower than the others.

	Note: this interval can include time spent waiting on the customer, so it can't
	separate team speed from customer delay.

*/


---------- Now looking at the customer satisfaction ---------------


 --For Ticket type, Ticket channel, Ticket_Priority

select Ticket_Type,
    count(Customer_Satisfaction_Rating) as total_ratings,
    round(avg(cast(Customer_Satisfaction_Rating as float)), 3) as avg_satisfaction,
    round(100.0 * sum(case when Customer_Satisfaction_Rating <= 2 then 1 else 0 end)
          / count(Customer_Satisfaction_Rating), 1) as pct_rated_1_2,
    round(100.0 * sum(case when Customer_Satisfaction_Rating >= 4 then 1 else 0 end)
          / count(Customer_Satisfaction_Rating), 1) as pct_rated_4_5
from customer_support_tickets
where Customer_Satisfaction_Rating is not null
group by Ticket_Type
order by avg_satisfaction desc;

/*
	Results (2,769 closed tickets with a rating):

	Ratings per ticket type: 516 to 596 (5 types).
	Average satisfaction (1-5 scale): 2.935 (Refund request) to 3.029 (Cancellation request), a gap of 0.094 points.
	Rated 1-2: 37.3% to 41.6%.  Rated 4-5: 37.9% to 41.7%.

	No ticket type stands out: averages and the shares of low and high ratings are
	similar across all types. Both shares sit near 40% in every type, about what an even
	spread of ratings across 1 to 5 would give. No statistical test was run.
*/

select Ticket_Channel, 
	count(Customer_Satisfaction_Rating) as total_ratings,
	round(avg(cast(Customer_Satisfaction_Rating as float)), 3) as average_satisfaction,
	round(100.0 * sum(case when Customer_Satisfaction_Rating <= 2 then 1 else 0 end)
         / count(Customer_Satisfaction_Rating), 1) as pct_rated_1_2,
    round(100.0 * sum(case when Customer_Satisfaction_Rating >= 4 then 1 else 0 end)
         / count(Customer_Satisfaction_Rating), 1) as pct_rated_4_5
from customer_support_tickets
where Customer_Satisfaction_Rating is not null
group by Ticket_Channel
order by average_satisfaction desc;

/*
	Results (2,769 closed tickets with a rating):

	Ratings per ticket channel: 674 to 720 (4 channels).
	Average satisfaction (1-5 scale): 2.952 (Phone) to 3.083 (Chat), a gap of 0.131 points.
	Rated 1-2: 36.4% to 42.1%.  Rated 4-5: 37.4% to 41.5%.

	No ticket channel stands out: averages and the shares of low and high ratings are
	similar across all channel. Both shares sit near 40% in every channel, about what an even
	spread of ratings across 1 to 5 would give. No statistical test was run.

*/

select Ticket_Priority, 
	count(Customer_Satisfaction_Rating) as total_ratings,
	round(avg(cast(Customer_Satisfaction_Rating as float)), 3) as average_satisfaction,
	round(100.0 * sum(case when Customer_Satisfaction_Rating <= 2 then 1 else 0 end)
         / count(Customer_Satisfaction_Rating), 1) as pct_rated_1_2,
    round(100.0 * sum(case when Customer_Satisfaction_Rating >= 4 then 1 else 0 end)
         / count(Customer_Satisfaction_Rating), 1) as pct_rated_4_5
from customer_support_tickets
where Customer_Satisfaction_Rating is not null
group by Ticket_Priority
order by average_satisfaction desc;

/* 
	Results (2,769 closed tickets with a rating):

	Ratings per ticket priority: 644 to 726 (4 priority).
	Average satisfaction (1-5 scale): 2.959 (Critical) to 3.053 (Low), a gap of 0.094 points.
	Rated 1-2: 38.2% to 41%.  Rated 4-5: 37.2% to 42.5%.

	No ticket priority stands out: averages and the shares of low and high ratings are
	similar across all priority. Both shares sit near 40% in every priority, about what an even
	spread of ratings across 1 to 5 would give. No statistical test was run.

	
*/


------ Now looking at the product purchase


select Product_Purchased, count(*) as total_tickets
from customer_support_tickets
group by Product_Purchased
order by total_tickets desc;

/*
	Results (all 8,469 product tickets):

	Ticket per product: 178 to 240 (42 products).
	Most tickets: Canon EOS (240). Fewest: Nintendo Switch (178).

	Tickets are spread fairly evenly across products. With about 200 tickets per
	product, counts vary by roughly +/-14 from chance alone, so no product clearly
	stands out.

	Next: compare ticket types within products. With 42 products, each product-type
	combination holds only about 40 tickets, so results will be read with caution.
*/


select Product_Purchased, Ticket_Type, count(*) as total_ticket
from customer_support_tickets
group by Product_Purchased, Ticket_Type
order by Product_Purchased, Ticket_Type;

/*
	Results (all 8,469 product tickets):

	Ticket per product: 25 to 57 (210 product-type combinations).
	Most tickets: GoPro Hero, Technical issue, 57. Fewest: PlayStation, Refund request, 25.

	Tickets are spread fairly evenly. With about 40 expected per combination, chance alone
	moves counts by roughly +/-6, and the extremes of 210 combinations typically fall
	about 2.5 times that far out, which matches 25 and 57. No product has an unusual mix of
	ticket types. No statistical test was run.

*/

select 
	Product_Purchased, 
	count(Customer_Satisfaction_Rating) as total_ratings,
	round(avg(cast(Customer_Satisfaction_Rating as float)), 3) avg_satisfaction,
	round(100.0 * sum(case when Customer_Satisfaction_Rating <= 2 then 1 else 0 end)
         / count(Customer_Satisfaction_Rating), 1) as pct_rated_1_2,
    round(100.0 * sum(case when Customer_Satisfaction_Rating >= 4 then 1 else 0 end)
		/ count(Customer_Satisfaction_Rating), 1) as pct_rated_4_5
from customer_support_tickets
where Customer_Satisfaction_Rating is not null
group by Product_Purchased
order by total_ratings,avg_satisfaction;

/*

	Results (2,769 closed tickets with a rating):

	Ratings per product: 47 to 83 (42 products).
	Average satisfaction (1-5 scale): 2.54 (Fitbit Versa Smartwatch) to
	3.22 (Dyson Vacuum Cleaner), a gap of 0.68 points.
	Rated 1-2: 29.6% to 54.0%.  Rated 4-5: 25.4% to 54.2%.

	Product averages vary more than ticket type averages (0.68 vs 0.094 points), but each
	product has only 47 to 83 ratings. With that few, an even spread of ratings would
	still produce averages from roughly 2.6 to 3.4 across 42 products. No product can be
	called better or worse rated. No statistical test was run.
*/


----------------------- Customer demographics ----------------------

-- which are groups and gender generate the most support ticket

with tickets_with_age_group as (
    select *,
        case
            when Customer_Age between 18 and 25 then '18-25'
            when Customer_Age between 26 and 35 then '26-35'
            when Customer_Age between 36 and 45 then '36-45'
            when Customer_Age between 46 and 55 then '46-55'
            when Customer_Age between 56 and 65 then '56-65'
            when Customer_Age between 66 and 70 then '66-70'
            else 'other'
        end as age_group
    from customer_support_tickets
)

select 
	age_group,
	count(*) as total_tickets
from tickets_with_age_group
group by age_group
order by min(Customer_Age);

/*
	Results (all 8,469 product tickets):

	Ticket per age group: 777 to 1633 (6 groups).
	Most tickets: age 46-55 (1633). Fewest: age 66-70 (777).

	66-70 covers 5 ages, 18-25 covers 8, the rest 10.
	46-55: 1,633 / 10 = 163.3 tickets per age and 66-70: 777 / 5 = 155.4 tickets per age.
	Close to the 160 per year expected from an even spread. Group counts differ mostly because band widths do.
	No age group stands out. No statistical test was run.

*/


with tickets_with_age_group as (
    select *,
        case
            when Customer_Age between 18 and 25 then '18-25'
            when Customer_Age between 26 and 35 then '26-35'
            when Customer_Age between 36 and 45 then '36-45'
            when Customer_Age between 46 and 55 then '46-55'
            when Customer_Age between 56 and 65 then '56-65'
            when Customer_Age between 66 and 70 then '66-70'
            else 'other'
        end as age_group
    from customer_support_tickets
)

select 
	age_group,
	count(Customer_Satisfaction_Rating) as total_ratings,
	round (avg(cast(Customer_Satisfaction_Rating as float)), 3) as avg_satisfaction,
	round(100.0 * sum(case when Customer_Satisfaction_Rating <= 2 then 1 else 0 end)
         / count(Customer_Satisfaction_Rating), 1) as pct_rated_1_2,
    round(100.0 * sum(case when Customer_Satisfaction_Rating >= 4 then 1 else 0 end)
		/ count(Customer_Satisfaction_Rating), 1) as pct_rated_4_5
from tickets_with_age_group
where Customer_Satisfaction_Rating is not null
group by age_group
order by avg_satisfaction desc;

/*
	
	Results (2,769 closed tickets with a rating):

	Ratings per age group: 262 to 542 (6 age groups).
	Average satisfaction (1-5 scale): 2.953 (56-65) to 3.049 (26-35), a gap of 0.096 points.
	Rated 1-2: 37.1% to 41.3%.  Rated 4-5: 37.7% to 40.5%.

	No age group stands out: averages and the shares of low and high ratings are
	similar across all ages. Both shares sit near 40% in every age group, about what an even
	spread of ratings across 1 to 5 would give. No statistical test was run.

*/


select Customer_Gender, count(*) as total_tickets
from customer_support_tickets
group by Customer_Gender
order by total_tickets desc;

/*

	Results (all 8,469 tickets):

	Ticket per age group: 2686 to 2896 (3 groups).
	Most tickets: Male (2896). Fewest: Other (2686).

	Largest vs. smallest: (2,896 - 2,686) / 2,686 = about 8% larger.
	
	Tickets are fairly evenly split. 

*/



select Customer_Gender, count(Customer_Satisfaction_Rating) as total_rating,
	round (avg(cast(Customer_Satisfaction_Rating as float)), 3) as avg_satisfaction,
	round(100.0 * sum(case when Customer_Satisfaction_Rating <= 2 then 1 else 0 end)
        / count(Customer_Satisfaction_Rating), 1) as pct_rated_1_2,
    round(100.0 * sum(case when Customer_Satisfaction_Rating >= 4 then 1 else 0 end)
		/ count(Customer_Satisfaction_Rating), 1) as pct_rated_4_5
from customer_support_tickets
where Customer_Satisfaction_Rating is not null
group by Customer_Gender
order by avg_satisfaction desc;

/*

	Results (2,769 closed tickets with a rating):

	Ratings per gender: 869 to 984.
	Average satisfaction (3 groups): 2.972 (Female) to 3.028 (Male), a gap of 0.056 points.
	Rated 1-2: 38.2% to 41.2%.  Rated 4-5: 38.8% to 309.9%.

	No gender group stands out: averages and the shares of low and high ratings are
	similar across all genders. Both shares sit near 40% in every gender, about what an even
	spread of ratings across 1 to 5 would give. No statistical test was run.
*/

---------------------- Exploratory data analysis -----------------------------------

--- do customer give higher rating when tickets are resolved faster?
--- do longer resolution intervals corresponds with lower satisfactions

select Customer_Satisfaction_Rating,
	count(*) as total_tickets,
	round(avg(cast(
				datediff(
					minute, 
					First_Response_Time,
					Time_to_Resolution
					) as float	
				) / 60.0
			), 3) as avg_time_to_resolution
from customer_support_tickets
where First_Response_Time is not null
	and Time_to_Resolution is not null
	and First_Response_Time <= Time_to_Resolution
group by Customer_Satisfaction_Rating
order by Customer_Satisfaction_Rating desc;

/*
	Results (1,404 closed tickets with a rating and valid timestamps; the 1,365 with a
	first response after the resolution were excluded):

	Tickets per rating score: 269 (rating 1) to 296 (rating 4), about evenly split.
	Average hours from first response to resolution: 7.456 (rating 3) to 7.775 (rating 2),
	a gap of 0.319 hours, about 19 minutes (about 4% of the lower average).

	Average hours do not fall steadily as ratings rise (lowest at rating 3, highest at
	rating 2). Higher-rated tickets were not resolved faster in this dataset.
*/

with resolution_hours as(
	select 
		Customer_Satisfaction_Rating,
		cast(
			datediff(
				minute, 
				First_Response_Time, 
				Time_to_Resolution) as float 
				) / 60.0 as hours_to_resolve

	from customer_support_tickets
	where First_Response_Time is not null
		and Time_to_Resolution is not null
		and Customer_Satisfaction_Rating is not null
		and First_Response_Time <= Time_to_Resolution
),

bucketed as (
	select *,
		case
			when hours_to_resolve < 1 then '1) Under 1h'
			when hours_to_resolve < 4 then '2) 1-4hrs'
			when hours_to_resolve < 12 then '3) 4-12hrs'
			else '4) 12+ hrs'
		end as resolution_bucket
from resolution_hours
)

select resolution_bucket,
	count(*) as total_tickets,
	round(
		avg(
			cast(
				 Customer_Satisfaction_Rating as float
				)), 
		3) as avg_satisfaction		
from bucketed
group by resolution_bucket
order by resolution_bucket;

/*
	(1,404 closed tickets with valid timestamps; the 1,365 with a first response
	after the resolution were excluded):

	Ticket per bucket: 103 (Under 1h) to 603 (4-12hrs).
	Average satisfaction (1-5 scale): 2.951 (under 1h) to 3.075 (4-12 hrs), a gap of
	0.124 points.

	The fastest bucket is not rated higher. Faster resolution does not go with higher
	satisfaction in this dataset. No statistical test was run.
	
*/



with resolution_hours as(
	select 
		Ticket_Priority,
		Customer_Satisfaction_Rating,
		cast(
			datediff(
				minute, 
				First_Response_Time, 
				Time_to_Resolution) as float 
				) / 60.0 as hours_to_resolve

	from customer_support_tickets
	where First_Response_Time is not null
		and Time_to_Resolution is not null
		and Customer_Satisfaction_Rating is not null
		and First_Response_Time <= Time_to_Resolution
),

bucketed as (
	select *,
		case
			when hours_to_resolve < 1 then '1) Under 1h'
			when hours_to_resolve < 4 then '2) 1-4hrs'
			when hours_to_resolve < 12 then '3) 4-12hrs'
			else '4) 12+ hrs'
		end as resolution_bucket
from resolution_hours
)

select
    Ticket_Priority,
    resolution_bucket,
    count(*) as total_tickets,
    round(avg(cast(Customer_Satisfaction_Rating as float)), 3) as avg_satisfaction
from bucketed
group by Ticket_Priority, resolution_bucket
order by Ticket_Priority, resolution_bucket;


/*

	(1,404 closed tickets with valid timestamps; the 1,365 with a first response
	after the resolution were excluded):

	Tickets group: 21(Medium, Under 1h) to 157 (Critical,4-12hrs). 
	Average satisfaction (1-5 scale): 2.6 (High, Under 1h) to 3.33 (Critical, Under 1h). Gap of .73

	The highest and lowest groups are both in the under-1h bucket, and groups as small as
	21 tickets. No consistent pattern across buckets.


	Conclusion: no meaningful relationship between resolution speed and satisfaction was
	found in this dataset, overall or by priority. No statistical test was run.

*/