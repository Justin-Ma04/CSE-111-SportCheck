-- ============================================================================
-- CSE 111 Fall 2026: Project Checkpoint 2 Script
-- Project Title: SportCheck
-- Team Members: Brandon Cueto-Vasquez, Justin Ma
-- File: Checkpoint2-script.sql
-- ============================================================================

-- ============================================================================
-- SCHEMA MODIFICATIONS SINCE CHECKPOINT 1
-- ============================================================================
-- Modifications:
-- 1. Syntax Fix: Removed the trailing comma after the "location" column in the
--    Stadium table definition, which prevented the Checkpoint 1 DDL from
--    executing in SQLite. All eight Checkpoint 1 tables (Manager, Stadium,
--    Team, Player, Fan, Match, Plays, Predicts) are otherwise unchanged and are
--    already present, with sample data, in Checkpoint2-dbase.sqlite3.
-- 2. New Audit Table: Added PlayerStatusLog (log_id, player_id, old_status,
--    new_status, changed_at) to record status changes such as new injuries and
--    recoveries. It is created by this script (CREATE TABLE IF NOT EXISTS) and
--    populated automatically by the trigger trg_LogPlayerStatusChange.
-- 3. Performance Indexes Added: idx_player_team ON Player(team_id),
--    idx_match_stadium ON Match(stadium_id), idx_plays_match ON Plays(match_id),
--    idx_predicts_match ON Predicts(match_id), and idx_predicts_winner ON
--    Predicts(predicted_winner). These are created by this script
--    (CREATE INDEX IF NOT EXISTS) to speed up joins and filters.
-- 4. Trigger Integration: Added trg_ValidatePrediction  so that a
--    fan can only predict a team that is actually playing in that match, and
--    trg_LogPlayerStatusChange  for the audit table above.
-- ============================================================================

-- ============================================================================
-- MEMBER CONTRIBUTIONS SUMMARY (GROUPED AT THE TOP)
-- ============================================================================
--
-- SECTION 1: SIMPLE STATEMENTS
-- Statement 01: Brandon Cueto-Vasquez
-- Statement 02: Brandon Cueto-Vasquez
-- Statement 03: Justin Ma
-- Statement 04: Brandon Cueto-Vasquez
-- Statement 05: Justin Ma
-- Statement 06: Justin Ma
-- Statement 07: Brandon Cueto-Vasquez
-- Statement 08: Justin Ma
-- Statement 09: Brandon Cueto-Vasquez
-- Statement 10: Justin Ma
--
-- SECTION 2: INTERMEDIATE STATEMENTS
-- Statement 11: Brandon Cueto-Vasquez
-- Statement 12: Brandon Cueto-Vasquez
-- Statement 13: Brandon Cueto-Vasquez
-- Statement 14: Brandon Cueto-Vasquez
-- Statement 15: Brandon Cueto-Vasquez
-- Statement 16: Brandon Cueto-Vasquez
-- Statement 17: Justin Ma
-- Statement 18: Justin Ma
-- Statement 19: Justin Ma
-- Statement 20: Justin Ma
-- Statement 21: Justin Ma
--
-- SECTION 3: COMPLEX STATEMENTS
-- Statement 22: Justin Ma
-- Statement 23: Justin Ma
-- Statement 24: Justin Ma
-- Statement 25: Justin Ma
-- Statement 26: Justin Ma
-- Statement 27: Justin Ma
-- Statement 28: Justin Ma
-- Statement 29: Brandon Cueto-Vasquez
-- Statement 30: Brandon Cueto-Vasquez
-- Statement 31: Brandon Cueto-Vasquez
-- Statement 32: Brandon Cueto-Vasquez
-- Statement 33: Brandon Cueto-Vasquez
-- Statement 34: Brandon Cueto-Vasquez
-- ============================================================================

-- Ensure SQLite foreign key constraints are enforced
PRAGMA foreign_keys = ON;

-- Set output format for readability during evaluation
.headers on
.mode column


-- ============================================================================
-- SCHEMA REFINEMENTS APPLIED BY THIS SCRIPT (see items 2 and 3 above)
-- These use IF NOT EXISTS so they are safe to run against the submitted
-- database, which contains only the eight Checkpoint 1 tables.
-- ============================================================================

CREATE TABLE IF NOT EXISTS PlayerStatusLog (
    log_id INTEGER PRIMARY KEY AUTOINCREMENT,
    player_id INTEGER NOT NULL,
    old_status VARCHAR(50) NOT NULL,
    new_status VARCHAR(50) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (player_id) REFERENCES Player(player_id)
);

CREATE INDEX IF NOT EXISTS idx_player_team ON Player(team_id);
CREATE INDEX IF NOT EXISTS idx_match_stadium ON Match(stadium_id);
CREATE INDEX IF NOT EXISTS idx_plays_match ON Plays(match_id);
CREATE INDEX IF NOT EXISTS idx_predicts_match ON Predicts(match_id);
CREATE INDEX IF NOT EXISTS idx_predicts_winner ON Predicts(predicted_winner);


-- ============================================================================
-- SECTION 1: SIMPLE STATEMENTS (Statements 1 to 10)
-- Focus: Single-table projections/filters, simple inserts/updates/deletes,
--        basic sorting, simple aggregate functions, and pattern matching.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 01: Top Four Playoff Seeds
-- Explanation: List the four highest-seeded teams with their season records,
--              ordered from the top seed down.
-- ----------------------------------------------------------------------------
SELECT team_name, wins, losses, seed
FROM Team
WHERE seed <= 4
ORDER BY seed ASC;

-- ----------------------------------------------------------------------------
-- Statement 02: Players with Outstanding Issues
-- Explanation: Find every player who is currently injured (an outstanding
--              issue), sorted by player name.
-- ----------------------------------------------------------------------------
SELECT player_id, player_name, status
FROM Player
WHERE status = 'Injured'
ORDER BY player_name;

-- ----------------------------------------------------------------------------
-- Statement 03: Distinct Playoff Rounds
-- Explanation: List each distinct round number present in the Match table to
--              show how many stages the bracket contains.
-- ----------------------------------------------------------------------------
SELECT DISTINCT round
FROM Match
ORDER BY round;

-- ----------------------------------------------------------------------------
-- Statement 04: Stadium Pattern Search
-- Explanation: Find stadiums located in California or whose name contains the
--              word 'Arena', using LIKE pattern matching with OR.
-- ----------------------------------------------------------------------------
SELECT stadium_name, location
FROM Stadium
WHERE location LIKE '%, CA' OR stadium_name LIKE '%Arena%';

-- ----------------------------------------------------------------------------
-- Statement 05: League-Wide Record Summary
-- Explanation: Compute the number of teams, total wins, and the average,
--              highest, and lowest win totals across the whole league.
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_teams,
    SUM(wins) AS total_wins,
    ROUND(AVG(wins), 2) AS average_wins,
    MAX(wins) AS most_wins,
    MIN(wins) AS fewest_wins
FROM Team;

-- ----------------------------------------------------------------------------
-- Statement 06: Register a New Fan
-- Explanation: Insert a new fan account so the fan can start making
--              predictions on bracket matches.
-- ----------------------------------------------------------------------------
INSERT INTO Fan (fan_id, fan_name)
VALUES (11, 'Maya Torres');

-- ----------------------------------------------------------------------------
-- Statement 07: Add a New Stadium
-- Explanation: Insert a new stadium record that can later be assigned as a
--              home venue or a match location.
-- ----------------------------------------------------------------------------
INSERT INTO Stadium (stadium_id, stadium_name, location)
VALUES (9, 'Bay Overlook Park', 'San Jose, CA');

-- ----------------------------------------------------------------------------
-- Statement 08: Correct a Manager Name
-- Explanation: Update the Boston Panthers' manager record to include his
--              middle initial.
-- ----------------------------------------------------------------------------
UPDATE Manager
SET manager_name = 'William J. Brown'
WHERE manager_id = 8;

-- ----------------------------------------------------------------------------
-- Statement 09: Fix a Season Record
-- Explanation: Move one game from the loss column to the win column for the
--              Boston Panthers after an official scoring correction.
-- ----------------------------------------------------------------------------
UPDATE Team
SET wins = wins + 1,
    losses = losses - 1
WHERE team_id = 8;

-- ----------------------------------------------------------------------------
-- Statement 10: Retract a Prediction
-- Explanation: Delete the single prediction that fan 10 entered for match 4,
--              which the fan withdrew.
-- ----------------------------------------------------------------------------
DELETE FROM Predicts
WHERE fan_id = 10 AND match_id = 4;


-- ============================================================================
-- SECTION 2: INTERMEDIATE STATEMENTS (Statements 11 to 21)
-- Focus: Multi-table inner joins, left outer joins, aggregation with GROUP BY
--        and HAVING, scalar subqueries, table aliasing, and conditional updates.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 11: Teams with Manager and Home Stadium (3-Table Join)
-- Explanation: Show each team with its manager, home stadium, and location,
--              listed in seed order.
-- ----------------------------------------------------------------------------
SELECT
    T.team_name,
    M.manager_name,
    S.stadium_name AS home_stadium,
    S.location,
    T.seed
FROM Team T
JOIN Manager M ON T.manager_id = M.manager_id
JOIN Stadium S ON T.stadium_id = S.stadium_id
ORDER BY T.seed;

-- ----------------------------------------------------------------------------
-- Statement 12: Full Match Schedule with Teams and Scores (4-Table Join)
-- Explanation: List every match with its round, date, venue, and each
--              participating team's score.
-- ----------------------------------------------------------------------------
SELECT
    M.match_id,
    M.round,
    M.match_date,
    S.stadium_name,
    T.team_name,
    P.score
FROM Match M
JOIN Stadium S ON M.stadium_id = S.stadium_id
JOIN Plays P ON M.match_id = P.match_id
JOIN Team T ON P.team_id = T.team_id
ORDER BY M.match_date, M.match_id, T.team_name;

-- ----------------------------------------------------------------------------
-- Statement 13: Roster Size and Injured Players per Team
-- Explanation: Count the players on each team and how many of them are
--              injured, using a conditional CASE inside an aggregate.
-- ----------------------------------------------------------------------------
SELECT
    T.team_name,
    COUNT(P.player_id) AS roster_size,
    SUM(CASE WHEN P.status = 'Injured' THEN 1 ELSE 0 END) AS injured_players
FROM Team T
JOIN Player P ON T.team_id = P.team_id
GROUP BY T.team_id, T.team_name
ORDER BY injured_players DESC, T.team_name;

-- ----------------------------------------------------------------------------
-- Statement 14: Matches with Multiple Predictions (GROUP BY & HAVING)
-- Explanation: Identify matches that received at least three fan predictions
--              and count how many predictions each one has.
-- ----------------------------------------------------------------------------
SELECT
    M.match_id,
    M.round,
    COUNT(*) AS total_predictions
FROM Match M
JOIN Predicts PR ON M.match_id = PR.match_id
GROUP BY M.match_id, M.round
HAVING COUNT(*) >= 3
ORDER BY total_predictions DESC, M.match_id;

-- ----------------------------------------------------------------------------
-- Statement 15: Matches Hosted per Stadium (LEFT OUTER JOIN & GROUP BY)
-- Explanation: Count how many matches each stadium has hosted, keeping
--              stadiums that have never hosted one.
-- ----------------------------------------------------------------------------
SELECT
    S.stadium_id,
    S.stadium_name,
    COUNT(M.match_id) AS matches_hosted
FROM Stadium S
LEFT JOIN Match M ON S.stadium_id = M.stadium_id
GROUP BY S.stadium_id, S.stadium_name
ORDER BY matches_hosted DESC, S.stadium_id;

-- ----------------------------------------------------------------------------
-- Statement 16: Fans Who Have Not Made a Prediction (LEFT JOIN with NULL Test)
-- Explanation: Find registered fans who have never predicted a match winner by
--              left joining to Predicts and keeping unmatched rows.
-- ----------------------------------------------------------------------------
SELECT F.fan_id, F.fan_name
FROM Fan F
LEFT JOIN Predicts PR ON F.fan_id = PR.fan_id
WHERE PR.fan_id IS NULL;

-- ----------------------------------------------------------------------------
-- Statement 17: Teams Above the League Average (Scalar Subquery)
-- Explanation: Find teams whose win total is strictly higher than the average
--              win total of all teams.
-- ----------------------------------------------------------------------------
SELECT team_name, wins, losses
FROM Team
WHERE wins > (SELECT AVG(wins) FROM Team)
ORDER BY wins DESC;

-- ----------------------------------------------------------------------------
-- Statement 18: Total Points Scored per Team in the Playoffs
-- Explanation: Sum the points each team has scored across all bracket matches
--              and count how many matches they appeared in.
-- ----------------------------------------------------------------------------
SELECT
    T.team_name,
    COUNT(P.match_id) AS matches_in_bracket,
    SUM(P.score) AS total_points
FROM Team T
JOIN Plays P ON T.team_id = P.team_id
GROUP BY T.team_id, T.team_name
ORDER BY total_points DESC, T.team_name;

-- ----------------------------------------------------------------------------
-- Statement 19: Available Players on Semifinal Teams (Subquery with IN)
-- Explanation: List healthy (Active) players on teams that played in round 2,
--              ordered by seed, so managers know who can be in a lineup.
-- ----------------------------------------------------------------------------
SELECT T.seed, T.team_name, P.player_name
FROM Player P
JOIN Team T ON P.team_id = T.team_id
WHERE P.status = 'Active'
  AND T.team_id IN (
      SELECT PL.team_id
      FROM Plays PL
      JOIN Match M ON PL.match_id = M.match_id
      WHERE M.round = 2
  )
ORDER BY T.seed, P.player_name;

-- ----------------------------------------------------------------------------
-- Statement 20: Recover Injured Players on Losing-Record Teams (Conditional Update)
-- Explanation: Return injured players to Active status when their team finished
--              the season with more losses than wins.
-- ----------------------------------------------------------------------------
UPDATE Player
SET status = 'Active'
WHERE status = 'Injured'
  AND team_id IN (SELECT team_id FROM Team WHERE wins < losses);

-- ----------------------------------------------------------------------------
-- Statement 21: Stadiums That Have Never Hosted a Match (Subquery with NOT IN)
-- Explanation: Find stadiums that do not appear as the venue of any match in
--              the bracket.
-- ----------------------------------------------------------------------------
SELECT stadium_id, stadium_name, location
FROM Stadium
WHERE stadium_id NOT IN (SELECT stadium_id FROM Match)
ORDER BY stadium_id;


-- ============================================================================
-- SECTION 3: COMPLEX STATEMENTS (Statements 22 to 34)
-- Focus: Correlated subqueries (EXISTS/NOT EXISTS), set operations
--        (UNION, INTERSECT, EXCEPT), Common Table Expressions (WITH / CTEs),
--        window functions (ROW_NUMBER, DENSE_RANK), VIEW creation/querying,
--        triggers, and complex analytics.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 22: Fully Healthy Teams (Correlated NOT EXISTS)
-- Explanation: Find teams that have no injured player, by checking each team
--              against its own roster.
-- ----------------------------------------------------------------------------
SELECT T.team_name, T.seed
FROM Team T
WHERE NOT EXISTS (
    SELECT 1
    FROM Player P
    WHERE P.team_id = T.team_id
      AND P.status = 'Injured'
)
ORDER BY T.seed;

-- ----------------------------------------------------------------------------
-- Statement 23: Teams Eliminated in Round 1 (Set Difference with EXCEPT)
-- Explanation: Find teams that played in round 1 but did not play in round 2,
--              which are exactly the teams knocked out in the first round.
-- ----------------------------------------------------------------------------
SELECT T.team_id AS team_id, T.team_name AS team_name
FROM Team T
JOIN Plays P ON T.team_id = P.team_id
JOIN Match M ON P.match_id = M.match_id
WHERE M.round = 1
EXCEPT
SELECT T.team_id AS team_id, T.team_name AS team_name
FROM Team T
JOIN Plays P ON T.team_id = P.team_id
JOIN Match M ON P.match_id = M.match_id
WHERE M.round = 2
ORDER BY team_id;

-- ----------------------------------------------------------------------------
-- Statement 24: Teams That Reached Both the Semifinals and the Final (INTERSECT)
-- Explanation: Find teams that played in round 2 and also played in round 3,
--              using the relational INTERSECT operator.
-- ----------------------------------------------------------------------------
SELECT T.team_id AS team_id, T.team_name AS team_name
FROM Team T
JOIN Plays P ON T.team_id = P.team_id
JOIN Match M ON P.match_id = M.match_id
WHERE M.round = 2
INTERSECT
SELECT T.team_id AS team_id, T.team_name AS team_name
FROM Team T
JOIN Plays P ON T.team_id = P.team_id
JOIN Match M ON P.match_id = M.match_id
WHERE M.round = 3
ORDER BY team_id;

-- ----------------------------------------------------------------------------
-- Statement 25: Combined People Directory (UNION ALL)
-- Explanation: Build a single alphabetical directory of every manager, player,
--              and fan in the system, labeled by role.
-- ----------------------------------------------------------------------------
SELECT manager_name AS person_name, 'MANAGER' AS role
FROM Manager
UNION ALL
SELECT player_name AS person_name, 'PLAYER' AS role
FROM Player
UNION ALL
SELECT fan_name AS person_name, 'FAN' AS role
FROM Fan
ORDER BY person_name;

-- ----------------------------------------------------------------------------
-- Statement 26: Match Winners Using a CTE
-- Explanation: Use a Common Table Expression to find the top score in each
--              match, then report the winning team of every completed match.
-- ----------------------------------------------------------------------------
WITH MatchTop AS (
    SELECT match_id, MAX(score) AS top_score
    FROM Plays
    GROUP BY match_id
)
SELECT
    M.match_id,
    M.round,
    M.match_date,
    T.team_name AS winner,
    P.score AS winning_score
FROM MatchTop MT
JOIN Match M ON M.match_id = MT.match_id
JOIN Plays P ON P.match_id = MT.match_id AND P.score = MT.top_score
JOIN Team T ON T.team_id = P.team_id
ORDER BY M.round, M.match_id;

-- ----------------------------------------------------------------------------
-- Statement 27: Score Rankings per Round (Window Functions)
-- Explanation: Rank every team's score within its round using DENSE_RANK and
--              number the rows within each round using ROW_NUMBER.
-- ----------------------------------------------------------------------------
SELECT
    M.round,
    T.team_name,
    P.score,
    DENSE_RANK() OVER (PARTITION BY M.round ORDER BY P.score DESC) AS score_rank_in_round,
    ROW_NUMBER() OVER (PARTITION BY M.round ORDER BY P.score DESC, T.team_name) AS row_in_round
FROM Plays P
JOIN Match M ON P.match_id = M.match_id
JOIN Team T ON P.team_id = T.team_id
ORDER BY M.round, score_rank_in_round, T.team_name;

-- ----------------------------------------------------------------------------
-- Statement 28: Bracket View (CREATE VIEW)
-- Explanation: Create a view that pairs the two teams in each match with the
--              venue and scores, so fans can see who is playing whom.
-- ----------------------------------------------------------------------------
DROP VIEW IF EXISTS View_Bracket;

CREATE VIEW View_Bracket AS
SELECT
    M.match_id,
    M.round,
    M.match_date,
    S.stadium_name,
    TA.team_name AS team_a,
    PA.score AS score_a,
    TB.team_name AS team_b,
    PB.score AS score_b
FROM Match M
JOIN Stadium S ON M.stadium_id = S.stadium_id
JOIN Plays PA ON PA.match_id = M.match_id
JOIN Plays PB ON PB.match_id = M.match_id AND PA.team_id < PB.team_id
JOIN Team TA ON PA.team_id = TA.team_id
JOIN Team TB ON PB.team_id = TB.team_id;

-- ----------------------------------------------------------------------------
-- Statement 29: Semifinal and Final Results from the Bracket View
-- Explanation: Query View_Bracket for the round 2 and round 3 matches to show
--              the head-to-head pairings and scores of the late rounds.
-- ----------------------------------------------------------------------------
SELECT match_id, round, match_date, team_a, score_a, team_b, score_b, stadium_name
FROM View_Bracket
WHERE round >= 2
ORDER BY match_id;

-- ----------------------------------------------------------------------------
-- Statement 30: Prediction Validation Trigger
-- Explanation: Create a trigger that rejects a prediction unless the chosen
--              team is actually one of the teams playing in that match.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_ValidatePrediction;

CREATE TRIGGER trg_ValidatePrediction
BEFORE INSERT ON Predicts
FOR EACH ROW
WHEN NOT EXISTS (
    SELECT 1
    FROM Plays
    WHERE match_id = NEW.match_id
      AND team_id = NEW.predicted_winner
)
BEGIN
    SELECT RAISE(ABORT, 'predicted_winner must be a team playing in this match');
END;

-- ----------------------------------------------------------------------------
-- Statement 31: Player Status Audit Trigger
-- Explanation: Create a trigger that writes a row to PlayerStatusLog whenever
--              a player's status changes, such as a new injury or recovery.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_LogPlayerStatusChange;

CREATE TRIGGER trg_LogPlayerStatusChange
AFTER UPDATE OF status ON Player
FOR EACH ROW
WHEN OLD.status <> NEW.status
BEGIN
    INSERT INTO PlayerStatusLog (player_id, old_status, new_status)
    VALUES (NEW.player_id, OLD.status, NEW.status);
END;

-- ----------------------------------------------------------------------------
-- Statement 32: Log a New Injury (Fires the Audit Trigger)
-- Explanation: Mark Caleb Turner as injured, which automatically inserts an
--              audit row into PlayerStatusLog through the trigger above.
-- ----------------------------------------------------------------------------
UPDATE Player
SET status = 'Injured'
WHERE player_id = 7;

-- ----------------------------------------------------------------------------
-- Statement 33: Record a Valid Final Prediction (Passes the Validation Trigger)
-- Explanation: Insert a prediction from the new fan 11 for the final, picking
--              a team that is playing in match 7, so the trigger accepts it.
-- ----------------------------------------------------------------------------
INSERT INTO Predicts (fan_id, match_id, predicted_winner)
VALUES (11, 7, 2);

-- ----------------------------------------------------------------------------
-- Statement 34: Fan Prediction Accuracy (Multi-Join Analytics with CASE)
-- Explanation: For each fan, count predictions on completed matches, how many
--              picked the winning team, and the resulting accuracy percentage.
-- ----------------------------------------------------------------------------
SELECT
    F.fan_name,
    COUNT(*) AS completed_predictions,
    SUM(CASE WHEN PW.score = R.top_score THEN 1 ELSE 0 END) AS correct_predictions,
    ROUND(100.0 * SUM(CASE WHEN PW.score = R.top_score THEN 1 ELSE 0 END) / COUNT(*), 1) AS accuracy_pct
FROM Fan F
JOIN Predicts PR ON F.fan_id = PR.fan_id
JOIN (
    SELECT match_id, MAX(score) AS top_score
    FROM Plays
    GROUP BY match_id
) R ON R.match_id = PR.match_id
JOIN Plays PW ON PW.match_id = PR.match_id AND PW.team_id = PR.predicted_winner
WHERE R.top_score > 0
GROUP BY F.fan_id, F.fan_name
ORDER BY accuracy_pct DESC, F.fan_name;