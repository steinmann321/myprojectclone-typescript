import type { User } from "@myprojectclone-typescript/shared";
import { UserRoleSchema } from "@myprojectclone-typescript/shared";
import { Injectable } from "@nestjs/common";
// BYPASS-JUSTIFICATION: NestJS emitDecoratorMetadata requires a value import for constructor parameter DI token resolution; using import type causes runtime injection failures with no config-level fix.
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { PrismaService } from "../prisma/prisma.service";

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async getUsers(): Promise<User[]> {
    const rows = await this.prisma.user.findMany({ orderBy: { createdAt: "asc" } });
    return rows.map(
      (r: { id: string; email: string; name: string; role: string; createdAt: Date }) => ({
        id: r.id,
        email: r.email,
        name: r.name,
        role: UserRoleSchema.parse(r.role),
        createdAt: r.createdAt.toISOString(),
      })
    );
  }
}
