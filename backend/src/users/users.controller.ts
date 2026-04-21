import type { ApiResultPayload, User } from "@myproject/shared";
import { Controller, Get } from "@nestjs/common";
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { UsersService } from "./users.service";

@Controller("v1")
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get("users")
  async getUsers(): Promise<ApiResultPayload<User[]>> {
    const users = await this.usersService.getUsers();
    return { ok: true, data: users };
  }
}
