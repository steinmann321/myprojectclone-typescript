import type { ApiResult, User } from "@myproject/shared";
import { Controller, Get } from "@nestjs/common";
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { UsersService } from "./users.service";

@Controller()
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get("users")
  async getUsers(): Promise<ApiResult<User[]>> {
    const users = await this.usersService.getUsers();
    return { ok: true, data: users };
  }
}
