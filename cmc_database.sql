-- ============================================================
--  CMC PORTAL — DATABASE SCHEMA & SAMPLE DATA
--  MySQL / MariaDB 10.5+
--  All passwords in sample data = "password123" (bcrypt)
-- ============================================================

CREATE DATABASE IF NOT EXISTS cmc_portal
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE cmc_portal;

-- ────────────────────────────────────────────────
--  1. FILIERES  (branches / programs)
-- ────────────────────────────────────────────────
CREATE TABLE filieres (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    code        VARCHAR(20)  NOT NULL UNIQUE,
    nom         VARCHAR(100) NOT NULL,
    description TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO filieres (code, nom, description) VALUES
('DEV_WEB', 'Développement Digital — Web',  'Formation web full-stack (HTML, JS, PHP, BD)'),
('AI',      'Intelligence Artificielle',     'Data science, Python, ML, deep learning'),
('LOG',     'Logistique',                    'Gestion des stocks, supply chain, transport');

-- ────────────────────────────────────────────────
--  2. ANNEES SCOLAIRES
-- ────────────────────────────────────────────────
CREATE TABLE annees_scolaires (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    libelle  VARCHAR(20) NOT NULL,
    en_cours TINYINT(1) DEFAULT 0
);

INSERT INTO annees_scolaires (libelle, en_cours) VALUES
('2024-2025', 0),
('2025-2026', 1);

-- ────────────────────────────────────────────────
--  3. CLASSES  (groupes)
-- ────────────────────────────────────────────────
CREATE TABLE classes (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    nom               VARCHAR(50) NOT NULL,
    annee_etude       TINYINT NOT NULL,        -- 1 or 2
    filiere_id        INT NOT NULL,
    annee_scolaire_id INT NOT NULL,
    FOREIGN KEY (filiere_id)        REFERENCES filieres(id),
    FOREIGN KEY (annee_scolaire_id) REFERENCES annees_scolaires(id)
);

INSERT INTO classes (nom, annee_etude, filiere_id, annee_scolaire_id) VALUES
('DEV1A', 1, 1, 2),
('DEV2A', 2, 1, 2),
('AI1A',  1, 2, 2),
('AI2A',  2, 2, 2),
('LOG1A', 1, 3, 2),
('LOG2A', 2, 3, 2);

-- ────────────────────────────────────────────────
--  4. STAGIAIRES  (students)
-- ────────────────────────────────────────────────
CREATE TABLE stagiaires (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    nom            VARCHAR(60)  NOT NULL,
    prenom         VARCHAR(60)  NOT NULL,
    email          VARCHAR(120) NOT NULL UNIQUE,
    mot_de_passe   VARCHAR(255) NOT NULL,
    classe_id      INT NOT NULL,
    cne            VARCHAR(20) UNIQUE,
    date_naissance DATE,
    actif          TINYINT(1) DEFAULT 1,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (classe_id) REFERENCES classes(id)
);

-- password = "password123"
INSERT INTO stagiaires (nom, prenom, email, mot_de_passe, classe_id, cne, date_naissance) VALUES
('El Amrani', 'Wiam',    'wiam.elamrani@cmc.ma',    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 1, 'CNE001', '2003-05-14'),
('Benali',    'Houssam', 'houssam.benali@cmc.ma',   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 1, 'CNE002', '2003-08-22'),
('Tazi',      'Sara',    'sara.tazi@cmc.ma',         '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 1, 'CNE003', '2004-01-30'),
('Moussaoui', 'Yassine', 'yassine.moussaoui@cmc.ma', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 2, 'CNE004', '2002-11-05'),
('Khalil',    'Nour',    'nour.khalil@cmc.ma',       '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 3, 'CNE005', '2003-03-18'),
('Cherkaoui', 'Imane',   'imane.cherkaoui@cmc.ma',   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 5, 'CNE006', '2003-07-09');

-- ────────────────────────────────────────────────
--  5. MATIERES
-- ────────────────────────────────────────────────
CREATE TABLE matieres (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    code         VARCHAR(30) NOT NULL UNIQUE,
    nom          VARCHAR(120) NOT NULL,
    filiere_id   INT NOT NULL,
    annee_etude  TINYINT NOT NULL,
    coefficient  DECIMAL(4,2) DEFAULT 1.0,
    FOREIGN KEY (filiere_id) REFERENCES filieres(id)
);

-- Web Dev — Année 1
INSERT INTO matieres (code, nom, filiere_id, annee_etude, coefficient) VALUES
('WEB1_AR',   'Arabe',                      1, 1, 1.0),
('WEB1_FR',   'Français',                   1, 1, 1.0),
('WEB1_EN',   'Anglais',                    1, 1, 1.0),
('WEB1_PIE',  'PIE',                        1, 1, 1.5),
('WEB1_ALGO', 'Algorithme & Python',        1, 1, 2.0),
('WEB1_SWS',  'Site Web Statique',          1, 1, 2.0),
('WEB1_BD',   'Base de données',            1, 1, 2.0),
('WEB1_JS',   'JavaScript',                 1, 1, 2.0);

-- Web Dev — Année 2
INSERT INTO matieres (code, nom, filiere_id, annee_etude, coefficient) VALUES
('WEB2_AR',   'Arabe',                      1, 2, 1.0),
('WEB2_FR',   'Français',                   1, 2, 1.0),
('WEB2_EN',   'Anglais',                    1, 2, 1.0),
('WEB2_PIE',  'PIE',                        1, 2, 1.5),
('WEB2_PHP',  'PHP',                        1, 2, 2.0),
('WEB2_BD',   'Base de données avancée',    1, 2, 2.0),
('WEB2_JS',   'JavaScript Avancé',          1, 2, 2.0);

-- AI — Année 1
INSERT INTO matieres (code, nom, filiere_id, annee_etude, coefficient) VALUES
('AI1_AR',    'Arabe',                      2, 1, 1.0),
('AI1_FR',    'Français',                   2, 1, 1.0),
('AI1_EN',    'Anglais',                    2, 1, 1.0),
('AI1_PIE',   'PIE',                        2, 1, 1.5),
('AI1_ALGO',  'Algorithme & Python',        2, 1, 2.5),
('AI1_BD',    'Base de données',            2, 1, 2.0),
('AI1_MATH',  'Mathématiques pour IA',      2, 1, 2.0);

-- Logistique — Année 1
INSERT INTO matieres (code, nom, filiere_id, annee_etude, coefficient) VALUES
('LOG1_AR',   'Arabe',                      3, 1, 1.0),
('LOG1_FR',   'Français',                   3, 1, 1.0),
('LOG1_EN',   'Anglais',                    3, 1, 1.0),
('LOG1_PIE',  'PIE',                        3, 1, 1.5),
('LOG1_GEST', 'Gestion des stocks',         3, 1, 2.0),
('LOG1_TRAN', 'Transport & Distribution',   3, 1, 2.0),
('LOG1_SCM',  'Supply Chain Management',    3, 1, 2.0);

-- ────────────────────────────────────────────────
--  6. TYPES D'EVALUATIONS
-- ────────────────────────────────────────────────
CREATE TABLE type_evaluations (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    code    VARCHAR(20) NOT NULL UNIQUE,
    libelle VARCHAR(60) NOT NULL,
    poids   DECIMAL(5,2) DEFAULT 1.0
);

INSERT INTO type_evaluations (code, libelle, poids) VALUES
('C1',       'Contrôle 1',             1.0),
('C2',       'Contrôle 2',             1.0),
('C3',       'Contrôle 3',             1.0),
('EFM',      'Examen de Fin de Module',2.0),
('REGIONAL', 'Examen Régional',        3.0),
('NATIONAL', 'Examen National',        3.0);

-- ────────────────────────────────────────────────
--  7. NOTES
-- ────────────────────────────────────────────────
CREATE TABLE notes (
    id                 INT AUTO_INCREMENT PRIMARY KEY,
    stagiaire_id       INT NOT NULL,
    matiere_id         INT NOT NULL,
    type_eval_id       INT NOT NULL,
    annee_scolaire_id  INT NOT NULL,
    note               DECIMAL(5,2),       -- NULL = not yet graded
    date_saisie        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_note (stagiaire_id, matiere_id, type_eval_id, annee_scolaire_id),
    FOREIGN KEY (stagiaire_id)      REFERENCES stagiaires(id),
    FOREIGN KEY (matiere_id)        REFERENCES matieres(id),
    FOREIGN KEY (type_eval_id)      REFERENCES type_evaluations(id),
    FOREIGN KEY (annee_scolaire_id) REFERENCES annees_scolaires(id)
);

-- Helper: lookup IDs
-- Wiam (id=1), Houssam (id=2), Sara (id=3) → DEV1A
-- Yassine (id=4) → DEV2A
-- annee_scolaire 2025-2026 = id 2

-- Wiam — DEV1A — Année 1
INSERT INTO notes (stagiaire_id, matiere_id, type_eval_id, annee_scolaire_id, note) VALUES
-- Arabe
(1,(SELECT id FROM matieres WHERE code='WEB1_AR'),(SELECT id FROM type_evaluations WHERE code='C1'),2,14.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_AR'),(SELECT id FROM type_evaluations WHERE code='C2'),2,13.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_AR'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,13.50),
-- Français
(1,(SELECT id FROM matieres WHERE code='WEB1_FR'),(SELECT id FROM type_evaluations WHERE code='C1'),2,15.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_FR'),(SELECT id FROM type_evaluations WHERE code='C2'),2,14.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_FR'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,14.50),
-- Anglais
(1,(SELECT id FROM matieres WHERE code='WEB1_EN'),(SELECT id FROM type_evaluations WHERE code='C1'),2,16.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_EN'),(SELECT id FROM type_evaluations WHERE code='C2'),2,15.50),
(1,(SELECT id FROM matieres WHERE code='WEB1_EN'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,15.00),
-- PIE
(1,(SELECT id FROM matieres WHERE code='WEB1_PIE'),(SELECT id FROM type_evaluations WHERE code='C1'),2,17.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_PIE'),(SELECT id FROM type_evaluations WHERE code='C2'),2,16.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_PIE'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,17.00),
-- Algo & Python
(1,(SELECT id FROM matieres WHERE code='WEB1_ALGO'),(SELECT id FROM type_evaluations WHERE code='C1'),2,14.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_ALGO'),(SELECT id FROM type_evaluations WHERE code='C2'),2,15.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_ALGO'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,14.50),
-- Site Web Statique
(1,(SELECT id FROM matieres WHERE code='WEB1_SWS'),(SELECT id FROM type_evaluations WHERE code='C1'),2,18.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_SWS'),(SELECT id FROM type_evaluations WHERE code='C2'),2,17.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_SWS'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,17.50),
-- Base de données
(1,(SELECT id FROM matieres WHERE code='WEB1_BD'),(SELECT id FROM type_evaluations WHERE code='C1'),2,16.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_BD'),(SELECT id FROM type_evaluations WHERE code='C2'),2,14.50),
(1,(SELECT id FROM matieres WHERE code='WEB1_BD'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,15.00),
-- JavaScript (EFM not yet graded)
(1,(SELECT id FROM matieres WHERE code='WEB1_JS'),(SELECT id FROM type_evaluations WHERE code='C1'),2,15.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_JS'),(SELECT id FROM type_evaluations WHERE code='C2'),2,16.00),
(1,(SELECT id FROM matieres WHERE code='WEB1_JS'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,NULL);

-- Houssam — DEV1A — Année 1
INSERT INTO notes (stagiaire_id, matiere_id, type_eval_id, annee_scolaire_id, note) VALUES
(2,(SELECT id FROM matieres WHERE code='WEB1_AR'),(SELECT id FROM type_evaluations WHERE code='C1'),2,12.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_AR'),(SELECT id FROM type_evaluations WHERE code='C2'),2,11.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_AR'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,12.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_FR'),(SELECT id FROM type_evaluations WHERE code='C1'),2,13.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_FR'),(SELECT id FROM type_evaluations WHERE code='C2'),2,12.50),
(2,(SELECT id FROM matieres WHERE code='WEB1_FR'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,13.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_EN'),(SELECT id FROM type_evaluations WHERE code='C1'),2,14.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_EN'),(SELECT id FROM type_evaluations WHERE code='C2'),2,13.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_EN'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,13.50),
(2,(SELECT id FROM matieres WHERE code='WEB1_PIE'),(SELECT id FROM type_evaluations WHERE code='C1'),2,15.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_PIE'),(SELECT id FROM type_evaluations WHERE code='C2'),2,14.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_PIE'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,15.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_ALGO'),(SELECT id FROM type_evaluations WHERE code='C1'),2,16.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_ALGO'),(SELECT id FROM type_evaluations WHERE code='C2'),2,17.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_ALGO'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,16.50),
(2,(SELECT id FROM matieres WHERE code='WEB1_SWS'),(SELECT id FROM type_evaluations WHERE code='C1'),2,14.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_SWS'),(SELECT id FROM type_evaluations WHERE code='C2'),2,15.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_SWS'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,14.50),
(2,(SELECT id FROM matieres WHERE code='WEB1_BD'),(SELECT id FROM type_evaluations WHERE code='C1'),2,13.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_BD'),(SELECT id FROM type_evaluations WHERE code='C2'),2,12.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_BD'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,12.50),
(2,(SELECT id FROM matieres WHERE code='WEB1_JS'),(SELECT id FROM type_evaluations WHERE code='C1'),2,15.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_JS'),(SELECT id FROM type_evaluations WHERE code='C2'),2,14.00),
(2,(SELECT id FROM matieres WHERE code='WEB1_JS'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,NULL);

-- Yassine — DEV2A — Année 2 (includes Regional)
INSERT INTO notes (stagiaire_id, matiere_id, type_eval_id, annee_scolaire_id, note) VALUES
(4,(SELECT id FROM matieres WHERE code='WEB2_AR'),(SELECT id FROM type_evaluations WHERE code='C1'),2,13.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_AR'),(SELECT id FROM type_evaluations WHERE code='C2'),2,14.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_AR'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,13.50),
(4,(SELECT id FROM matieres WHERE code='WEB2_AR'),(SELECT id FROM type_evaluations WHERE code='REGIONAL'),2,14.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_FR'),(SELECT id FROM type_evaluations WHERE code='C1'),2,15.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_FR'),(SELECT id FROM type_evaluations WHERE code='C2'),2,14.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_FR'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,14.50),
(4,(SELECT id FROM matieres WHERE code='WEB2_FR'),(SELECT id FROM type_evaluations WHERE code='REGIONAL'),2,15.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_EN'),(SELECT id FROM type_evaluations WHERE code='C1'),2,16.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_EN'),(SELECT id FROM type_evaluations WHERE code='C2'),2,15.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_EN'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,15.50),
(4,(SELECT id FROM matieres WHERE code='WEB2_EN'),(SELECT id FROM type_evaluations WHERE code='REGIONAL'),2,16.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_PHP'),(SELECT id FROM type_evaluations WHERE code='C1'),2,15.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_PHP'),(SELECT id FROM type_evaluations WHERE code='C2'),2,16.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_PHP'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,15.50),
(4,(SELECT id FROM matieres WHERE code='WEB2_PHP'),(SELECT id FROM type_evaluations WHERE code='REGIONAL'),2,16.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_BD'),(SELECT id FROM type_evaluations WHERE code='C1'),2,14.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_BD'),(SELECT id FROM type_evaluations WHERE code='C2'),2,13.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_BD'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,14.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_BD'),(SELECT id FROM type_evaluations WHERE code='REGIONAL'),2,14.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_JS'),(SELECT id FROM type_evaluations WHERE code='C1'),2,16.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_JS'),(SELECT id FROM type_evaluations WHERE code='C2'),2,15.00),
(4,(SELECT id FROM matieres WHERE code='WEB2_JS'),(SELECT id FROM type_evaluations WHERE code='EFM'),2,15.50),
(4,(SELECT id FROM matieres WHERE code='WEB2_JS'),(SELECT id FROM type_evaluations WHERE code='REGIONAL'),2,NULL); -- not yet

-- ────────────────────────────────────────────────
--  8. ABSENCES & RETARDS
-- ────────────────────────────────────────────────
CREATE TABLE absences (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    stagiaire_id INT NOT NULL,
    date_absence DATE NOT NULL,
    heures       DECIMAL(4,1) NOT NULL DEFAULT 1.0,
    justifiee    TINYINT(1) DEFAULT 0,
    motif        VARCHAR(255),
    FOREIGN KEY (stagiaire_id) REFERENCES stagiaires(id)
);

CREATE TABLE retards (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    stagiaire_id INT NOT NULL,
    date_retard  DATETIME NOT NULL,
    minutes      INT DEFAULT 15,
    FOREIGN KEY (stagiaire_id) REFERENCES stagiaires(id)
);

INSERT INTO absences (stagiaire_id, date_absence, heures, justifiee, motif) VALUES
(1, '2025-10-14', 2.0, 1, 'Rendez-vous médical'),
(1, '2025-11-20', 1.0, 0, NULL),
(2, '2025-10-28', 4.0, 1, 'Maladie'),
(3, '2025-11-05', 2.0, 0, NULL);

INSERT INTO retards (stagiaire_id, date_retard, minutes) VALUES
(1, '2025-10-07 08:25:00', 25),
(1, '2025-11-12 08:18:00', 18),
(2, '2025-10-15 08:35:00', 35);

-- ────────────────────────────────────────────────
--  9. FORMATEURS / ADMINS
-- ────────────────────────────────────────────────
CREATE TABLE formateurs (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    nom          VARCHAR(60) NOT NULL,
    prenom       VARCHAR(60) NOT NULL,
    email        VARCHAR(120) NOT NULL UNIQUE,
    mot_de_passe VARCHAR(255) NOT NULL,
    role         ENUM('admin','formateur') DEFAULT 'formateur',
    actif        TINYINT(1) DEFAULT 1,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO formateurs (nom, prenom, email, mot_de_passe, role) VALUES
('Admin',   'CMC',    'admin@cmc.ma',       '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 'admin'),
('Berrada', 'Khalid', 'k.berrada@cmc.ma',   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 'formateur'),
('Alaoui',  'Fatima', 'f.alaoui@cmc.ma',    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uHxL2C', 'formateur');

-- ────────────────────────────────────────────────
--  VIEWS
-- ────────────────────────────────────────────────
CREATE VIEW vue_notes_completes AS
SELECT
    s.id                            AS stagiaire_id,
    CONCAT(s.prenom,' ',s.nom)      AS stagiaire,
    s.email,
    f.nom                           AS filiere,
    c.nom                           AS classe,
    c.annee_etude,
    mat.nom                         AS matiere,
    mat.code                        AS matiere_code,
    mat.coefficient,
    te.code                         AS type_eval,
    te.libelle                      AS libelle_eval,
    n.note,
    a.libelle                       AS annee_scolaire
FROM notes n
JOIN stagiaires       s   ON s.id   = n.stagiaire_id
JOIN matieres         mat ON mat.id = n.matiere_id
JOIN type_evaluations te  ON te.id  = n.type_eval_id
JOIN annees_scolaires a   ON a.id   = n.annee_scolaire_id
JOIN classes          c   ON c.id   = s.classe_id
JOIN filieres         f   ON f.id   = c.filiere_id;

CREATE VIEW vue_moyennes_modules AS
SELECT
    stagiaire_id, stagiaire, filiere, classe,
    annee_etude, matiere, matiere_code, annee_scolaire,
    ROUND(AVG(note), 2)  AS moyenne_module,
    COUNT(note)          AS nb_notes_saisies
FROM vue_notes_completes
WHERE note IS NOT NULL
GROUP BY stagiaire_id, stagiaire, filiere, classe, annee_etude, matiere, matiere_code, annee_scolaire;

CREATE VIEW vue_moyenne_generale AS
SELECT
    stagiaire_id, stagiaire, filiere, classe,
    annee_etude, annee_scolaire,
    ROUND(AVG(note), 2) AS moyenne_generale,
    MIN(note)           AS note_min,
    MAX(note)           AS note_max
FROM vue_notes_completes
WHERE note IS NOT NULL
GROUP BY stagiaire_id, stagiaire, filiere, classe, annee_etude, annee_scolaire;
