#!/usr/bin/env python3
"""SportCheck: interactive command-line application for the playoff database.

Language / interface: Python 3 with the standard-library ``sqlite3`` module,
driven by a numbered CLI menu.

Usage:
    python3 sportcheck_app.py              # uses ./sportcheck.db
    python3 sportcheck_app.py --db my.db   # use a different database file

On first run, if the database file does not exist (or has no tables), it is
built from ``create_database.sql`` and ``insert_data.sql`` in this folder.
Delete the .db file to reset the demo data.

Safety notes:
  * Every value typed by the user is passed to SQLite as a bound parameter
    (``?`` placeholders). User input is never concatenated into SQL text.
  * ``PRAGMA foreign_keys = ON`` is set on every connection.
  * Every write runs inside a transaction (``with conn:``) that commits on
    success and rolls back on any error.
"""

import argparse
import os
import sqlite3
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_DB = os.path.join(HERE, "sportcheck.db")
VALID_STATUSES = ("Active", "Injured")

# ----------------------------------------------------------------------------
# Schema additions made since Checkpoint 1 (all idempotent: IF NOT EXISTS).
# These are the same refinements documented in the Checkpoint 2 script.
# ----------------------------------------------------------------------------
SCHEMA_EXTENSIONS = """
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

CREATE VIEW IF NOT EXISTS View_Bracket AS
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

CREATE TRIGGER IF NOT EXISTS trg_ValidatePrediction
BEFORE INSERT ON Predicts
FOR EACH ROW
WHEN NOT EXISTS (
    SELECT 1 FROM Plays
    WHERE match_id = NEW.match_id AND team_id = NEW.predicted_winner
)
BEGIN
    SELECT RAISE(ABORT, 'predicted_winner must be a team playing in this match');
END;

CREATE TRIGGER IF NOT EXISTS trg_LogPlayerStatusChange
AFTER UPDATE OF status ON Player
FOR EACH ROW
WHEN OLD.status <> NEW.status
BEGIN
    INSERT INTO PlayerStatusLog (player_id, old_status, new_status)
    VALUES (NEW.player_id, OLD.status, NEW.status);
END;
"""


# ============================================================================
# Database connection and transaction layer
# ============================================================================

def connect(db_path):
    """Open the database, build it on first run, and return the connection.

    Foreign key enforcement is switched on for the connection, rows are
    returned as ``sqlite3.Row`` so columns can be read by name, and the
    Checkpoint 2 schema additions (audit table, indexes, view, triggers) are
    created if they are missing.
    """
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row

    has_tables = conn.execute(
        "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'Team'"
    ).fetchone()
    if not has_tables:
        for script in ("create_database.sql", "insert_data.sql"):
            with open(os.path.join(HERE, script), encoding="utf-8") as handle:
                conn.executescript(handle.read())

    conn.execute("PRAGMA foreign_keys = ON")  # must be set per connection
    conn.executescript(SCHEMA_EXTENSIONS)
    conn.execute("PRAGMA foreign_keys = ON")  # executescript may reset state
    return conn


def friendly_error(exc):
    """Translate a low-level SQLite error into a message a user can act on."""
    text = str(exc)
    if "predicted_winner must be a team playing in this match" in text:
        return "That team is not playing in this match."
    if "UNIQUE constraint failed" in text:
        return "That fan has already made a prediction for this match."
    if "FOREIGN KEY constraint failed" in text:
        return "One of the IDs you entered does not exist."
    return f"Database error: {text}"


def run_write(conn, sql, params=()):
    """Run one INSERT/UPDATE/DELETE inside a transaction.

    Returns ``(cursor, None)`` on success or ``(None, message)`` on failure.
    ``with conn`` commits when the block succeeds and rolls back if any
    exception escapes, so a failed write never leaves partial changes.
    """
    try:
        with conn:
            cursor = conn.execute(sql, params)
        return cursor, None
    except sqlite3.IntegrityError as exc:
        return None, friendly_error(exc)
    except sqlite3.Error as exc:
        return None, f"Database error: {exc}"


def run_read(conn, sql, params=()):
    """Run a SELECT and return ``(rows, None)`` or ``(None, message)``."""
    try:
        return conn.execute(sql, params).fetchall(), None
    except sqlite3.Error as exc:
        return None, f"Database error: {exc}"


# ============================================================================
# Input helpers and formatted output
# ============================================================================

def ask_int(prompt, minimum=None, maximum=None, optional=False):
    """Prompt until the user enters a valid whole number.

    With ``optional=True`` an empty answer returns ``None``.
    """
    while True:
        raw = input(prompt).strip()
        if optional and raw == "":
            return None
        try:
            value = int(raw)
        except ValueError:
            print("  Please enter a whole number.")
            continue
        if minimum is not None and value < minimum:
            print(f"  Please enter a number that is at least {minimum}.")
            continue
        if maximum is not None and value > maximum:
            print(f"  Please enter a number that is at most {maximum}.")
            continue
        return value


def ask_text(prompt, max_length, optional=False):
    """Prompt for text, trimming spaces and enforcing a length limit."""
    while True:
        raw = input(prompt).strip()
        if raw == "" and not optional:
            print("  This field cannot be empty.")
            continue
        if len(raw) > max_length:
            print(f"  Please use at most {max_length} characters.")
            continue
        return raw


def like_pattern(text):
    """Build a safe LIKE pattern: wildcards typed by the user are escaped."""
    escaped = text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return f"%{escaped}%"


def print_table(rows):
    """Print rows as an aligned text table with a header line."""
    if not rows:
        print("  (no rows)")
        return
    headers = rows[0].keys()
    cells = [[("" if row[h] is None else str(row[h])) for h in headers]
             for row in rows]
    widths = [max(len(h), *(len(r[i]) for r in cells))
              for i, h in enumerate(headers)]
    line = "  ".join(h.ljust(w) for h, w in zip(headers, widths))
    print(line)
    print("  ".join("-" * w for w in widths))
    for row in cells:
        print("  ".join(value.ljust(w) for value, w in zip(row, widths)))


def show_error(message):
    print(f"  Could not complete that: {message}")


# ============================================================================
# Menu operations
# ============================================================================

def search_teams(conn):
    """1. SELECT: search teams by minimum wins and optional name text."""
    min_wins = ask_int("Minimum wins (0 for all): ", minimum=0)
    name = ask_text("Part of team name (blank for any): ", 100, optional=True)
    rows, err = run_read(
        conn,
        "SELECT team_id, team_name, wins, losses, seed "
        "FROM Team "
        "WHERE wins >= ? AND team_name LIKE ? ESCAPE '\\' "
        "ORDER BY seed",
        (min_wins, like_pattern(name)),
    )
    show_error(err) if err else print_table(rows)


def view_roster(conn):
    """2. SELECT (multi-table join): a team's manager, stadium and roster."""
    team_id = ask_int("Team ID: ", minimum=1)
    header, err = run_read(
        conn,
        "SELECT T.team_name, T.seed, M.manager_name, "
        "       S.stadium_name, S.location "
        "FROM Team T "
        "JOIN Manager M ON T.manager_id = M.manager_id "
        "JOIN Stadium S ON T.stadium_id = S.stadium_id "
        "WHERE T.team_id = ?",
        (team_id,),
    )
    if err:
        return show_error(err)
    if not header:
        return print("  No team has that ID.")
    print_table(header)
    print()
    players, err = run_read(
        conn,
        "SELECT player_id, player_name, status "
        "FROM Player WHERE team_id = ? ORDER BY player_name",
        (team_id,),
    )
    show_error(err) if err else print_table(players)


def view_bracket(conn):
    """3. SELECT (view): match pairings and scores, optionally one round."""
    round_number = ask_int("Round number (blank for all rounds): ",
                           minimum=1, optional=True)
    rows, err = run_read(
        conn,
        "SELECT match_id, round, match_date, team_a, score_a, "
        "       team_b, score_b, stadium_name "
        "FROM View_Bracket "
        "WHERE (? IS NULL OR round = ?) "
        "ORDER BY match_id",
        (round_number, round_number),
    )
    show_error(err) if err else print_table(rows)


def register_fan(conn):
    """4. INSERT: add a new fan; the database assigns the fan_id."""
    name = ask_text("Fan name: ", 150)
    cursor, err = run_write(
        conn, "INSERT INTO Fan (fan_name) VALUES (?)", (name,))
    if err:
        return show_error(err)
    print(f"  Registered {name} as fan #{cursor.lastrowid}.")


def make_prediction(conn):
    """5. INSERT + TRIGGER: record a prediction.

    The trigger ``trg_ValidatePrediction`` rejects a team that is not playing
    in the chosen match; the primary key rejects a second prediction by the
    same fan for the same match.
    """
    fan_id = ask_int("Fan ID: ", minimum=1)
    match_id = ask_int("Match ID: ", minimum=1)
    team_id = ask_int("Predicted winner (team ID): ", minimum=1)
    cursor, err = run_write(
        conn,
        "INSERT INTO Predicts (fan_id, match_id, predicted_winner) "
        "VALUES (?, ?, ?)",
        (fan_id, match_id, team_id),
    )
    if err:
        return show_error(err)
    print("  Prediction saved.")


def update_player_status(conn):
    """6. UPDATE + TRIGGER: change a player's status.

    ``trg_LogPlayerStatusChange`` writes the change to PlayerStatusLog, and
    the newest log row for the player is shown as confirmation.
    """
    player_id = ask_int("Player ID: ", minimum=1)
    current, err = run_read(
        conn,
        "SELECT player_name, status FROM Player WHERE player_id = ?",
        (player_id,),
    )
    if err:
        return show_error(err)
    if not current:
        return print("  No player has that ID.")

    print(f"  {current[0]['player_name']} is currently {current[0]['status']}.")
    for number, status in enumerate(VALID_STATUSES, start=1):
        print(f"    {number}. {status}")
    choice = ask_int("New status: ", minimum=1, maximum=len(VALID_STATUSES))
    new_status = VALID_STATUSES[choice - 1]
    if new_status == current[0]["status"]:
        return print("  No change: the player already has that status.")

    cursor, err = run_write(
        conn,
        "UPDATE Player SET status = ? WHERE player_id = ?",
        (new_status, player_id),
    )
    if err:
        return show_error(err)
    print("  Status updated. Audit log entry:")
    log, err = run_read(
        conn,
        "SELECT log_id, player_id, old_status, new_status, changed_at "
        "FROM PlayerStatusLog WHERE player_id = ? "
        "ORDER BY log_id DESC LIMIT 1",
        (player_id,),
    )
    show_error(err) if err else print_table(log)


def withdraw_prediction(conn):
    """7. DELETE: remove a fan's prediction for a match."""
    fan_id = ask_int("Fan ID: ", minimum=1)
    match_id = ask_int("Match ID: ", minimum=1)
    cursor, err = run_write(
        conn,
        "DELETE FROM Predicts WHERE fan_id = ? AND match_id = ?",
        (fan_id, match_id),
    )
    if err:
        return show_error(err)
    if cursor.rowcount == 0:
        print("  That fan has no prediction for that match.")
    else:
        print("  Prediction withdrawn.")


def fan_leaderboard(conn):
    """8. SELECT (CTE + window function): rank fans by prediction accuracy.

    A match winner is the team with the strictly highest score. Matches with
    a tied top score have no winner and are not graded.
    """
    top_n = ask_int("How many fans to show (1-50): ", minimum=1, maximum=50)
    rows, err = run_read(
        conn,
        "WITH top AS ( "
        "    SELECT match_id, MAX(score) AS top_score "
        "    FROM Plays GROUP BY match_id "
        "), winners AS ( "
        "    SELECT P.match_id, P.team_id "
        "    FROM Plays P "
        "    JOIN top T ON T.match_id = P.match_id AND P.score = T.top_score "
        "    WHERE (SELECT COUNT(*) FROM Plays Q "
        "           WHERE Q.match_id = P.match_id "
        "             AND Q.score = T.top_score) = 1 "
        "), stats AS ( "
        "    SELECT F.fan_id, F.fan_name, COUNT(*) AS graded, "
        "           SUM(CASE WHEN PR.predicted_winner = W.team_id "
        "                    THEN 1 ELSE 0 END) AS correct "
        "    FROM Fan F "
        "    JOIN Predicts PR ON PR.fan_id = F.fan_id "
        "    JOIN winners W ON W.match_id = PR.match_id "
        "    GROUP BY F.fan_id, F.fan_name "
        ") "
        "SELECT DENSE_RANK() OVER (ORDER BY 1.0 * correct / graded DESC) "
        "           AS rank, "
        "       fan_name, correct, graded, "
        "       ROUND(100.0 * correct / graded, 1) AS accuracy_pct "
        "FROM stats "
        "ORDER BY rank, fan_name "
        "LIMIT ?",
        (top_n,),
    )
    show_error(err) if err else print_table(rows)


# ============================================================================
# Main menu loop
# ============================================================================

MENU = [
    ("Search teams by wins and name", search_teams),
    ("View a team's manager, stadium and roster", view_roster),
    ("View bracket results (all rounds or one)", view_bracket),
    ("Register a new fan", register_fan),
    ("Predict a match winner", make_prediction),
    ("Update a player's status (logged)", update_player_status),
    ("Withdraw a prediction", withdraw_prediction),
    ("Fan accuracy leaderboard", fan_leaderboard),
]


def print_menu():
    print("\n=== SportCheck ===")
    for number, (label, _) in enumerate(MENU, start=1):
        print(f"  {number}. {label}")
    print("  0. Exit")


def main(argv=None):
    """Run the menu loop until the user chooses 0 or input ends."""
    parser = argparse.ArgumentParser(description="SportCheck playoff database")
    parser.add_argument("--db", default=DEFAULT_DB, help="SQLite database file")
    args = parser.parse_args(argv)

    conn = connect(args.db)
    try:
        while True:
            print_menu()
            choice = ask_int("Choose an option: ", minimum=0, maximum=len(MENU))
            if choice == 0:
                break
            print()
            MENU[choice - 1][1](conn)
    except (EOFError, KeyboardInterrupt):
        print()
    finally:
        conn.close()
    print("Goodbye.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
