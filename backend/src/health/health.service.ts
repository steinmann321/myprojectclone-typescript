import type { HealthStatus } from "@myproject/shared";
// type-coverage:ignore-next-line
import { HealthStatusSchema } from "@myproject/shared";
import { Injectable } from "@nestjs/common";
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { PrismaService } from "../prisma/prisma.service";

@Injectable()
export class HealthService {
  constructor(private readonly prisma: PrismaService) {}

  async getHealth(): Promise<HealthStatus | null> {
    const row = await this.prisma.healthMessage.findFirst({ where: { id: 1 } });
    if (!row) {
      return null;
    }
    return {
      // type-coverage:ignore-next-line
      status: HealthStatusSchema.shape.status.parse(row.status),
      message: row.message,
      version: row.version,
      timestamp: new Date().toISOString(),
    };
  }
}
