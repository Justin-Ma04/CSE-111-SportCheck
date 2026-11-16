INSERT INTO Manager (manager_id, manager_name) VALUES
(1, 'Michael Carter'),
(2, 'David Thompson'),
(3, 'Robert Martinez'),
(4, 'James Wilson'),
(5, 'Daniel Anderson'),
(6, 'Christopher Lee'),
(7, 'Anthony Garcia'),
(8, 'William Brown');

INSERT INTO Stadium (stadium_id, stadium_name, location) VALUES
(1, 'Falcon Stadium', 'Los Angeles, CA'),
(2, 'Eagle Arena', 'San Francisco, CA'),
(3, 'Tiger Field', 'Chicago, IL'),
(4, 'Shark Stadium', 'Miami, FL'),
(5, 'Wolf Arena', 'Seattle, WA'),
(6, 'Bear Field', 'Denver, CO'),
(7, 'Lion Stadium', 'Dallas, TX'),
(8, 'Panther Arena', 'Boston, MA');

INSERT INTO Fan (fan_id, fan_name) VALUES
(1, 'Alex Johnson'),
(2, 'Sarah Williams'),
(3, 'Kevin Rodriguez'),
(4, 'Emily Davis'),
(5, 'Brian Miller'),
(6, 'Jessica Taylor'),
(7, 'Ryan Moore'),
(8, 'Olivia Harris'),
(9, 'Nathan Clark'),
(10, 'Sophia Lewis');

INSERT INTO Team (team_id, team_name, wins, losses, seed, manager_id, stadium_id) VALUES
(1, 'Los Angeles Falcons', 12, 2, 1, 1, 1),
(2, 'San Francisco Eagles', 11, 3, 2, 2, 2),
(3, 'Chicago Tigers', 10, 4, 3, 3, 3),
(4, 'Miami Sharks', 9, 5, 4, 4, 4),
(5, 'Seattle Wolves', 8, 6, 5, 5, 5),
(6, 'Denver Bears', 7, 7, 6, 6, 6),
(7, 'Dallas Lions', 6, 8, 7, 7, 7),
(8, 'Boston Panthers', 5, 9, 8, 8, 8);

INSERT INTO Player (player_id, player_name, status, team_id) VALUES
(1, 'Jason Mitchell', 'Active', 1),
(2, 'Tyler Brooks', 'Active', 1),
(3, 'Marcus Reed', 'Injured', 1),
(4, 'Ethan Parker', 'Active', 2),
(5, 'Noah Collins', 'Active', 2),
(6, 'Liam Foster', 'Active', 2),
(7, 'Caleb Turner', 'Active', 3),
(8, 'Jordan Hayes', 'Injured', 3),
(9, 'Dylan Cooper', 'Active', 3),
(10, 'Austin Bennett', 'Active', 4),
(11, 'Logan Rivera', 'Active', 4),
(12, 'Cameron Price', 'Injured', 4),
(13, 'Mason Phillips', 'Active', 5),
(14, 'Owen Richardson', 'Active', 5),
(15, 'Isaac Morgan', 'Active', 5),
(16, 'Elijah Sanders', 'Active', 6),
(17, 'Nathan Peterson', 'Injured', 6),
(18, 'Adrian Flores', 'Active', 6),
(19, 'Gabriel Ramirez', 'Active', 7),
(20, 'Connor Hughes', 'Active', 7),
(21, 'Julian Ward', 'Active', 7),
(22, 'Aaron Coleman', 'Active', 8),
(23, 'Brandon Russell', 'Injured', 8),
(24, 'Christian Bailey', 'Active', 8);

INSERT INTO Match (match_id, round, match_date, stadium_id) VALUES
(1, 1, '2026-11-01', 1),
(2, 1, '2026-11-02', 2),
(3, 1, '2026-11-03', 3),
(4, 1, '2026-11-04', 4),
(5, 2, '2026-11-08', 1),
(6, 2, '2026-11-09', 2),
(7, 3, '2026-11-15', 1);

INSERT INTO Plays (team_id, match_id, score) VALUES
(1, 1, 3),
(8, 1, 1),
(2, 2, 2),
(7, 2, 0),
(3, 3, 4),
(6, 3, 2),
(4, 4, 2),
(5, 4, 3),
(1, 5, 2),
(5, 5, 1),
(2, 6, 3),
(3, 6, 2),
(1, 7, 2),
(2, 7, 3);

INSERT INTO Predicts (fan_id, match_id, predicted_winner) VALUES
(1, 1, 1),
(2, 1, 8),
(3, 1, 1),
(4, 2, 2),
(5, 2, 7),
(6, 2, 2),
(7, 3, 3),
(8, 3, 6),
(9, 4, 5),
(10, 4, 4),
(1, 5, 1),
(2, 5, 5),
(3, 5, 1),
(4, 6, 2),
(5, 6, 3),
(6, 6, 2),
(7, 7, 1),
(8, 7, 2),
(9, 7, 2),
(10, 7, 1);
