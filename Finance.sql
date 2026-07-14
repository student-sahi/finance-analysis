Use Finance;

Update finance_transactions 
Set channel = 'Mobile App'
Where channel = 'M@bile App';

Select * from Customers;
Select * from Finance_transactions;

update finance_transactions 
set currency = 'INR'
where currency = 'inr';

-- Revenue & Financial Health
-- 1) What is the total transaction volume by month, and is it trending up or down?
SELECT 
    DATE_FORMAT(STR_TO_DATE(transaction_date, '%d-%m-%Y'), '%Y-%m') AS Months,
    ROUND(SUM(amount), 2) AS total_volume,
    COUNT(*) AS txn_count
FROM finance_transactions
GROUP BY Months
ORDER BY Months;

-- 2) Which TOP 5 merchant_category generates the most fee and tax revenue for the bank?
Select Merchant_category ,
	   ROUND(Sum(fee_amount),2) As Fees_Amount , 	
       ROUND(Sum(tax_amount),2) As Tax_Amount 
       From finance_transactions
       Where transaction_status = 'Success'
       group by merchant_category 
       order by Fees_Amount desc,Tax_Amount desc
       LIMIT 5;
       
-- 3) What's the average transaction amount by customer_segment — do Wealth/Premium customers actually transact bigger amounts?
Select c.customer_segment,
	   Round(Avg(f.amount),2) As Average_Transaction 
       From customers c join finance_transactions f 
       on c.customer_id = f.customer_id
       where f.transaction_status= 'Success'
       group by c.customer_segment;
       
-- 4) What percentage of total revenue (fees + tax) comes from each channel?
WITH channel_revenue AS (
    SELECT 
        TRIM(REPLACE(channel, 'M@bile App', 'Mobile App')) AS channels ,
        ROUND(SUM(tax_amount), 2) AS tax_amount,
        ROUND(SUM(fee_amount), 2) AS fee_amount,
        ROUND(SUM(tax_amount + fee_amount), 2) AS total_amount
    FROM finance_transactions
    GROUP BY channels
)
SELECT 
    channels,
    total_amount,
    ROUND(total_amount * 100.0 / SUM(total_amount) OVER (), 2) AS pct_of_total_amount
FROM channel_revenue
ORDER BY total_amount DESC;

-- Customer Behavior

-- 5) Who are the top 20 highest-value customers by total transaction volume, and what segment/city are they in?
Select C.customer_id, 
	   Round(Sum(f.amount),2) As Total_Amount, 
       C.city 
       From customers c inner join finance_transactions f 
       on c.customer_id = f.customer_id
       group by C.customer_id, c.city
       order by sum(f.amount) desc
       limit 20;
       
-- 6) What is the average number of transactions per customer, broken down by occupation?
WITH CTE AS (
    SELECT 
        c.customer_id,
        c.occupation,
        COUNT(f.transaction_id) AS Transaction_Count
    FROM Customers c 
    LEFT JOIN finance_transactions f ON c.customer_id = f.customer_id
    GROUP BY c.customer_id, c.occupation
)
SELECT 
    occupation,
    ROUND(AVG(Transaction_Count), 2) AS Avg_Trans_Count,
    SUM(Transaction_Count) AS Total_transactions,
    COUNT(*) AS total_Count
FROM CTE
GROUP BY occupation
ORDER BY Avg_Trans_Count DESC;

-- 7)  Which customers have only ever made Failed or Pending transactions.
SELECT 
    c.customer_id,
    c.fisrt_name,
    c.second_name,
    COUNT(f.transaction_id) AS total_transactions
FROM customers c
INNER JOIN finance_transactions f ON c.customer_id = f.customer_id
WHERE NOT EXISTS (
    SELECT 1 
    FROM finance_transactions f2 
    WHERE f2.customer_id = c.customer_id 
      AND f2.transaction_status = 'Success'
)
GROUP BY c.customer_id, c.fisrt_name, c.second_name, c.city, c.customer_segment
ORDER BY total_transactions DESC;

-- 8)Which cities/states have the highest total transaction volume, and does that align with customer count there?
Select C.city ,
	   round(Sum(f.amount),2) As Total_Trans_Amount,
       Count(f.transaction_id) As Total_Transactions,
       Count(c.customer_id) as Total_Customers
       From Customers c Inner join finance_transactions f
       on c.customer_id = f.customer_id
       Where f.transaction_status= 'Success'
       group by c.city;
       
-- 9) What's the average customer tenure (join_date to now) by segment, and does tenure correlate with transaction volume?

SELECT 
    customer_segment,
    ROUND(AVG(DATEDIFF(CURDATE(), STR_TO_DATE(join_date, '%d-%m-%Y')) / 365.25), 2) AS avg_tenure_years
FROM customers
GROUP BY customer_segment
ORDER BY avg_tenure_years DESC;

-- Risk & Fraud
-- 10) What is the fraud rate (is_fraud = 'Yes') by channel — is one channel disproportionately risky?
With Fraud_rate as 
(
	Select TRIM(channel) AS channels ,
		Sum(case 
		When is_fraud ='Yes' then 1 else 0 
		end)  As Fraud_Count ,
		Count(transaction_id) As Total_Count
		from finance_transactions
        group by channels)
        
(Select channels, Fraud_Count,
		Round(((Fraud_Count / Total_Count)* 100),2) As fraud_pct 
        from Fraud_rate 
        order by fraud_pct desc);
        
-- 11) What is the average risk_score for fraud vs. non-fraud transactions — does risk_score actually predict fraud?
   Select is_fraud, 
		  Round(Avg(risk_Score),2) As Avg_Risk_Score
          From Finance_transactions
          group by is_fraud
          order by Avg_Risk_Score Desc;
								
-- 12)  Which merchant_category has the highest concentration of fraud transactions?
With Fraud_Count As
(
Select merchant_category, 
	   sum(case when is_fraud = 'Yes' Then 1 
			 else 0
             end) As Fraud_Count,
	Count(*) as Total_Transactions 
    From finance_transactions
    group by merchant_category)
    
( Select merchant_category, 
		fraud_count , 
        round(((fraud_Count / Total_Transactions)*100),2) As Fraud_Pct
        from Fraud_Count
        group by merchant_category
        order by Fraud_Pct desc);
      
-- 13)  Do certain customer segments or cities have a higher fraud rate than others?
with Fraud_rate as 
(
Select C.city, 
       sum(case when (f.is_fraud) = 'Yes' Then 1 
			 else 0
             end) As Fraud_Count,
        Count(*) as Total_Transactions      
		From Customers c join finance_transactions f 
        on c.customer_id = f.customer_id
        group by c.city )
	
( Select city,
         Fraud_Count,
         round(((fraud_count / Total_Transactions) * 100),2) As Fraud_pct 
         From Fraud_rate 
         group by  city 
         order by fraud_pct desc);
         
-- 14) What's the average transaction amount for fraudulent transactions vs. legitimate ones — are fraudsters going for big or small amounts?
SELECT 
    is_fraud,
    COUNT(*) AS transaction_count,
    ROUND(AVG(amount), 2) AS avg_amount,
    ROUND(MIN(amount), 2) AS min_amount,
    ROUND(MAX(amount), 2) AS max_amount,
    ROUND(STDDEV(amount), 2) AS std_amount
FROM finance_transactions
GROUP BY is_fraud;

-- Operations
-- 15) What is the failure rate (Failed / total) by channel — which channel has the most reliability issues?
With failure_trans as
(
Select trim(channel) As Channels,
		Sum(case when transaction_status = 'Failed' then 1 
        else 0
        End ) As failed_trans,
        count(*) as Total_Transactions
        from finance_transactions
        group by channels)
        
( Select channels,
		failed_trans,
        round(((failed_trans / Total_Transactions) * 100),2) As Failured_Rate
        From failure_trans 
        group by channels
        order by Failured_Rate desc);
        
-- 16) Are Pending transactions concentrated around specific merchant categories?
Select merchant_category, 
		Sum(case When transaction_status = 'Pending' then 1 
        else 0
        end ) As pending_transactions
        from finance_transactions
        Group by merchant_category
        order by pending_transactions desc;
        
-- 17) What's the average fee_amount per transaction by transaction_type — are EMIs or transfers costing customers more?
Select transaction_type, 
	   count(transaction_id) As Total_transactions,
       round(Sum(fee_amount),2) As Total_Fee_Amount,
       Round(Avg(fee_amount),2) As Average_Fees_Amount
       from finance_transactions 
       group by transaction_type 
       order by Total_transactions desc;
       
-- 18) How does transaction volume vary by day of week — are weekends busier or quieter?
SELECT 
    DAYNAME(STR_TO_DATE(transaction_date, '%d-%m-%Y')) AS day_of_week,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_amount,
    ROUND(AVG(amount), 2) AS avg_amount
FROM finance_transactions
GROUP BY day_of_week
order by total_amount desc;
	