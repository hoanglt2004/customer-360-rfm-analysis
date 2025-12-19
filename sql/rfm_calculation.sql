WITH row_number_cte AS (
    SELECT
        CUSTOMERID
      ,PURCHASE_DATE
      ,ROW_NUMBER() OVER (PARTITION BY CUSTOMERID ORDER BY PURCHASE_DATE DESC) AS RN
    FROM l7_360cus_project.customer_transaction_new
    WHERE CUSTOMERID > 0),

customer_lastest_date AS (
    SELECT
    CUSTOMERID
    ,PURCHASE_DATE AS lastest_purchase_date
    FROM row_number_cte
    WHERE RN = 1
    GROUP BY CUSTOMERID
    ORDER BY CUSTOMERID),

r_cte AS (
    SELECT
        CUSTOMERID
        ,lastest_purchase_date
        ,DATEDIFF('2022-09-01',lastest_purchase_date) AS recency
    FROM customer_lastest_date),

fm_cte AS (
    SELECT
        CUSTOMERID
        ,COUNT(DISTINCT PURCHASE_DATE)/ROUND(DATEDIFF(COALESCE(DATE(stopdate),'2022-09-01'),DATE(created_date))/365) AS frequency
        ,SUM(GMV) AS monetary
    FROM l7_360cus_project.customer_transaction_new AS ct
    INNER JOIN l7_360cus_project.customer_registered AS cr
    ON ct.TRANSACTION_ID = cr.ID
    WHERE CUSTOMERID > 0 AND created_date <> ''
    GROUP BY CUSTOMERID),

rfm_summary AS (
    SELECT
        r_cte.CUSTOMERID
        ,r_cte.lastest_purchase_date
        ,r_cte.recency
        ,fm_cte.frequency
        ,fm_cte.monetary
        ,ROW_NUMBER() OVER (ORDER BY r_cte.recency DESC) AS r_rank
        ,ROW_NUMBER() OVER (ORDER BY fm_cte.frequency) AS f_rank
        ,ROW_NUMBER() OVER (ORDER BY fm_cte.monetary) AS m_rank
    FROM r_cte
    INNER JOIN fm_cte
    ON r_cte.CUSTOMERID = fm_cte.CUSTOMERID),


scored AS (
    SELECT
        CUSTOMERID
        ,recency
        ,frequency
        ,monetary
        -- Chia 4 nhóm cho từng chỉ số (1–4)
        ,CASE
            WHEN r_rank >= 1 AND r_rank < (SELECT ROUND(MAX(r_rank)*0.25,0) FROM rfm_summary) THEN 1
            WHEN r_rank >= (SELECT ROUND(MAX(r_rank)*0.25,0) FROM rfm_summary) AND r_rank < (SELECT ROUND(MAX(r_rank)*0.5,0) FROM rfm_summary) THEN 2
            WHEN r_rank >= (SELECT ROUND(MAX(r_rank)*0.5,0) FROM rfm_summary) AND r_rank < (SELECT ROUND(MAX(r_rank)*0.75,0) FROM rfm_summary) THEN 3
            ELSE 4
        END AS r_score
        ,CASE
            WHEN f_rank >= 1 AND f_rank < (SELECT ROUND(MAX(f_rank)*0.25,0) FROM rfm_summary) THEN 1
            WHEN f_rank >= (SELECT ROUND(MAX(f_rank)*0.25,0) FROM rfm_summary) AND f_rank < (SELECT ROUND(MAX(f_rank)*0.5,0) FROM rfm_summary) THEN 2
            WHEN f_rank >= (SELECT ROUND(MAX(f_rank)*0.5,0) FROM rfm_summary) AND f_rank < (SELECT ROUND(MAX(f_rank)*0.75,0) FROM rfm_summary) THEN 3
            ELSE 4
        END AS f_score
        ,CASE
            WHEN m_rank >= 1 AND m_rank < (SELECT ROUND(MAX(m_rank)*0.25,0) FROM rfm_summary) THEN 1
            WHEN m_rank >= (SELECT ROUND(MAX(m_rank)*0.25,0) FROM rfm_summary) AND m_rank < (SELECT ROUND(MAX(m_rank)*0.5,0) FROM rfm_summary) THEN 2
            WHEN m_rank >= (SELECT ROUND(MAX(m_rank)*0.5,0) FROM rfm_summary) AND m_rank < (SELECT ROUND(MAX(m_rank)*0.75,0) FROM rfm_summary) THEN 3
            ELSE 4
        END AS m_score
    FROM rfm_summary
    GROUP BY 1,2,3,4
)

SELECT
    *
    ,CONCAT(r_score,f_score,m_score) AS rfm_segment
FROM scored
