
----------------------------- Validating if importing was successful ------------------------------------


 -- Checking that my dataset was successfully imported getting the number of row using count

 -- Table name customer_support_tickets 


select * from customer_support_tickets;

select count(*) from customer_support_tickets;

/*

	Results: Showing the data imported with the right values in each column
	Count showing the appropriate number of rows, 8469

*/

---------------------  Clean and Prepare Data --------------------------------------

-- Checking for duplicates
	
select Ticket_ID, count(*) from customer_support_tickets
group by Ticket_ID
having count(*) > 1;

select count(*) as total_records, count(distinct ticket_id) as unique_tickets
from customer_support_tickets;

/*

	Results: 0, no duplicates in this database. 
	first query came back with 0 rows, confirming no duplicate rows
	second query showing the total records and unique records of 8469

*/

-- Next step checking for missing data, checking all the columns if they have NULL or empty value

select
    count(*) as total_tickets,
    sum(case when Customer_Name is null or Customer_Name  = '' then 1 else 0 end) as missing_name,
    sum(case when Customer_Email is null or Customer_Email = '' then 1 else 0 end) as missing_email,
	sum(case when Customer_Gender is null or Customer_Gender  = '' then 1 else 0 end) as missing_gender,
    sum(case when Ticket_Subject is null or Ticket_Subject = '' then 1 else 0 end) as missing_subject,
    sum(case when Ticket_Status is null or Ticket_Status  = '' then 1 else 0 end) as missing_status,
	sum(case when Ticket_Type is null or Ticket_Type  = '' then 1 else 0 end) as missing_type,
	sum(case when Ticket_Description is null or Ticket_Description  = '' then 1 else 0 end) as missing_description,
	sum(case when Ticket_Priority is null or Ticket_Priority  = '' then 1 else 0 end) as missing_priority,
	sum(case when Ticket_Channel is null or Ticket_Channel  = '' then 1 else 0 end) as missing_channel,
	sum(case when Product_Purchased is null or Product_Purchased  = '' then 1 else 0 end) as missing_product_purchased,
	sum(case when Resolution is null or Resolution  = '' then 1 else 0 end) as missing_resolution,

    -- numeric/date columns: IS NULL only, no comparison to ''

	sum(case when Ticket_ID is null then 1 else 0 end) as missing_ticketID,
    sum(case when Customer_Age is null then 1 else 0 end) as missing_age,
    sum(case when Date_of_Purchase is null then 1 else 0 end) as missing_purchase_date,
    sum(case when First_Response_Time is null then 1 else 0 end) as missing_first_response,
    sum(case when Time_to_Resolution is null then 1 else 0 end) as missing_resolution_time,
    sum(case when Customer_Satisfaction_Rating is null then 1 else 0 end) as missing_rating

from customer_support_tickets;

/* 
	Results: in this database, every column is 0 except first response (2,819) and
	resolution, resolution time and rating (5,700 each).
*/

-- Checking to see if there is relationship between the missing values in the table 

select count(*)
from customer_support_tickets
where
    (First_Response_Time is null)
    and
    (Customer_Satisfaction_Rating is null)
    and
    (Resolution is null or Resolution = '');

/*

Results: 

	Missing values are present in the missing_first_response, missing_resolution_time and missing_rating.
	2819 rows/ticket are missing first response, concluding 2819 rows/ticket that no one has responded or reached out regarding this issue

	5700 rows/ticket are missing value for missing_resolution_time and missing_rating. This is expected as these tickets don't have
	a resolution to the issue meaning the customer can't give their rating

	Finding: in this dataset 5,700 of 8,469 tickets (67.3%) have no resolution, and therefore no rating. This might mean some are waiting for customer response or waiting to be looked into 
	Only 32.7%((8469-5700)/8469) have been resolved

*/


-- Let's verify if the missing values have anything to do with the ticket status


 select Ticket_Status, count(*) as total_ticket,
	sum(case 
	    when First_Response_Time is null
		then 1 else 0 end
	) as missing_first_response,

	sum(case
		when Customer_Satisfaction_Rating is null
		then 1 else 0 end
	) as missing_customer_satisfaction,

	sum(case
		when Resolution is null or Resolution = ''
		then 1 else 0 end
	) as missing_resolution
 
 from customer_support_tickets
 group by Ticket_Status
 order by Ticket_Status;

  /*
	Results: 
	
	Closed ticket status has a total of 2769 row/tickets all the missing sum are 0. 
	Meaning that it has been resolved and the customer left a rating.

	Open status has a total ticket of 2819 with all the missing sum at 2819 as well. 

	Pending customer has 2881 total tickets 0 missing first response but has missing customer satisfaction and resolution.

	Closed: 2,769 (32.7%)
	Pending: 2,881 (34.0%)
	Open: 2,819 (33.3%)

	These missing values follow ticket status, so I left them as NULL rather than filling them in.
 
 */

 -- Checking value ranges

 select 
	 min(Customer_Age) as min_age, max(Customer_Age) as max_age,
	 min(Customer_Satisfaction_Rating) as min_satisfaction_rating, max(Customer_Satisfaction_Rating) as max_satisfaction_rating,
	 min(Date_of_Purchase) as min_date_purchase, max(Date_of_Purchase) as max_date_purchase,
	 round(
		avg(cast(Customer_Satisfaction_Rating as float)), 3
			) as average_satisfaction
from customer_support_tickets;

/*
	Results:

	In this dataset the age range is between 18-70.
	Satisfaction range is 1-5, avergae of 2.99
	Date of purchase range is 2020-01-01 to 2021-12-30

*/

-- Checking timestamp

select count(*) 
from customer_support_tickets
where First_Response_Time > Time_to_Resolution;

/*
	Results:

	In this dataset nearly half of tickets with both timestamps have the First_Response_Time bigger than the Time_to_Resolution 1,365 of 2,769 tickets (49.3%)  rows/ticket
	This would be an important note as it would affect the dataset later on during EDA.

*/

-- Checking categories for spelling variants
select 'Ticket_Status' as column_name, Ticket_Status as value, count(*) as total_tickets
from customer_support_tickets group by Ticket_Status
union all
select 'Ticket_Priority', Ticket_Priority, count(*) from customer_support_tickets group by Ticket_Priority
union all
select 'Ticket_Type', Ticket_Type, count(*) from customer_support_tickets group by Ticket_Type
union all
select 'Ticket_Channel', Ticket_Channel, count(*) from customer_support_tickets group by Ticket_Channel
union all
select 'Customer_Gender', Customer_Gender, count(*) from customer_support_tickets group by Customer_Gender
order by column_name, total_tickets desc;


/*
	Results
	All category columns contain consistent values with no spelling variants or unexpected entries.
	No spelling adjustement needed 

*/