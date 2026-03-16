/*codice per creare le tabelle*/

DROP TABLE IF EXISTS giacenza_prodotto;
DROP TABLE IF EXISTS giacenza_materiale;
DROP TABLE IF EXISTS produzione;
DROP TABLE IF EXISTS prodotto;
DROP TABLE IF EXISTS operatore;
DROP TABLE IF EXISTS tornio;
DROP TABLE IF EXISTS materiale;
DROP TABLE IF EXISTS magazzino_prodotti;
DROP TABLE IF EXISTS magazzino_materiali;
DROP TYPE IF EXISTS pos;

CREATE TABLE tornio(
id INT PRIMARY KEY,
produttore VARCHAR(20) NOT NULL,
modello VARCHAR(20) NOT NULL,
cn VARCHAR(20) NOT NULL, 
costo NUMERIC(9) NOT NULL
CHECK(costo>0)
);

CREATE TABLE operatore(
cf CHAR(16) PRIMARY KEY,
nome VARCHAR(30) NOT NULL,
cognome VARCHAR(30) NOT NULL,
eta INT NOT NULL,
CHECK (eta>=16),
stipendio NUMERIC(5) NOT NULL,
CHECK(stipendio>0),
tornio INT REFERENCES tornio(id) 
ON DELETE SET NULL ON UPDATE CASCADE,
UNIQUE(nome,cognome,eta)
);

CREATE TABLE materiale(
unicode VARCHAR(15) PRIMARY KEY,
costo NUMERIC(3,2) NOT NULL,
CHECK(costo>0),
categoria VARCHAR(20) NOT NULL
);

CREATE TABLE prodotto(
codice CHAR(4) PRIMARY KEY,
tempo INT NOT NULL,
CHECK(tempo>0),
costo NUMERIC(3,2) NOT NULL,
CHECK(costo>0),
peso NUMERIC(3,2) NOT NULL,
CHECK(peso>0),
materiale VARCHAR(15) NOT NULL REFERENCES materiale(unicode)
ON DELETE NO ACTION ON UPDATE CASCADE
);

CREATE TABLE produzione(
tornio INT NOT NULL REFERENCES tornio(id) 
ON DELETE CASCADE ON UPDATE CASCADE,
prodotto CHAR(4) NOT NULL REFERENCES prodotto(codice)
ON DELETE CASCADE ON UPDATE CASCADE ,
inizio DATE NOT NULL,
fine DATE,
quantita INT NOT NULL,
CHECK(quantita>0),
CHECK(inizio<fine OR fine IS NULL),
PRIMARY KEY(tornio,prodotto,inizio)
);

CREATE TYPE pos AS ENUM('N','S','E','O');

CREATE TABLE magazzino_prodotti(
codice INT NOT NULL,
CHECK(codice>0),
posizione pos NOT NULL,
PRIMARY KEY(codice,posizione)
);

CREATE TABLE giacenza_prodotto(
prodotto CHAR(4) NOT NULL REFERENCES prodotto(codice)
ON DELETE CASCADE ON UPDATE CASCADE,
magprod_codice INT NOT NULL,
magprod_posizione POS NOT NULL,
FOREIGN KEY (magprod_codice,magprod_posizione) REFERENCES magazzino_prodotti(codice,posizione)
ON DELETE CASCADE ON UPDATE CASCADE,
quantita INT NOT NULL,
CHECK(quantita>0)
);

CREATE TABLE magazzino_materiali(
codice INT NOT NULL,
CHECK(codice>0),
posizione pos NOT NULL,
PRIMARY KEY(codice,posizione)
);

CREATE TABLE giacenza_materiale(
materiale VARCHAR(15) NOT NULL REFERENCES materiale(unicode)
ON DELETE CASCADE ON UPDATE CASCADE,
magmat_codice INT NOT NULL,
magmat_posizione pos NOT NULL,
FOREIGN KEY (magmat_codice,magmat_posizione) REFERENCES magazzino_materiali(codice,posizione)
ON DELETE CASCADE ON UPDATE CASCADE,
peso INT NOT NULL,
CHECK(peso>0)
);

INSERT INTO tornio(id,produttore,modello,cn,costo) VALUES(1,'Nakamura','NTJ','FANUC',600000),
(2,'Mazak','QTZ','MAZATROL',290000),
(3,'Nakamura','TMC-20','FANUC',350000),
(4,'Romi','15CS','FANUC',270000),
(5,'Cormak','CKT630','SIEMENS',220000),
(6,'Okuma','Genos','OSP',185000),
(7,'Takisawa','XTSL20','MITSUBISHI',620000),
(8,'Studer','Danma','Heidenhain',560000);

INSERT INTO operatore(cf,nome,cognome,eta,stipendio,tornio) VALUES('BBEZZH11H83I596R','Luca','Bianchi',21,1700,1),
('BQHPJN24X73Q886C','Marco','Neri',40,2000,2),
('CQBDEU74D99U368C','Giovanni','Verdi',35,1900,3),
('OUYRUB07H75O351Q','Alessandro','Marini',27,1800,4),
('BSIGRM97U52Y392L','Matteo','Moretti',50,2100,5),
('BZPRUD65R21V104M','Francesco','Russo',16,1200,NULL),
('AKEXDW24Z45W391C','Simone','Rossi',31,1850,6),
('DPYBFZ87R07T048H','Riccardo','Gialli',18,1400,NULL),
('WQKGIA96Y75U454B','Andrea','Ferrari',55,2250,7),
('GGBCVG53H72T045C','Paolo','Bruni',63,2500,NULL);

INSERT INTO materiale(unicode,costo,categoria) VALUES('Fe370',1.10,'ACCIAIO'),
('C45',1.20,'ACCIAIO'),
('7075',1.60,'ALLUMINIO'),
('6082',1.50,'ALLUMINIO'),
('POM',0.50,'PLASTICA'),
('T55',3.50,'TITANIO');

INSERT INTO prodotto(codice,tempo,costo,peso,materiale) VALUES('AX01',45,0.90,0.30,'C45'),
('BA02',30,0.70,0.25,'C45'),
('CX01',20,0.40,0.20,'Fe370'),
('VW40',20,0.35,0.10,'7075'),
('XW40',60,0.60,0.20,'7075'),
('NH80',90,1.50,0.20,'6082'),
('GL68',15,0.10,0.15,'POM'),
('QQ99',130,5.40,0.35,'T55');

INSERT INTO magazzino_materiali(codice,posizione) VALUES(1,'N'),
(1,'S'),
(1,'E'),
(1,'O'),
(2,'O');

INSERT INTO magazzino_prodotti(codice,posizione) VALUES(1,'N'),
(2,'N'),
(1,'S'),
(2,'S'),
(3,'S');

INSERT INTO produzione(tornio,prodotto,inizio,fine,quantita) VALUES(1,'AX01','2024-01-10','2024-01-14',1000),
(2,'AX01','2024-02-05','2024-02-24',2000),
(3,'AX01','2024-03-07','2024-03-14',5000),
(4,'AX01','2024-05-08','2024-05-14',600),
(5,'AX01','2024-08-18','2024-08-21',800),
(6,'AX01','2024-09-11','2024-09-14',800),
(7,'AX01','2024-06-13','2024-06-14',500),
(8,'AX01','2024-05-09','2024-05-14',1200),
(1,'BA02','2024-02-10','2024-02-14',1000),
(2,'BA02','2024-03-05','2024-03-24',2000),
(3,'BA02','2024-04-07','2024-04-14',5000),
(4,'BA02','2024-05-08','2024-05-14',600),
(5,'CX01','2025-03-10','2025-03-14',1000),
(6,'CX01','2025-04-05','2025-04-24',2000),
(7,'CX01','2025-05-07','2025-05-14',5000),
(8,'CX01','2025-06-08','2025-06-14',600),
(1,'VW40','2023-02-10','2023-02-14',1000),
(2,'VW40','2023-03-05','2023-03-24',2000),
(3,'XW40','2023-02-10','2023-02-14',1000),
(4,'XW40','2023-03-05','2023-03-24',2000),
(5,'NH80','2022-02-10','2022-02-14',1000),
(6,'NH80','2022-03-05','2022-03-24',2000),
(7,'GL68','2021-02-10','2021-02-14',1000),
(8,'GL68','2021-03-05','2021-03-24',2000),
(7,'QQ99','2021-02-10','2021-02-14',50),
(7,'QQ99','2021-04-05','2021-04-24',70),
(1,'BA02','2025-07-01',NULL,1000),
(2,'CX01','2025-07-01',NULL,2000),
(3,'AX01','2025-07-01',NULL,5000),
(4,'GL68','2025-07-01',NULL,600),
(5,'NH80','2025-07-01',NULL,1000);

INSERT INTO giacenza_materiale(materiale,magmat_codice,magmat_posizione,peso) VALUES('Fe370',1,'N',100),
('C45',1,'N',50),
('6082',1,'N',30),
('7075',1,'N',30),
('POM',1,'N',20),
('T55',1,'N',10),
('Fe370',1,'S',200),
('C45',1,'S',60),
('6082',1,'S',40),
('7075',1,'S',250),
('POM',1,'S',15),
('Fe370',1,'E',150),
('C45',1,'E',240),
('6082',1,'E',80),
('7075',1,'E',10),
('C45',1,'O',240),
('6082',1,'O',80),
('7075',1,'O',10);

INSERT INTO giacenza_prodotto(prodotto,magprod_codice,magprod_posizione,quantita) VALUES('AX01',1,'N',500),
('BA02',1,'N',300),
('CX01',1,'N',200),
('VW40',1,'N',1500),
('XW40',1,'N',2500),
('NH80',1,'N',700),
('GL68',1,'N',950),
('AX01',2,'N',300),
('BA02',2,'N',500),
('CX01',2,'N',1700),
('VW40',2,'N',2500),
('XW40',2,'N',500),
('NH80',2,'N',1200),
('AX01',1,'S',1300),
('BA02',1,'S',2500),
('CX01',1,'S',300),
('VW40',1,'S',200),
('XW40',1,'S',500),
('AX01',2,'S',1300),
('BA02',2,'S',2500),
('CX01',2,'S',300),
('AX01',3,'S',300),
('BA02',3,'S',500),
('CX01',3,'S',1700),
('VW40',3,'S',2500),
('XW40',3,'S',500),
('NH80',3,'S',1200);

/*CODICE DELLE QUERY*/

/* QUERY 1 */

SELECT nome, cognome, eta, stipendio
FROM operatore o,tornio t
WHERE o.tornio=t.id AND t.cn='FANUC'
ORDER BY stipendio DESC;

/* QUERY 2 */

SELECT produttore,modello
FROM tornio t,operatore o
WHERE t.id=o.tornio AND t.costo>=250000 AND o.eta<=50 AND o.eta>=20;

/* QUERY 3 GROUP BY + HAVING */

SELECT codice,giacenza,(costo*giacenza) as costo_totale  
FROM prodotto p JOIN(
	SELECT prodotto,SUM(quantita) AS giacenza
	FROM giacenza_prodotto
	GROUP BY prodotto
	HAVING SUM(quantita)>=3500) AS g ON p.codice=g.prodotto
ORDER BY costo_totale DESC;

/* QUERY 4 GROUP BY */

SELECT categoria,SUM(giacenza) AS giacenza
FROM materiale m JOIN (
	SELECT materiale,SUM(peso) AS giacenza
	FROM giacenza_materiale 
	GROUP BY materiale) AS g ON m.unicode=g.materiale
GROUP BY categoria
ORDER BY giacenza DESC;

/* QUERY 5 GROUP BY */

SELECT id,produttore,modello,media,ROUND((costo/media),2) AS costo_per_prodotto
FROM tornio t JOIN (
SELECT tornio,ROUND(AVG(quantita)) AS media
FROM produzione WHERE fine IS NOT NULL
GROUP BY tornio) AS q ON t.id=q.tornio
ORDER BY costo_per_prodotto DESC;

/* CREAZIONE INDICI */

CREATE INDEX idx_operatore ON operatore USING HASH (tornio);
CREATE INDEX idx_tornio ON tornio USING HASH (id);
CREATE INDEX idx_tornio_cn ON tornio USING HASH (cn);

CREATE INDEX idx_operatore_stip ON operatore USING (stipendio);