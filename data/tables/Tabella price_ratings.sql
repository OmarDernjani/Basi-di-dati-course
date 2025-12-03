CREATE TABLE price_ratings(
	id INT AUTO_INCREMENT PRIMARY KEY,
	Price_per_Million_Tokens FLOAT, -- Il prezzo per ogni milione di tokens spesi
	Compute_Power INT, -- Risorse utilizzate per far andare il modello
	Energy_Efficiency FLOAT, -- Quanta energia consumano
	Price_Rating INT -- valutazione che va da 1 a 3, e chiarisce quanto vale un modello
);
