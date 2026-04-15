import { Database } from "bun:sqlite";
import { env } from "./env";
import { mkdirSync } from "node:fs";
import { dirname } from "node:path";

// Ensure the data directory exists
mkdirSync(dirname(env.BACKEND_DB_PATH), { recursive: true });

// Single shared DB instance for the process.
// bun:sqlite is synchronous and thread-safe for single-process use.
export const db = new Database(env.BACKEND_DB_PATH, { create: true });

// Enable WAL mode for better concurrent read performance
db.exec("PRAGMA journal_mode = WAL;");

// Schema — idempotent (safe to run on every startup)
db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id         TEXT PRIMARY KEY,
    email      TEXT NOT NULL UNIQUE,
    name       TEXT NOT NULL,
    role       TEXT NOT NULL CHECK(role IN ('admin', 'member', 'viewer')),
    created_at TEXT NOT NULL
  );

  CREATE TABLE IF NOT EXISTS health_messages (
    id         INTEGER PRIMARY KEY,
    status     TEXT NOT NULL CHECK(status IN ('ok', 'degraded', 'down')),
    message    TEXT NOT NULL,
    version    TEXT NOT NULL
  );
`);
