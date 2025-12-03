CREATE TABLE llm_comparison_totale (
    id INT AUTO_INCREMENT PRIMARY KEY,
    Model VARCHAR(999), -- Nome del modello
    Provider VARCHAR(999), -- Nome del provider
    Context_Window INT, -- Il massimo numero di tokens che il modello può processare in un singolo input. Più questo numero è grande e più il linguaggio apprende meglio nel lungo termine.
    Speed_tokens_per_sec INT, -- Misurato in token al secondo
    Latency_sec FLOAT, -- Latenza in secondi
    Benchmark_MMLU INT, -- Measuring Massive Multitask Language Understanding (MMLU) è un benchmark che valuta le capacità dei Large Language Models
    Benchmark_Chatbot_Arena INT, -- Una AI chat che compara e misura le IA chatbot 
    Open_Source BOOLEAN, -- Restituisce 1 se Open Source, e 0 se non è Open Source e quindi
    Price_per_Million_Tokens FLOAT, -- Il prezzo per ogni milione di tokens spesi
    Training_Dataset_Size INT, -- La grandezza del dataset utilizzato nella fase di training in GB o TB
    Compute_Power INT, -- Risorse utilizzate per far andare il modello
    Energy_Efficiency FLOAT, -- Quanta energia consumano
    -- Questi ultimi 3 valori traggono conclusioni dai dati finora osservati
    Quality_Rating INT, -- valutazione che va da 1 a 3, e definisce approssimativamente la qualità
    Speed_Rating INT, -- valutazione che va da 1 a 3, e chiarisce quanto è veloce il modello
    Price_Rating INT -- valutazione che va da 1 a 3, e chiarisce quanto vale un modello
);

/* 
Per inserire i valori all'interno di questa tabella si è seguito il seguente procedimento:
1 Andare sul sito chiamato Kaggle per selezionare un dataset adatto;
2 A questo punto si è scaricato il file Excel contente i nomi delle tabelle con i rispettivi valori;
3 Per inserire i dati dalla tabella Excel si è dovuto seguire i seguenti passaggi:
	Aprire il file Excel;
	Andare su File --> Salva con nome;
	Nel menu a tendina per il formato del file, selezionare CSV (valori delimitati da virgola);
	Scegliere una posizione dove salvare il file CSV e dagli un nome significativo;
	Cliccare su Salva.
4 Cliccare con il tasto destro sulla tabella che si è creato, per poi selezionare "Table Data Import Wizard"
5 Seguire i vari passaggi, che consistono nell'asssegnare i valori (separati da virgole) a ciasuna colonna, riconosciuta automaticamente da mySQL
*/
