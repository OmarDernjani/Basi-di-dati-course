CREATE TABLE quality_ratings(
	id INT AUTO_INCREMENT PRIMARY KEY,
    Benchmark_MMLU INT, -- Measuring Massive Multitask Language Understanding (MMLU) è un benchmark che valuta le capacità dei Large Language Models
    Benchmark_Chatbot_Arena INT, -- Una AI chat che compara e misura le IA chatbot 
    Open_Source BOOLEAN, -- Restituisce 1 se Open Source, e 0 se non è Open Source e quindi
    Quality_Rating INT -- valutazione che va da 1 a 3, e definisce approssimativamente la qualità
);