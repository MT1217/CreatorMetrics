CREATE OR REPLACE VIEW monthly_revenue_summary AS
SELECT EXTRACT(YEAR FROM sp.payment_date) payout_year,
       EXTRACT(MONTH FROM sp.payment_date) payout_month,c.creator_id,
       c.first_name||' '||c.last_name creator_name,COUNT(sp.payout_id) total_transactions,
       ROUND(SUM(sp.amount),2) gross_revenue,
       ROUND(SUM(sp.amount*sp.platform_cut/100),2) platform_fee,
       ROUND(SUM(sp.amount*(1-sp.platform_cut/100)),2) net_payout,
       ROUND(SUM(CASE WHEN sp.source_type='AdSense' THEN sp.amount ELSE 0 END),2) adsense_earnings,
       ROUND(SUM(CASE WHEN sp.source_type='Sponsorship' THEN sp.amount ELSE 0 END),2) sponsorship_earnings,
       ROUND(SUM(CASE WHEN sp.source_type='Affiliate' THEN sp.amount ELSE 0 END),2) affiliate_earnings,
       ROUND(SUM(CASE WHEN sp.source_type='Platform_Subscription' THEN sp.amount ELSE 0 END),2) subscription_earnings
FROM creators c JOIN sponsorships_payouts sp ON sp.creator_id=c.creator_id
WHERE sp.payment_status='Paid' AND sp.payment_date IS NOT NULL
GROUP BY EXTRACT(YEAR FROM sp.payment_date),EXTRACT(MONTH FROM sp.payment_date),
         c.creator_id,c.first_name,c.last_name;

-- Top-performing post per platform: CTE + DENSE_RANK.
WITH post_performance AS (
 SELECT pa.platform_name,cp.post_id,cp.title,cp.content_type,
        SUM(dm.views) aggregate_views,SUM(dm.likes) aggregate_likes
 FROM content_posts cp JOIN platform_accounts pa ON pa.account_id=cp.account_id
 JOIN daily_metrics dm ON dm.post_id=cp.post_id
 GROUP BY pa.platform_name,cp.post_id,cp.title,cp.content_type
)
SELECT platform_name,title,content_type,aggregate_views,aggregate_likes,
       DENSE_RANK() OVER(PARTITION BY platform_name ORDER BY aggregate_views DESC) platform_rank
FROM post_performance ORDER BY platform_name,platform_rank;

-- Month-over-month account view movement with LAG.
WITH monthly_views AS (
 SELECT pa.account_id,pa.platform_name,pa.handle,TRUNC(dm.log_date,'MM') month_start,SUM(dm.views) monthly_views
 FROM platform_accounts pa JOIN daily_metrics dm ON dm.account_id=pa.account_id
 WHERE dm.post_id IS NOT NULL
 GROUP BY pa.account_id,pa.platform_name,pa.handle,TRUNC(dm.log_date,'MM')
), growth AS (
 SELECT m.*,LAG(monthly_views) OVER(PARTITION BY account_id ORDER BY month_start) previous_month_views
 FROM monthly_views m
)
SELECT platform_name,handle,month_start,monthly_views,previous_month_views,
       monthly_views-previous_month_views view_growth_amount,
       CASE WHEN previous_month_views>0 THEN ROUND((monthly_views-previous_month_views)/previous_month_views*100,2) END growth_percentage
FROM growth ORDER BY account_id,month_start;

-- Regional audience concentration.
SELECT c.creator_id,c.first_name||' '||c.last_name creator_name,pa.platform_name,ad.country,
       SUM(ad.percentage) regional_share_percentage
FROM creators c JOIN platform_accounts pa ON pa.creator_id=c.creator_id
JOIN audience_demographics ad ON ad.account_id=pa.account_id
GROUP BY c.creator_id,c.first_name,c.last_name,pa.platform_name,ad.country
ORDER BY c.creator_id,regional_share_percentage DESC;

-- Net revenue retention with NULLIF division-by-zero protection.
SELECT c.creator_id,c.first_name||' '||c.last_name creator_name,
       ROUND(SUM(sp.amount),2) gross_payouts,
       ROUND(SUM(sp.amount*sp.platform_cut/100),2) platform_fees,
       ROUND(SUM(sp.amount*(1-sp.platform_cut/100)),2) net_payouts,
       ROUND(SUM(sp.amount*(1-sp.platform_cut/100))/NULLIF(SUM(sp.amount),0)*100,2) retention_percentage
FROM creators c JOIN sponsorships_payouts sp ON sp.creator_id=c.creator_id
WHERE sp.payment_status='Paid'
GROUP BY c.creator_id,c.first_name,c.last_name
ORDER BY retention_percentage DESC;
