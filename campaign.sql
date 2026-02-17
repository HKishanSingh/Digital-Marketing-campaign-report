create database campaign_analysis;

use campaign_analysis;


CREATE TABLE campaigns (
    id INT PRIMARY KEY AUTO_INCREMENT,
    c_date DATE NOT NULL,
    campaign_name VARCHAR(150) NOT NULL,
    category VARCHAR(50) NOT NULL,
    campaign_id INT NOT NULL,
    impressions INT DEFAULT 0,
    mark_spent float,
    clicks INT DEFAULT 0,
    leads INT DEFAULT 0,
    orders INT DEFAULT 0,
    revenue float
);




SET SQL_SAFE_UPDATES = 0;

DELETE FROM campaigns
WHERE id IS NULL;

SET SQL_SAFE_UPDATES = 1;



SELECT *
FROM campaigns
WHERE
    id IS NULL
 OR c_date IS NULL
 OR campaign_name IS NULL
 OR category IS NULL
 OR campaign_id IS NULL
 OR impressions IS NULL
 OR mark_spent IS NULL
 OR clicks IS NULL
 OR leads IS NULL
 OR orders IS NULL
 OR revenue IS NULL;
 
 # deleted Null values
 DELETE FROM campaigns
WHERE
    id IS NULL
 OR c_date IS NULL
 OR campaign_name IS NULL
 OR category IS NULL
 OR campaign_id IS NULL
 OR impressions IS NULL
 OR mark_spent IS NULL
 OR clicks IS NULL
 OR leads IS NULL
 OR orders IS NULL
 OR revenue IS NULL;
 


 SET SQL_SAFE_UPDATES = 0;

DELETE FROM campaigns
WHERE c_date IS NULL;

SET SQL_SAFE_UPDATES = 1;


DELETE FROM campaigns
WHERE
    id IS NULL
AND c_date IS NULL
AND campaign_name IS NULL
AND category IS NULL
AND campaign_id IS NULL
AND impressions IS NULL
AND mark_spent IS NULL
AND clicks IS NULL
AND leads IS NULL
AND orders IS NULL
AND revenue IS NULL;


select * from campaigns;



# 1- Overall ROMI
# 2- ROMI by campaigns
#3- Performance of the campaign depending on the date - on which date did we spend the most money on advertising, when we got the biggest revenue when conversion rates were high and low? What were the average order values?
#4- When buyers are more active? What is the average revenue on weekdays and weekends?
#5- Which types of campaigns work best - social, banner, influencer, or a search?
#6- Which geo locations are better for targeting - tier 1 or tier 2 cities?
 
 
  # 1- Overall ROMI
  
SELECT
    ROUND(
        (SUM(revenue) - SUM(mark_spent)) / SUM(mark_spent) * 100,
        2
    ) AS overall_romi_percent
FROM campaigns;



# 2- ROMI by campaigns

SELECT campaign_id, campaign_name,
    ROUND(
        (SUM(revenue) - SUM(mark_spent)) / SUM(mark_spent),
        2
    ) AS overall_romi_percent
FROM campaigns
group by campaign_id, campaign_name
order by overall_romi_percent desc;


#3- Performance of the campaign depending on the date - on which date did we spend the most money on advertising, 
# when we got the biggest revenue when conversion rates were high and low? What were the average order values?

  # A which date did we spend the most money on advertising?
  
  select c_date, max(mark_spent)
  from
  campaigns
  group by c_date
  order by max(mark_spent) desc
  limit 1;
  
 # B # when we got the max revenue when conversion rates were high and low? 
 
WITH cr_data AS (
    SELECT
        c_date,
        campaign_name,
        revenue,
        orders,
        clicks,
        orders / NULLIF(clicks, 0) AS conversion_rate,
        CASE
            WHEN orders / NULLIF(clicks, 0) >= 0.05 THEN 'High Conversion Rate'
            ELSE 'Low Conversion Rate'
        END AS conversion_type
    FROM campaigns
)

SELECT
    conversion_type,
    c_date,
    campaign_name,
    revenue
FROM cr_data
WHERE (conversion_type, revenue) IN (
    SELECT
        conversion_type,
        MAX(revenue)
    FROM cr_data
    GROUP BY conversion_type
);



SELECT
    ROUND(SUM(revenue) / NULLIF(SUM(orders), 0), 2) AS average_order_value
FROM campaigns;

 
 #4- When buyers are more active? What is the average revenue on weekdays and weekends?
 
 
 SELECT
    CASE
        WHEN DAYOFWEEK(c_date) IN (1, 7) THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    ROUND(AVG(revenue), 2) AS avg_revenue
FROM campaigns
GROUP BY day_type;


#5- Which types of campaigns work best - social, banner, influencer, or a search?

 
 
SELECT
    category,
    ROUND(
        (SUM(revenue) - SUM(mark_spent)) / (SUM(mark_spent)),
        2
    ) AS romi
FROM campaigns
GROUP BY category
ORDER BY romi DESC;








