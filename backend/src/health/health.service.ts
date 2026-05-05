import type { HealthStatus } from "@myprojectclone-typescript/shared";
// BYPASS-JUSTIFICATION: Zod schema runtime bindings (HealthStatusSchema etc.) are needed for .parse() calls; type-coverage reports the runtime import line as uncovered because the inferred generic types are internal ZodType placeholders.
// type-coverage:ignore-next-line
import { HealthStatusSchema, IsoTimestampSchema, SemanticVersionSchema } from "@myprojectclone-typescript/shared";
import { Injectable } from "@nestjs/common";
// BYPASS-JUSTIFICATION: NestJS emitDecoratorMetadata requires a value import for constructor parameter DI token resolution; using import type causes runtime injection failures with no config-level fix.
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
      // BYPASS-JUSTIFICATION: HealthStatusSchema.shape.status is a ZodEnum whose internal type parameter is reported as uncovered by type-coverage; the validated output is fully constrained by the enum definition.
      // type-coverage:ignore-next-line
      status: HealthStatusSchema.shape.status.parse(row.status),
      message: row.message,
      version: SemanticVersionSchema.parse(row.version),
      timestamp: IsoTimestampSchema.parse(new Date().toISOString()),
    };
  }
}
