-- ============================================================
-- lab7_transactions_securite.sql
-- Transactions, Isolation levels, Locks, Users & Privileges
-- ============================================================

/* ---------------------------
   Étape 1 : Base de démo
----------------------------*/
DROP DATABASE IF EXISTS banque_demo_lab;
CREATE DATABASE banque_demo_lab
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE banque_demo_lab;

/* ---------------------------
   Étape 2 : Table des comptes
----------------------------*/
DROP TABLE IF EXISTS compte_bancaire;

CREATE TABLE compte_bancaire (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  proprietaire    VARCHAR(100) NOT NULL,
  solde_eur       DECIMAL(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB;

-- Vérification structure
SHOW CREATE TABLE compte_bancaire\G

/* ---------------------------
   Étape 3 : Données d'exemple
----------------------------*/
INSERT INTO compte_bancaire (proprietaire, solde_eur) VALUES
  ('Alice', 1000.00),
  ('Bob',    500.00);

SELECT * FROM compte_bancaire;

/* ---------------------------
   Étape 4 : Transaction OK (COMMIT)
   Virement 200€ Alice -> Bob
----------------------------*/
START TRANSACTION;

UPDATE compte_bancaire
SET solde_eur = solde_eur - 200.00
WHERE proprietaire = 'Alice';

UPDATE compte_bancaire
SET solde_eur = solde_eur + 200.00
WHERE proprietaire = 'Bob';

COMMIT;

SELECT * FROM compte_bancaire;

/* ---------------------------
   Étape 5 : Transaction annulée (ROLLBACK)
   Tentative virement 2000€ (trop)
   Note: ce rollback est manuel (démonstration).
----------------------------*/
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

/* ============================================================
   Étape 6 : Niveaux d'isolation (à tester en 2 sessions)
   IMPORTANT : la partie ci-dessous est "guidée".
   Tu dois ouvrir deux terminaux mysql (Session A / Session B).
============================================================ */

/*
------------------- SESSION A (Terminal 1) -------------------
USE banque_demo_lab;

-- Test READ COMMITTED (non-repeatable read possible)
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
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

/* ============================================================
   Étape 7 : Verrous explicites (Locks) - à tester en 2 sessions
============================================================ */

/*
------------------- SESSION A (Terminal 1) -------------------
USE banque_demo_lab;

START TRANSACTION;

-- Verrouille la ligne d'Alice (lock en écriture)
SELECT * FROM compte_bancaire
WHERE proprietaire='Alice'
FOR UPDATE;

-- Laisser ouvert, aller à SESSION B


------------------- SESSION B (Terminal 2) -------------------
USE banque_demo_lab;

-- Cette requête va attendre (bloquée) tant que SESSION A ne commit/rollback pas
UPDATE compte_bancaire
SET solde_eur = solde_eur + 10.00
WHERE proprietaire='Alice';

COMMIT;

------------------- Retour SESSION A -------------------------
COMMIT;
*/

/* ---------------------------
   Étape 8 : Sécurisation (Users & Privileges)
   ⚠️ Nécessite un compte admin (root) pour exécuter.
----------------------------*/

-- Nettoyage si l'utilisateur existe déjà
DROP USER IF EXISTS 'app_client'@'localhost';

CREATE USER 'app_client'@'localhost' IDENTIFIED BY 'P@ssw0rd!';

-- Donner seulement les droits nécessaires
GRANT SELECT, INSERT, UPDATE ON banque_demo_lab.compte_bancaire TO 'app_client'@'localhost';
FLUSH PRIVILEGES;

-- Vérification (liste des privilèges)
SHOW GRANTS FOR 'app_client'@'localhost';

-- Test manuel (dans le terminal) :
-- mysql -u app_client -p banque_demo_lab
-- -> essayer: DELETE FROM compte_bancaire WHERE proprietaire='Alice';  (doit échouer)
-- -> essayer: DROP TABLE compte_bancaire; (doit échouer)

-- Révocation d'un droit (UPDATE) + refresh
REVOKE UPDATE ON banque_demo_lab.compte_bancaire FROM 'app_client'@'localhost';
FLUSH PRIVILEGES;

SHOW GRANTS FOR 'app_client'@'localhost';

-- Fin
SELECT 'lab7 ready' AS status;



and this also toataly diff no plagiat%@#!
