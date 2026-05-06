import { Module } from "@nestjs/common";
import { TsRestModule } from "@ts-rest/nest";
import { HealthModule } from "./health/health.module";
import { PrismaModule } from "./prisma/prisma.module";
import { SeedModule } from "./seed/seed.module";
import { UsersModule } from "./users/users.module";

@Module({
  imports: [
    TsRestModule.register({
      isGlobal: true,
      validateRequestBody: true,
      validateRequestQuery: true,
      validateResponses: true,
    }),
    PrismaModule,
    SeedModule,
    HealthModule,
    UsersModule,
  ],
})
export class AppModule {}
