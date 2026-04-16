import { prisma } from "./db";

export async function runSeed(): Promise<void> {
  await prisma.healthMessage.upsert({
    where: { id: 1 },
    update: {},
    create: {
      id: 1,
      status: "ok",
      message: "myproject is running. This message was inserted by the database fixture.",
      version: "1.0.0",
    },
  });
  await prisma.user.upsert({
    where: { email: "alice@example.com" },
    update: {},
    create: { email: "alice@example.com", name: "Alice", role: "admin" },
  });
  await prisma.user.upsert({
    where: { email: "bob@example.com" },
    update: {},
    create: { email: "bob@example.com", name: "Bob", role: "member" },
  });
  console.log("Seed complete.");
}
