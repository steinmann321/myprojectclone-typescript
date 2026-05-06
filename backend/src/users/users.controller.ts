import { contract } from "@myprojectclone-typescript/shared";
import { Controller } from "@nestjs/common";
import { TsRestHandler, tsRestHandler } from "@ts-rest/nest";
import { HTTP_STATUS } from "../constants/http";
// BYPASS-JUSTIFICATION: NestJS emitDecoratorMetadata requires a value import for constructor parameter DI token resolution; using import type causes runtime injection failures with no config-level fix.
// biome-ignore lint/style/useImportType: DI token — value import required for emitDecoratorMetadata
import { UsersService } from "./users.service";

@Controller()
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @TsRestHandler(contract.users.getUsers)
  getUsers() {
    return tsRestHandler(contract.users.getUsers, async () => {
      const users = await this.usersService.getUsers();
      return { status: HTTP_STATUS.OK, body: { ok: true as const, data: users } };
    });
  }
}
