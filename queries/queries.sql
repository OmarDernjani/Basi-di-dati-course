SELECT * FROM llm_comparison_totale;
SELECT * FROM llm_comparison;
SELECT * FROM speed_ratings;
SELECT * FROM quality_ratings;
SELECT * FROM price_ratings;


-- 1) Query sull'energia con uso di "between"

SELECT DISTINCT Model, llm_comparison.Energy_Efficiency as Efficienza_energetica
FROM llm_comparison JOIN price_ratings ON llm_comparison.Energy_Efficiency
WHERE llm_comparison.Energy_Efficiency < 1 AND llm_comparison.Energy_Efficiency IN (SELECT Energy_Efficiency
																					FROM price_ratings
																					WHERE Price_Rating BETWEEN 1 AND 2)
;
																	
-- 2) Query sull'economic API index

SELECT 
Model,
Provider,
Price_per_Million_Tokens,
Speed_Tokens_per_sec,

Speed_Tokens_per_sec/Price_per_Million_Tokens as Economic_API_Index

FROM llm_comparison
WHERE Price_per_Million_Tokens > 0 
ORDER BY Economic_API_Index DESC
;

-- 3) Query per trovare il modello migliore nella categoria energetica
SELECT DISTINCT Model as Modello_energicamente_migliore, Context_Window
FROM llm_comparison
WHERE Energy_Efficiency + Compute_Power <= ALL (SELECT (Energy_Efficiency+Compute_Power) FROM llm_comparison)
;

-- 4) Query sul Compute Power

SELECT 
CASE 
WHEN Compute_Power <=10 THEN 'Bassa'
WHEN Compute_Power <=20 THEN 'Media'
ELSE 'Alta'
END AS Binning_Compute,

ROUND(AVG(Benchmark_MMLU),2) AS Media_MMLU
FROM llm_comparison
GROUP BY Binning_Compute
ORDER BY Media_MMLU DESC
;

-- 5) Query con l'utilizzo di "outer join"

WITH min_values AS (  

    SELECT 
        MIN(Speed_tokens_per_sec) AS min_speed,
        MIN(Latency_sec) AS min_latency,
        MIN(Benchmark_MMLU) AS min_mmlu,
        MIN(Benchmark_Chatbot_Arena) AS min_chatbot_arena,
        MIN(Price_per_Million_Tokens) AS min_price_per_million,
        MIN(Training_Dataset_Size) AS min_training_dataset,
        MIN(Compute_Power) AS min_compute_power,
        MIN(Energy_Efficiency) AS min_energy_efficiency
	FROM 
		llm_comparison)
SELECT *
FROM llm_comparison as l RIGHT OUTER JOIN min_values
ON l.Price_per_Million_Tokens = min_price_per_million and l.Compute_Power = min_compute_power
;

-- 6) Query per confrontare i modelli proposti dai diversi provider

SELECT 
    lc.Provider,
    COUNT(*) AS Numero_Modelli,
    ROUND(AVG(lc.Energy_Efficiency), 2) AS AVG_Energy,
    ROUND(AVG(lc.Compute_Power), 2) AS AVG_Compute_Power,
    ROUND(AVG(qr.Quality_Rating), 2) AS AVG_Quality_Rating,
    ROUND(AVG(pr.Price_Rating), 2) AS AVG_Price_Rating,
    ROUND(AVG(sr.Speed_Rating), 2) AS AVG_Speed_Rating
FROM 
    llm_comparison lc
JOIN 
    quality_ratings qr
    ON lc.Benchmark_MMLU = qr.Benchmark_MMLU 
    AND lc.Benchmark_Chatbot_Arena = qr.Benchmark_Chatbot_Arena 
    AND lc.Open_Source = qr.Open_Source
JOIN 
    price_ratings pr
    ON lc.Price_per_Million_Tokens = pr.Price_per_Million_Tokens 
    AND lc.Compute_Power = pr.Compute_Power 
    AND lc.Energy_Efficiency = pr.Energy_Efficiency
JOIN 
    speed_ratings sr
    ON lc.Speed_Tokens_per_Sec = sr.Speed_Tokens_per_Sec 
    AND lc.Latency_Sec = sr.Latency_Sec
GROUP BY 
    lc.Provider
HAVING 
    COUNT(*) >= 3
ORDER BY 
    AVG_Quality_Rating DESC
;
    
-- 7) Query per trovare il modello migliore nel complesso

SELECT 
 Model AS Modelli_migliori,
 Context_Window AS Context_Window_di_riferimento,
 Price_Rating AS Prezzo_migliore,
 Quality_Rating AS Qualità_migliore,
 Speed_Rating AS Velocità_migliore
FROM llm_comparison AS l, speed_ratings AS s, quality_ratings AS q, price_ratings AS p
WHERE l.Speed_tokens_per_sec=s.Speed_tokens_per_sec AND l.Latency_sec=s.Latency_sec
AND Speed_Rating = (SELECT MAX(Speed_Rating)
FROM speed_ratings)
AND l.Benchmark_MMLU=q.Benchmark_MMLU AND l.Benchmark_Chatbot_Arena=q.Benchmark_Chatbot_Arena AND l.Open_Source=1
AND Quality_Rating = (SELECT MAX(Quality_Rating)
FROM quality_ratings)
AND l.Price_per_Million_Tokens=p.Price_per_Million_Tokens AND l.Compute_Power=p.Compute_Power AND l.Energy_Efficiency=l.Energy_Efficiency
AND Price_Rating = (SELECT MAX(Price_Rating)
FROM price_ratings)

ORDER BY Modelli_migliori
;

-- 8) Query per osservare i modelli specialistici più importanti

SELECT 
    lc.Model as Modelli_inferiori,
    
    CONCAT_WS(', ',
        IF(lc.Speed_tokens_per_sec > (SELECT AVG(Speed_tokens_per_sec) FROM llm_comparison), 'Speed_tokens_per_sec', NULL),
        IF(lc.Latency_sec > (SELECT AVG(Latency_sec) FROM llm_comparison), 'Latency_sec', NULL),
        IF(lc.Benchmark_MMLU > (SELECT AVG(Benchmark_MMLU) FROM llm_comparison), 'Benchmark_MMLU', NULL),
        IF(lc.Benchmark_Chatbot_Arena > (SELECT AVG(Benchmark_Chatbot_Arena) FROM llm_comparison), 'Benchmark_Chatbot_Arena', NULL),
        IF(lc.Context_Window > (SELECT AVG(Context_Window) FROM llm_comparison), 'Context_Window', NULL),
        IF(lc.Price_per_Million_Tokens > (SELECT AVG(Price_per_Million_Tokens) FROM llm_comparison), 'Price_per_Million_Tokens', NULL),
        IF(lc.Energy_Efficiency > (SELECT AVG(Energy_Efficiency) FROM llm_comparison), 'Energy_Efficiency', NULL),
        IF(lc.Compute_Power > (SELECT AVG(Compute_Power) FROM llm_comparison), 'Compute_Power', NULL)
    ) AS Metriche_sopra_la_media

FROM 
    llm_comparison lc
JOIN quality_ratings qr ON lc.id = qr.id
JOIN price_ratings pr ON lc.id = pr.id
JOIN speed_ratings sr ON lc.id = sr.id

WHERE 
    qr.Quality_Rating < (SELECT AVG(Quality_Rating) FROM quality_ratings)
    AND sr.Speed_Rating < (SELECT AVG(Speed_Rating) FROM speed_ratings)
    AND pr.Price_Rating < (SELECT AVG(Price_Rating) FROM price_ratings)
    
    AND (
        lc.Speed_tokens_per_sec > (SELECT AVG(Speed_tokens_per_sec) FROM llm_comparison) OR
        lc.Latency_sec > (SELECT AVG(Latency_sec) FROM llm_comparison) OR
        lc.Benchmark_MMLU > (SELECT AVG(Benchmark_MMLU) FROM llm_comparison) OR
        lc.Benchmark_Chatbot_Arena > (SELECT AVG(Benchmark_Chatbot_Arena) FROM llm_comparison) OR
        lc.Context_Window > (SELECT AVG(Context_Window) FROM llm_comparison) OR
        lc.Price_per_Million_Tokens > (SELECT AVG(Price_per_Million_Tokens) FROM llm_comparison) OR
        lc.Energy_Efficiency > (SELECT AVG(Energy_Efficiency) FROM llm_comparison) OR
        lc.Compute_Power > (SELECT AVG(Compute_Power) FROM llm_comparison)
    )
;

-- 9) Query avanzata con uso delle CTE per trovare i 10 modelli migliori sulla base di punteggi personalizzati 

WITH max_values AS ( 

    SELECT 
        MAX(Speed_tokens_per_sec) AS max_speed,
        MAX(Benchmark_MMLU) AS max_mmlu
    FROM llm_comparison
),
model_metrics AS (
    SELECT 
        l.Model,
        l.Provider,
        l.Context_Window,
        l.Speed_tokens_per_sec,
        l.Latency_sec,
        l.Benchmark_MMLU,
        l.Benchmark_Chatbot_Arena,
        l.Open_Source,
        p.Price_per_Million_Tokens,
        l.Training_Dataset_Size,
        q.Quality_Rating,
        s.Speed_Rating,
        p.Price_Rating,
	
		-- Uso dei valori aggregati dalla CTE max_values per normalizzare valori. 
        l.Speed_tokens_per_sec / NULLIF(mv.max_speed, 0) AS normalized_speed,
        l.Benchmark_MMLU / NULLIF(mv.max_mmlu, 0) AS normalized_mmlu,

        CASE 
            WHEN l.Context_Window >= 1000000 THEN 'Molto grande'
            WHEN l.Context_Window >= 300000 THEN 'Grande'
            ELSE 'Standard'
        END AS context_size_category,

        l.Speed_tokens_per_sec / NULLIF(p.Price_per_Million_Tokens, 0) AS efficiency_score

    FROM 
        llm_comparison AS l
        JOIN price_ratings AS p ON l.Price_per_Million_Tokens = p.Price_per_Million_Tokens
        JOIN quality_ratings AS q ON l.Benchmark_MMLU = q.Benchmark_MMLU
        JOIN speed_ratings AS s ON l.Latency_sec = s.Latency_sec
		JOIN max_values AS mv
    WHERE 
        l.Context_Window >= 300000 
        AND l.Benchmark_MMLU > 80
),
stats AS (
    SELECT 
        AVG(Quality_Rating) AS avg_quality,
        STDDEV(Quality_Rating) AS std_quality,
        AVG(Speed_Rating) AS avg_speed,
        STDDEV(Speed_Rating) AS std_speed,
        AVG(Price_Rating) AS avg_price,
        STDDEV(Price_Rating) AS std_price,
        AVG(efficiency_score) AS avg_efficiency,
        STDDEV(efficiency_score) AS std_efficiency,
        AVG(Quality_Rating / NULLIF(Price_per_Million_Tokens, 0)) AS avg_quality_price_ratio
    FROM 
        model_metrics
), 
model_metrics_with_scores AS (
SELECT 
	m.*,
    --  Z-score (o punteggio standard) per ogni metrica rispetto alla popolazione filtrata
    
    (m.Quality_Rating - avg_quality) / NULLIF(std_quality, 0) AS quality_z_score,
    (m.Speed_Rating - avg_speed) / NULLIF(std_speed, 0) AS speed_z_score,
    (m.Price_Rating - avg_price) / NULLIF(std_price, 0) AS price_z_score,
    (m.efficiency_score - avg_efficiency) / NULLIF(std_efficiency, 0) AS efficiency_z_score,
    
       -- Punteggio composito ponderato personalizzato
    (
        (m.Quality_Rating * 0.45) + 
        (m.Speed_Rating * 0.3) + 
        (m.Price_Rating * 0.15) +
        (m.normalized_speed * 0.05) +
        (m.normalized_mmlu * 0.05)
    ) AS weighted_score

FROM 
	model_metrics AS m
JOIN 
    stats s
ON
        m.efficiency_score > s.avg_efficiency
        AND (m.Quality_Rating / NULLIF(m.Price_per_Million_Tokens, 0)) > s.avg_quality_price_ratio
    )
SELECT DISTINCT
    Model, 
    Provider, 
    Context_Window, 
    context_size_category,
    Speed_tokens_per_sec,
    Latency_sec,
	Benchmark_MMLU,
    Benchmark_Chatbot_Arena,
    CASE WHEN Open_Source = 1 THEN 'Si' ELSE 'No' END AS Open_Source,
    Price_per_Million_Tokens,
    FORMAT(Training_Dataset_Size / 1000000, 2) AS Training_Data_M_tokens,
    Quality_Rating, 
    Speed_Rating, 
    Price_Rating,
    efficiency_score,
    quality_z_score,
    speed_z_score,
    price_z_score,
    efficiency_z_score,
    weighted_score,
    
	-- Ranking percentile basato sul punteggio composito

    PERCENT_RANK() OVER (ORDER BY weighted_score) * 100 AS percentile_rank,
    
    -- Densità di punteggio per token di contesto.
       
    weighted_score / (Context_Window / 100000) AS score_density
FROM 
    model_metrics_with_scores
    
WHERE
    (
        CASE WHEN quality_z_score > 0 THEN 1 ELSE 0 END +
        CASE WHEN speed_z_score > 0 THEN 1 ELSE 0 END +
        CASE WHEN price_z_score > 0 THEN 1 ELSE 0 END +
        CASE WHEN efficiency_z_score > 0 THEN 1 ELSE 0 END
    ) >= 2
ORDER BY 
    weighted_score DESC,
    score_density DESC,
    percentile_rank DESC
LIMIT 10
;

-- 10) Query per confrontare modelli Open Source e Proprietari

SELECT 
  Open_Source,
  
  -- Calcolare la media per ogni metrica
  ROUND(AVG(Energy_Efficiency), 2) AS Avg_Energy,
  ROUND(AVG(Training_Dataset_Size), 2) AS Avg_Dataset,
  ROUND(AVG(Compute_Power), 2) AS Avg_Compute,
  ROUND(AVG(Benchmark_Chatbot_Arena), 2) AS Avg_Chatbot,
  ROUND(AVG(Speed_Tokens_per_sec), 2) AS Avg_Speed,
  ROUND(AVG(Context_Window), 2) AS Avg_Context,
  ROUND(AVG(Latency_sec), 2) AS Avg_Latency,
  
  -- Logica per incrementare il contatore per ogni metrica
  
  -- Contatore per Energy_Efficiency (maggiore è meglio)
  CASE 
    WHEN AVG(Energy_Efficiency) > (SELECT AVG(Energy_Efficiency)
									FROM llm_comparison 
                                    WHERE Open_Source != t.Open_Source) 
                                    THEN 1
    ELSE 0
  END +
  
  -- Contatore per Training_Dataset_Size (minore è meglio)
  CASE 
    WHEN AVG(Training_Dataset_Size) < (SELECT AVG(Training_Dataset_Size) 
										FROM llm_comparison 
                                        WHERE Open_Source != t.Open_Source)
                                        THEN 1
    ELSE 0
  END +
  
  -- Contatore per Compute_Power (maggiore è meglio)
  CASE 
    WHEN AVG(Compute_Power) > (SELECT AVG(Compute_Power)
								FROM llm_comparison 
                                WHERE Open_Source != t.Open_Source) 
                                THEN 1
    ELSE 0
  END +
  
  -- Contatore per Benchmark_Chatbot_Arena (maggiore è meglio)
  CASE 
    WHEN AVG(Benchmark_Chatbot_Arena) > (SELECT AVG(Benchmark_Chatbot_Arena) 
											FROM llm_comparison 
                                            WHERE Open_Source != t.Open_Source) 
                                            THEN 1
    ELSE 0
  END +
  
  -- Contatore per Speed_Tokens_per_sec (maggiore è meglio)
  CASE 
    WHEN AVG(Speed_Tokens_per_sec) > (SELECT AVG(Speed_Tokens_per_sec) 
										FROM llm_comparison 
                                        WHERE Open_Source != t.Open_Source) 
                                        THEN 1
    ELSE 0
  END +
  
  -- Contatore per Context_Window (maggiore è meglio)
  CASE 
    WHEN AVG(Context_Window) > (SELECT AVG(Context_Window) 
								FROM llm_comparison 
                                WHERE Open_Source != t.Open_Source) 
                                THEN 1
    ELSE 0
  END +
  
  -- Contatore per Latency_sec (minore è meglio)
  CASE 
    WHEN AVG(Latency_sec) < (SELECT AVG(Latency_sec) 
							FROM llm_comparison 
                            WHERE Open_Source != t.Open_Source) 
                            THEN 1
    ELSE 0
  END AS Contatore_Punti
  
FROM llm_comparison t
GROUP BY Open_Source
;