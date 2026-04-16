import { db } from "./db";

// Seed runs on every startup. INSERT OR IGNORE keeps it idempotent.

export function runSeed(): void {
  // Health message — the text the frontend health page will display
  db.run(`
    INSERT OR IGNORE INTO health_messages (id, status, message, version)
    VALUES (1, 'ok', 'myproject is running. This message was inserted by the database fixture and served end-to-end through the Bun backend to this page.', '0.0.1')
  `);

  // Example users
  const insertUser = db.prepare(`
    INSERT OR IGNORE INTO users (id, email, name, role, created_at)
    VALUES ($id, $email, $name, $role, $created_at)
  `);

  insertUser.run({
    $id: "usr_1",
    $email: "alice@example.com",
    $name: "Alice",
    $role: "admin",
    $created_at: "2024-01-01T00:00:00.000Z",
  });
  insertUser.run({
    $id: "usr_2",
    $email: "bob@example.com",
    $name: "Bob",
    $role: "member",
    $created_at: "2024-03-15T00:00:00.000Z",
  });

  console.log("Seed complete.");
}
