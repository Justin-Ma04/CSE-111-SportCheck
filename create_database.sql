PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS Manager (
    manager_id INTEGER PRIMARY KEY,
    manager_name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS Stadium (
    stadium_id INTEGER PRIMARY KEY,
    stadium_name VARCHAR(100) NOT NULL,
    location VARCHAR(150) NOT NULL
);

CREATE TABLE IF NOT EXISTS Team (
    team_id INTEGER PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL,
    wins INTEGER NOT NULL DEFAULT 0,
    losses INTEGER NOT NULL DEFAULT 0,
    seed INTEGER,
    manager_id INTEGER NOT NULL,
    stadium_id INTEGER NOT NULL,
    FOREIGN KEY (manager_id) REFERENCES Manager(manager_id),
    FOREIGN KEY (stadium_id) REFERENCES Stadium(stadium_id)
);

CREATE TABLE IF NOT EXISTS Player (
    player_id INTEGER PRIMARY KEY,
    player_name VARCHAR(100) NOT NULL,
    status VARCHAR(50) NOT NULL,
    team_id INTEGER NOT NULL,
    FOREIGN KEY (team_id) REFERENCES Team(team_id)
);

CREATE TABLE IF NOT EXISTS Fan (
    fan_id INTEGER PRIMARY KEY,
    fan_name VARCHAR(150) NOT NULL
);

CREATE TABLE IF NOT EXISTS Match (
    match_id INTEGER PRIMARY KEY,
    round INTEGER NOT NULL,
    match_date DATE NOT NULL,
    stadium_id INTEGER NOT NULL,
    FOREIGN KEY (stadium_id) REFERENCES Stadium(stadium_id)
);

CREATE TABLE IF NOT EXISTS Plays (
    team_id INTEGER NOT NULL,
    match_id INTEGER NOT NULL,
    score INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (team_id, match_id),
    FOREIGN KEY (team_id) REFERENCES Team(team_id),
    FOREIGN KEY (match_id) REFERENCES Match(match_id)
);

CREATE TABLE IF NOT EXISTS Predicts (
    fan_id INTEGER NOT NULL,
    match_id INTEGER NOT NULL,
    predicted_winner INTEGER NOT NULL,
    PRIMARY KEY (fan_id, match_id),
    FOREIGN KEY (fan_id) REFERENCES Fan(fan_id),
    FOREIGN KEY (match_id) REFERENCES Match(match_id),
    FOREIGN KEY (predicted_winner) REFERENCES Team(team_id)
);
