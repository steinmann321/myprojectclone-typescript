import type { Type } from "@nestjs/common";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { FastifyAdapter } from "@nestjs/platform-fastify";
import { Test } from "@nestjs/testing";
import { TsRestModule } from "@ts-rest/nest";
import { PrismaModule } from "./prisma/prisma.module";
import { PrismaService } from "./prisma/prisma.service";

/**
 * Boots a NestFastifyApplication with PrismaService overridden by `prismaValue`.
 * Always registers TsRestModule globally and includes PrismaModule.
 */
export async function createNestTestApp(
  featureModule: Type<unknown>,
  prismaValue: unknown
): Promise<NestFastifyApplication> {
  const module = await Test.createTestingModule({
    imports: [
      TsRestModule.register({
        isGlobal: true,
        validateRequestBody: true,
        validateRequestQuery: true,
        validateResponses: true,
      }),
      PrismaModule,
      featureModule,
    ],
  })
    .overrideProvider(PrismaService)
    .useValue(prismaValue)
    .compile();

  const app = module.createNestApplication<NestFastifyApplication>(new FastifyAdapter());
  app.setGlobalPrefix("api");
  await app.init();
  await app.getHttpAdapter().getInstance().ready();
  return app;
}
