import { Module } from "@nestjs/common";
import { HealthModule } from "./health/health.module";
import { PrismaModule } from "./prisma/prisma.module";
import { SeedModule } from "./seed/seed.module";
import { UsersModule } from "./users/users.module";

@Module({
  imports: [PrismaModule, SeedModule, HealthModule, UsersModule],
})
export class AppModule {}
