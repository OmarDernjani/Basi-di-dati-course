CREATE TABLE speed_ratings(
	id INT AUTO_INCREMENT PRIMARY KEY,
	Speed_tokens_per_sec INT, -- Misurato in token al secondo
	Latency_sec FLOAT, -- Latenza in secondi
	Speed_Rating INT -- valutazione che va da 1 a 3, e chiarisce quanto è veloce il modello
    );