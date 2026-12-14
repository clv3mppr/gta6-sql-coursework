
SET NAMES utf8mb4;
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION,ONLY_FULL_GROUP_BY';
CREATE DATABASE IF NOT EXISTS gta6_coursework CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gta6_coursework;

DROP VIEW IF EXISTS v_guest_menu;
DROP VIEW IF EXISTS v_character_form;
DROP TABLE IF EXISTS vehicle_purchases;
DROP TABLE IF EXISTS mission_participants;
DROP TABLE IF EXISTS properties;
DROP TABLE IF EXISTS vehicles;
DROP TABLE IF EXISTS missions;
DROP TABLE IF EXISTS characters;
DROP TABLE IF EXISTS districts;

CREATE TABLE districts (
    district_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name VARCHAR(80) NOT NULL,
    danger_level TINYINT NOT NULL DEFAULT 1,
    PRIMARY KEY (district_id),
    CONSTRAINT uq_district_name UNIQUE (name),
    CONSTRAINT ck_district_danger CHECK (danger_level BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE characters (
    character_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nickname VARCHAR(40) NOT NULL,
    phone VARCHAR(20) NULL COMMENT 'NULL: телефон не указан; не пустая строка и не число 0',
    balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    wanted_level TINYINT NOT NULL DEFAULT 0,
    district_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (character_id),
    CONSTRAINT uq_character_nickname UNIQUE (nickname),
    CONSTRAINT uq_character_phone UNIQUE (phone),
    CONSTRAINT ck_character_balance CHECK (balance >= 0),
    CONSTRAINT ck_character_wanted CHECK (wanted_level BETWEEN 0 AND 5),
    CONSTRAINT ck_character_phone CHECK (phone IS NULL OR CHAR_LENGTH(TRIM(phone)) > 0),
    CONSTRAINT fk_character_district FOREIGN KEY (district_id)
        REFERENCES districts(district_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE missions (
    mission_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    district_id INT UNSIGNED NOT NULL,
    reward DECIMAL(12,2) NOT NULL,
    difficulty TINYINT NOT NULL DEFAULT 1,
    PRIMARY KEY (mission_id),
    CONSTRAINT uq_mission_title UNIQUE (title),
    CONSTRAINT ck_mission_reward CHECK (reward > 0),
    CONSTRAINT ck_mission_difficulty CHECK (difficulty BETWEEN 1 AND 5),
    CONSTRAINT fk_mission_district FOREIGN KEY (district_id)
        REFERENCES districts(district_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE vehicles (
    vehicle_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    model VARCHAR(80) NOT NULL,
    plate VARCHAR(12) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    owner_id INT UNSIGNED NULL COMMENT 'NULL: транспорт доступен в магазине, владельца нет',
    PRIMARY KEY (vehicle_id),
    CONSTRAINT uq_vehicle_plate UNIQUE (plate),
    CONSTRAINT ck_vehicle_price CHECK (price > 0),
    CONSTRAINT fk_vehicle_owner FOREIGN KEY (owner_id)
        REFERENCES characters(character_id) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE properties (
    property_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    district_id INT UNSIGNED NOT NULL,
    owner_id INT UNSIGNED NULL,
    price DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (property_id),
    CONSTRAINT uq_property_title UNIQUE (title),
    CONSTRAINT ck_property_price CHECK (price > 0),
    CONSTRAINT fk_property_district FOREIGN KEY (district_id)
        REFERENCES districts(district_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_property_owner FOREIGN KEY (owner_id)
        REFERENCES characters(character_id) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE mission_participants (
    participant_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    character_id INT UNSIGNED NOT NULL,
    mission_id INT UNSIGNED NOT NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'planned',
    finished_on DATE NULL COMMENT 'NULL: прохождение ещё не завершено',
    PRIMARY KEY (participant_id),
    CONSTRAINT uq_participant_pair UNIQUE (character_id, mission_id),
    CONSTRAINT ck_participant_status CHECK (status IN ('planned','completed','failed')),
    CONSTRAINT ck_participant_date CHECK (
        (status = 'planned' AND finished_on IS NULL)
        OR (status IN ('completed','failed') AND finished_on IS NOT NULL)
    ),
    CONSTRAINT fk_participant_character FOREIGN KEY (character_id)
        REFERENCES characters(character_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_participant_mission FOREIGN KEY (mission_id)
        REFERENCES missions(mission_id) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE vehicle_purchases (
    purchase_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    buyer_id INT UNSIGNED NOT NULL,
    vehicle_id INT UNSIGNED NOT NULL,
    paid_amount DECIMAL(12,2) NOT NULL,
    purchased_on DATE NOT NULL,
    PRIMARY KEY (purchase_id),
    CONSTRAINT ck_purchase_amount CHECK (paid_amount > 0),
    CONSTRAINT fk_purchase_buyer FOREIGN KEY (buyer_id)
        REFERENCES characters(character_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_purchase_vehicle FOREIGN KEY (vehicle_id)
        REFERENCES vehicles(vehicle_id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

INSERT INTO districts (name, danger_level) VALUES
('Неон-Бич',2),('Старый порт',4),('Палм-Хиллз',1),('Индустриальный пояс',5),('Озерный округ',3);

INSERT INTO characters (nickname,phone,balance,wanted_level,district_id) VALUES
('Neon','555-0101',150000.00,2,1),('Maya','555-0102',95000.00,0,3),
('Rico','555-0103',42000.00,3,2),('Alex',NULL,18000.00,1,1),
('Vega','555-0105',230000.00,4,4),('Sky',NULL,76000.00,0,5),
('Ghost','555-0107',12000.00,5,2),('Luna',NULL,56000.00,0,3);

INSERT INTO missions (title,district_id,reward,difficulty) VALUES
('Ночная доставка',1,5000.00,1),('Гонка на набережной',1,12000.00,2),
('Сигнал из порта',2,18000.00,3),('Тайник в холмах',3,8000.00,2),
('Промышленный маршрут',4,25000.00,4),('Озерный рейс',5,15000.00,3),
('Последний поворот',1,30000.00,5),('Портовый курьер',2,7000.00,2),
('Панорама города',3,6000.00,1),('Смена маршрута',4,22000.00,4);

INSERT INTO vehicles (model,plate,price,owner_id) VALUES
('Comet Nova','NEON001',60000.00,1),('Palm Sedan','PALM002',45000.00,2),
('Dock Runner','DOCK003',28000.00,3),('Night Coupe','NITE004',80000.00,5),
('Lake SUV','LAKE005',52000.00,6),('Metro Compact','CITY006',18000.00,4),
('Sunrise Sport','SUN007',95000.00,5),('Coast Cruiser','SEA008',36000.00,8),
('Neon Hatch','SHOP009',30000.00,NULL),('Port Pickup','SHOP010',40000.00,NULL),
('Hill Racer','SHOP011',120000.00,NULL),('Lake Bike','SHOP012',16000.00,NULL);

INSERT INTO properties (title,district_id,owner_id,price) VALUES
('Квартира у пляжа',1,1,180000.00),('Дом на холме',3,2,320000.00),
('Гараж у доков',2,3,65000.00),('Лофт у завода',4,5,210000.00),
('Дом у озера',5,6,240000.00),('Студия у парка',3,8,110000.00),
('Свободный гараж',1,NULL,50000.00),('Свободный дом',5,NULL,270000.00);

INSERT INTO mission_participants (character_id,mission_id,status,finished_on) VALUES
(1,1,'completed','2026-11-01'),(1,2,'completed','2026-11-02'),
(1,3,'completed','2026-11-03'),(1,7,'planned',NULL),
(2,1,'completed','2026-11-01'),(2,4,'completed','2026-11-03'),(2,9,'completed','2026-11-04'),
(3,3,'completed','2026-11-05'),(3,8,'failed','2026-11-06'),(3,5,'planned',NULL),
(4,1,'completed','2026-11-02'),(4,2,'planned',NULL),
(5,5,'completed','2026-11-07'),(5,7,'completed','2026-11-08'),(5,10,'planned',NULL),
(6,6,'completed','2026-11-07'),(6,9,'completed','2026-11-09'),
(7,8,'failed','2026-11-10'),(8,4,'completed','2026-11-10'),(8,9,'planned',NULL);

INSERT INTO vehicle_purchases (buyer_id,vehicle_id,paid_amount,purchased_on) VALUES
(1,1,60000.00,'2026-10-01'),(2,2,45000.00,'2026-10-02'),
(3,3,28000.00,'2026-10-03'),(5,4,80000.00,'2026-10-04');

CREATE INDEX idx_missions_reward ON missions(reward);

CREATE SQL SECURITY DEFINER VIEW v_guest_menu AS
SELECT m.mission_id,m.title,d.name AS district_name,m.difficulty,m.reward
FROM missions AS m JOIN districts AS d ON d.district_id=m.district_id;

CREATE SQL SECURITY DEFINER VIEW v_character_form AS
SELECT c.character_id,c.nickname,d.name AS district_name,c.wanted_level,
       COALESCE(v.vehicle_count,0) AS vehicle_count,
       COALESCE(p.property_count,0) AS property_count,
       COALESCE(mp.completed_count,0) AS completed_count
FROM characters AS c
JOIN districts AS d ON d.district_id=c.district_id
LEFT JOIN (SELECT owner_id,COUNT(*) AS vehicle_count FROM vehicles
           WHERE owner_id IS NOT NULL GROUP BY owner_id) AS v ON v.owner_id=c.character_id
LEFT JOIN (SELECT owner_id,COUNT(*) AS property_count FROM properties
           WHERE owner_id IS NOT NULL GROUP BY owner_id) AS p ON p.owner_id=c.character_id
LEFT JOIN (SELECT character_id,COUNT(*) AS completed_count FROM mission_participants
           WHERE status='completed' GROUP BY character_id) AS mp ON mp.character_id=c.character_id;

SELECT 'districts' AS table_name,COUNT(*) AS row_count FROM districts
UNION ALL SELECT 'characters',COUNT(*) FROM characters
UNION ALL SELECT 'missions',COUNT(*) FROM missions
UNION ALL SELECT 'vehicles',COUNT(*) FROM vehicles
UNION ALL SELECT 'properties',COUNT(*) FROM properties
UNION ALL SELECT 'mission_participants',COUNT(*) FROM mission_participants
UNION ALL SELECT 'vehicle_purchases',COUNT(*) FROM vehicle_purchases;
