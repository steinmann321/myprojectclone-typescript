import type { OnApplicationBootstrap } from "@nestjs/common";
import { Injectable } from "@nestjs/common";
// BYPASS-JUSTIFICATION: NestJS emitDecoratorMetadata requires a value import for constructor parameter DI token resolution; using import type causes runtime injection failures with no config-level fix.
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { PrismaService } from "../prisma/prisma.service";

@Injectable()
export class SeedService implements OnApplicationBootstrap {
  constructor(private readonly prisma: PrismaService) {}

  async onApplicationBootstrap(): Promise<void> {
    await this.runSeed();
  }

  async runSeed(): Promise<void> {
    await this.prisma.healthMessage.upsert({
      where: { id: 1 },
      update: {},
      create: {
        id: 1,
        status: "ok",
        message:
          "myprojectclone-typescript is running. This message was inserted by the database fixture.",
        version: "1.0.0",
      },
    });
    await this.prisma.user.upsert({
      where: { email: "alice@example.com" },
      update: {},
      create: { email: "alice@example.com", name: "Alice", role: "admin" },
    });
    await this.prisma.user.upsert({
      where: { email: "bob@example.com" },
      update: {},
      create: { email: "bob@example.com", name: "Bob", role: "member" },
    });
  }
}
