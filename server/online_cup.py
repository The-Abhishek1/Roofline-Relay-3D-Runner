"""Roofline Relay's self-hosted Weekly Tour Cup service."""

import argparse
import base64
import binascii
import hashlib
import json
import re
import secrets
import sqlite3
import struct
import time
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

RULES = 1
WEEK_DAYS = 7
DAY_SECONDS = 86400
FINISH_CM = 81400
FOREST_FORK_CM = 22400
BODY_LIMIT = 50_000
FRAME = struct.Struct("<IIhHB")
BOARD_LIMIT = 8
TICKET_SECONDS = 1800
TOKEN_PATTERN = re.compile(r"[A-Za-z0-9_-]{43}")
CODE_PATTERN = re.compile(r"[A-F0-9]{8}")
NAME_PATTERN = re.compile(r"[A-Za-z0-9][A-Za-z0-9 _-]{0,17}")

SCHEMA = """
CREATE TABLE IF NOT EXISTS players (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    token_hash TEXT NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS tickets (
    id TEXT PRIMARY KEY,
    player INTEGER NOT NULL REFERENCES players(id),
    week INTEGER NOT NULL,
    challenge TEXT REFERENCES challenges(code),
    issued INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS finishes (
    ticket TEXT PRIMARY KEY REFERENCES tickets(id),
    player INTEGER NOT NULL REFERENCES players(id),
    week INTEGER NOT NULL,
    score INTEGER NOT NULL,
    elapsed INTEGER NOT NULL,
    trail INTEGER NOT NULL,
    challenge TEXT REFERENCES challenges(code)
);
CREATE INDEX IF NOT EXISTS finish_week ON finishes(week, score DESC, elapsed);
CREATE INDEX IF NOT EXISTS finish_challenge ON finishes(challenge, score DESC, elapsed);
CREATE TABLE IF NOT EXISTS challenges (
    code TEXT PRIMARY KEY,
    target TEXT NOT NULL UNIQUE REFERENCES finishes(ticket),
    week INTEGER NOT NULL
);
"""


class Rejection(Exception):
    def __init__(self, status, message):
        super().__init__(message)
        self.status = status


def week_for(now):
    day = int(now) // DAY_SECONDS
    return day - (day + 3) % WEEK_DAYS


def digest(token):
    return hashlib.sha256(token.encode("ascii")).hexdigest()


def validate_finish(data):
    score, elapsed, trail = (data.get(key) for key in ("score", "time_ms", "trail"))
    if type(score) is not int or not 1928 <= score <= 39000:
        raise Rejection(400, "Invalid finish score.")
    if type(elapsed) is not int or not 31_000 <= elapsed <= 80_000:
        raise Rejection(400, "Invalid lap time.")
    if type(trail) is not int or trail not in (1, 2):
        raise Rejection(400, "Invalid forest trail.")
    proof = data.get("proof")
    if not isinstance(proof, str) or len(proof) > 43000:
        raise Rejection(400, "Missing lap recording.")
    try:
        recording = base64.b64decode(proof, validate=True)
    except (binascii.Error, ValueError):
        raise Rejection(400, "Invalid lap recording.") from None
    if len(recording) % FRAME.size or not FRAME.size * 350 <= len(recording) <= FRAME.size * 1601:
        raise Rejection(400, "Incomplete lap recording.")
    frames = list(FRAME.iter_unpack(recording))
    if frames[0][:2] != (0, 0) or frames[-1][:2] != (elapsed, FINISH_CM):
        raise Rejection(400, "The recording does not cover the full lap.")
    before_t, before_d, before_x = frames[0][:3]
    for stamp, distance, x, height, stance in frames[1:]:
        dt = stamp - before_t
        step = distance - before_d
        if not 1 <= dt <= 105 or step < 0 or step > dt * 2.6 + 3:
            raise Rejection(400, "Lap recording has invalid movement.")
        if abs(x) > 2360 or abs(x - before_x) > dt * 15.8 + 25 or height > 1750 or stance > 1:
            raise Rejection(400, "Lap recording has invalid runner positions.")
        if before_d < FOREST_FORK_CM <= distance:
            blend = (FOREST_FORK_CM - before_d) / step
            crossing_x = before_x + (x - before_x) * blend
            if (trail == 1 and crossing_x > 1430) or (trail == 2 and crossing_x < 920):
                raise Rejection(400, "Lap recording does not match the chosen trail.")
        before_t, before_d, before_x = stamp, distance, x
    return score, elapsed, trail


class CupDatabase:
    def __init__(self, path, clock=time.time):
        self.path = path
        self.clock = clock
        with self.connection() as db:
            db.execute("PRAGMA journal_mode = WAL")
            db.executescript(SCHEMA)

    @contextmanager
    def connection(self):
        db = sqlite3.connect(self.path, timeout=8)
        db.row_factory = sqlite3.Row
        db.execute("PRAGMA foreign_keys = ON")
        try:
            with db:
                yield db
        finally:
            db.close()

    def dispatch(self, method, path, authorization, data):
        now = int(self.clock())
        week = week_for(now)
        if method == "GET" and path == "/healthz":
            return {"status": "ok"}
        with self.connection() as db:
            if method == "POST":
                db.execute("BEGIN IMMEDIATE")
            if method == "POST" and path == "/v1/session":
                return self.register(db, data)
            player = self.identity(db, authorization)
            if method == "GET" and path == "/v1/board":
                return {"week": week, "entries": self.board(db, week)}
            if method == "POST" and path == "/v1/tickets":
                if data.get("rules") != RULES:
                    raise Rejection(409, "This Cup requires a compatible game version.")
                return self.ticket(db, player, week, now, data.get("code", ""))
            if method == "POST" and path == "/v1/finish":
                return self.finish(db, player, week, now, data)
            if method == "POST" and path == "/v1/challenges":
                return self.invite(db, player, week, data.get("finish"))
            if method == "GET" and path.startswith("/v1/challenges/"):
                return self.challenge(db, week, path.rsplit("/", 1)[-1])
            raise Rejection(404, "Unknown Cup action.")

    @staticmethod
    def register(db, data):
        name = data.get("name") or "Runner-" + secrets.token_hex(2).upper()
        if not isinstance(name, str) or not NAME_PATTERN.fullmatch(name):
            raise Rejection(400, "Use 1–18 letters, digits, spaces, underscores or hyphens.")
        token = secrets.token_urlsafe(32)
        db.execute("INSERT INTO players(name, token_hash) VALUES (?, ?)", (name, digest(token)))
        return {"name": name, "token": token}

    @staticmethod
    def identity(db, authorization):
        scheme, _, token = authorization.partition(" ")
        if scheme != "Bearer" or not TOKEN_PATTERN.fullmatch(token):
            raise Rejection(401, "Connect to the Cup server again.")
        player = db.execute("SELECT id, name FROM players WHERE token_hash = ?", (digest(token),)).fetchone()
        if player is None:
            raise Rejection(401, "This Cup profile is unavailable.")
        return player["id"]

    @staticmethod
    def board(db, week, code=None):
        condition = "f.week = ?" if code is None else "(f.challenge = ? OR f.ticket = (SELECT target FROM challenges WHERE code = ?))"
        params = (week, BOARD_LIMIT) if code is None else (code, code, BOARD_LIMIT)
        return [dict(row) for row in db.execute(f"""
            SELECT name, score, elapsed AS time_ms FROM (
                SELECT p.name, f.score, f.elapsed, f.ticket,
                       ROW_NUMBER() OVER (PARTITION BY f.player ORDER BY f.score DESC, f.elapsed, f.ticket) place
                FROM finishes f JOIN players p ON f.player = p.id WHERE {condition}
            )
            WHERE place = 1 ORDER BY score DESC, elapsed, ticket LIMIT ?
        """, params)]

    def challenge(self, db, week, code):
        if not isinstance(code, str) or not CODE_PATTERN.fullmatch(code):
            raise Rejection(400, "Enter the eight-character invite code.")
        target = db.execute("""
            SELECT p.name, f.score, f.elapsed AS time_ms FROM challenges c
            JOIN finishes f ON f.ticket = c.target JOIN players p ON p.id = f.player
            WHERE c.code = ? AND c.week = ?
        """, (code, week)).fetchone()
        if target is None:
            raise Rejection(404, "This challenge was not found for the current week.")
        return {"code": code, "target": dict(target), "entries": self.board(db, week, code)}

    def ticket(self, db, player, week, now, code):
        if code != "":
            self.challenge(db, week, code)
        db.execute("DELETE FROM tickets WHERE issued < ? AND id NOT IN (SELECT ticket FROM finishes)", (now - TICKET_SECONDS,))
        ticket = secrets.token_urlsafe(24)
        db.execute("INSERT INTO tickets VALUES (?, ?, ?, ?, ?)", (ticket, player, week, code or None, now))
        return {"ticket": ticket, "week": week, "code": code}

    def finish(self, db, player, current_week, now, data):
        ticket = data.get("ticket")
        if not isinstance(ticket, str) or len(ticket) != 32:
            raise Rejection(400, "Invalid race ticket.")
        entry = db.execute("SELECT * FROM tickets WHERE id = ? AND player = ?", (ticket, player)).fetchone()
        if entry is None:
            raise Rejection(404, "Race ticket expired or belongs to another player.")
        existing = db.execute("SELECT * FROM finishes WHERE ticket = ?", (ticket,)).fetchone()
        if existing is not None:
            return self.finish_reply(db, existing)
        if entry["week"] != current_week or not 0 <= now - entry["issued"] <= TICKET_SECONDS:
            raise Rejection(409, "The race ticket has expired.")
        score, elapsed, trail = validate_finish(data)
        if (now - entry["issued"] + 2) * 1000 < elapsed:
            raise Rejection(400, "The lap ended sooner than its recorded time.")
        db.execute("INSERT INTO finishes VALUES (?, ?, ?, ?, ?, ?, ?)",
                   (ticket, player, entry["week"], score, elapsed, trail, entry["challenge"]))
        saved = db.execute("SELECT * FROM finishes WHERE ticket = ?", (ticket,)).fetchone()
        return self.finish_reply(db, saved)

    def finish_reply(self, db, saved):
        reply = {"finish": saved["ticket"], "entries": self.board(db, saved["week"])}
        if saved["challenge"] is not None:
            challenge = self.challenge(db, saved["week"], saved["challenge"])
            target = challenge["target"]
            order = (-saved["score"], saved["elapsed"])
            target_order = (-target["score"], target["time_ms"])
            reply["outcome"] = "Challenge won" if order < target_order else (
                "Challenge tied" if order == target_order else "Friend still leads"
            )
            reply["entries"] = challenge["entries"]
        return reply

    @staticmethod
    def invite(db, player, week, target):
        if not isinstance(target, str) or len(target) != 32:
            raise Rejection(400, "Finish and post a Cup race before inviting a friend.")
        finish = db.execute("SELECT ticket FROM finishes WHERE ticket = ? AND player = ? AND week = ?",
                            (target, player, week)).fetchone()
        if finish is None:
            raise Rejection(404, "A current finish from this profile is required.")
        existing = db.execute("SELECT code FROM challenges WHERE target = ?", (target,)).fetchone()
        if existing is not None:
            return {"code": existing["code"]}
        while True:
            code = secrets.token_hex(4).upper()
            if db.execute("SELECT 1 FROM challenges WHERE code = ?", (code,)).fetchone() is None:
                break
        db.execute("INSERT INTO challenges VALUES (?, ?, ?)", (code, target, week))
        return {"code": code}


class CupHandler(BaseHTTPRequestHandler):
    def setup(self):
        super().setup()
        self.connection.settimeout(12)

    def do_GET(self):
        self.handle_request("GET")

    def do_POST(self):
        self.handle_request("POST")

    def handle_request(self, method):
        try:
            data = {}
            if method == "POST":
                length = int(self.headers.get("Content-Length", "0"))
                if not 1 <= length <= BODY_LIMIT:
                    raise Rejection(413, "Invalid request size.")
                data = json.loads(self.rfile.read(length))
                if not isinstance(data, dict):
                    raise Rejection(400, "Expected a JSON object.")
            result = self.server.cup.dispatch(method, self.path, self.headers.get("Authorization", ""), data)
            self.send_json(200, result)
        except Rejection as error:
            self.send_json(error.status, {"error": str(error)})
        except (ValueError, RecursionError):
            self.send_json(400, {"error": "Invalid JSON request."})
        except sqlite3.Error as error:
            self.log_error("Database failure: %s", error)
            self.send_json(503, {"error": "Cup server is busy. Try again."})

    def send_json(self, status, value):
        body = json.dumps(value, separators=(",", ":")).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8787)
    parser.add_argument("--database", type=Path, default=Path("online_cup.sqlite3"))
    args = parser.parse_args()
    cup = CupDatabase(args.database)
    with ThreadingHTTPServer((args.host, args.port), CupHandler) as server:
        server.cup = cup
        print(f"Weekly Tour Cup listening on {args.host}:{args.port}", flush=True)
        server.serve_forever()


if __name__ == "__main__":
    main()
