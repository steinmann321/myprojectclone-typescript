import { contract, HEALTH_ERROR_MESSAGES } from "@myprojectclone-typescript/shared";
import { Controller } from "@nestjs/common";
import { TsRestHandler, tsRestHandler } from "@ts-rest/nest";
import { HTTP_STATUS } from "../constants/http";
// BYPASS-JUSTIFICATION: NestJS emitDecoratorMetadata requires a value import for constructor parameter DI token resolution; using import type causes runtime injection failures with no config-level fix.
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { HealthService } from "./health.service";

@Controller()
export class HealthController {
  constructor(private readonly healthService: HealthService) {}

  @TsRestHandler(contract.health.getHealth)
  getHealth() {
    return tsRestHandler(contract.health.getHealth, async () => {
      const health = await this.healthService.getHealth();
      if (!health) {
        return {
          status: HTTP_STATUS.INTERNAL_SERVER_ERROR,
          body: { ok: false as const, error: HEALTH_ERROR_MESSAGES.RECORD_NOT_FOUND },
        };
      }
      return { status: HTTP_STATUS.OK, body: { ok: true as const, data: health } };
    });
  }
}
