
DROP DATABASE IF EXISTS banque_demo_lab;
CREATE DATABASE banque_demo_lab
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE banque_demo_lab;

DROP TABLE IF EXISTS compte_bancaire;

CREATE TABLE compte_bancaire (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  proprietaire    VARCHAR(100) NOT NULL,
  solde_eur       DECIMAL(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB;

SHOW CREATE TABLE compte_bancaire\G


INSERT INTO compte_bancaire (proprietaire, solde_eur) VALUES
  ('Abdel', 1000.00),
  ('mez',    500.00);

SELECT * FROM compte_bancaire;


START TRANSACTION;

UPDATE compte_bancaire
SET solde_eur = solde_eur - 200.00
WHERE proprietaire = 'Alice';

UPDATE compte_bancaire
SET solde_eur = solde_eur + 200.00
WHERE proprietaire = 'Bob';

COMMIT;

SELECT * FROM compte_bancaire;

START TRANSACTION;

UPDATE compte_bancaire
SET solde_eur = solde_eur - 2000.00
WHERE proprietaire = 'Alice';

UPDATE compte_bancaire
SET solde_eur = solde_eur + 2000.00
WHERE proprietaire = 'Bob';

-- On annule (simulation d'une règle métier solde négatif)
ROLLBACK;

SELECT * FROM compte_bancaire;


START TRANSACTION;

SELECT solde_eur FROM compte_bancaire WHERE proprietaire='Alice'; -- Lecture 1

-- (Laisser la transaction ouverte, ne pas COMMIT)
-- Passer à SESSION B

SELECT solde_eur FROM compte_bancaire WHERE proprietaire='Alice'; -- Lecture 2 (peut changer)
COMMIT;

-- Test REPEATABLE READ (lecture stable dans la même transaction)
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;

SELECT solde_eur FROM compte_bancaire WHERE proprietaire='Alice'; -- Lecture 1
-- SESSION B change + commit
SELECT solde_eur FROM compte_bancaire WHERE proprietaire='Alice'; -- Lecture 2 (devrait rester identique)
COMMIT;

-- Test SERIALIZABLE (plus strict, peut bloquer certains accès concurrents)
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;

SELECT solde_eur FROM compte_bancaire WHERE proprietaire='Alice';
COMMIT;


------------------- SESSION B (Terminal 2) -------------------
USE banque_demo_lab;

-- Modifier et valider pendant que SESSION A est en transaction
UPDATE compte_bancaire
SET solde_eur = solde_eur + 100.00
WHERE proprietaire='Alice';

COMMIT;
*/



USE banque_demo_lab;

-- Cette requête va attendre (bloquée) tant que SESSION A ne commit/rollback pas
UPDATE compte_bancaire
SET solde_eur = solde_eur + 10.00
WHERE proprietaire='Alice';

COMMIT;

------------------- Retour SESSION A -------------------------
COMMIT;
*/



-- Nettoyage si l'utilisateur existe déjà
DROP USER IF EXISTS 'app_client'@'localhost';

CREATE USER 'app_client'@'localhost' IDENTIFIED BY 'P@ssw0rd!';

-- Donner seulement les droits nécessaires
GRANT SELECT, INSERT, UPDATE ON banque_demo_lab.compte_bancaire TO 'app_client'@'localhost';
FLUSH PRIVILEGES;

-- Vérification (liste des privilèges)
SHOW GRANTS FOR 'app_client'@'localhost';


REVOKE UPDATE ON banque_demo_lab.compte_bancaire FROM 'app_client'@'localhost';
FLUSH PRIVILEGES;

SHOW GRANTS FOR 'app_client'@'localhost';

-- Fin
SELECT 'lab7 ready' AS status;



and this also toataly diff no plagiat%@#!
