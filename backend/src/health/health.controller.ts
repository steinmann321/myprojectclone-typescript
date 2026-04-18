import type { ApiResult, HealthStatus } from "@myproject/shared";
import { Controller, Get, HttpException } from "@nestjs/common";
import { HTTP_STATUS } from "../constants/http";
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { HealthService } from "./health.service";

@Controller()
export class HealthController {
  constructor(private readonly healthService: HealthService) {}

  @Get("health")
  async getHealth(): Promise<ApiResult<HealthStatus>> {
    const health = await this.healthService.getHealth();
    if (!health) {
      throw new HttpException(
        { ok: false, error: "Health record not found" } satisfies ApiResult<never>,
        HTTP_STATUS.INTERNAL_SERVER_ERROR
      );
    }
    return { ok: true, data: health };
  }
}
