import { contract } from "@myproject/shared";
import { initClient } from "@ts-rest/core";
import { env } from "@/lib/env";

export const apiClient = initClient(contract, {
  baseUrl: `${env.BACKEND_URL}/api`,
  baseHeaders: {},
  validateResponse: true,
});
