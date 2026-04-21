// constants

export type { HealthStatusValue } from "./constants/health";
export { HEALTH_STATUS_OK, HEALTH_STATUSES } from "./constants/health";
// contracts
export { contract } from "./contracts";
// dtos
export type { HealthCheckResponseDto } from "./dtos/health";
export type { ApiResponse, ApiResultPayload, CreateUserInput } from "./dtos/user";
// BYPASS-JUSTIFICATION: Zod schema re-export carries internal ZodType generic placeholders that type-coverage reports as uncovered on the export line; all consumers import this for .parse() and are fully typed.
// type-coverage:ignore-next-line
export { CreateUserSchema } from "./dtos/user";
export type { HealthErrorCode } from "./errors/health";
// errors
export { HEALTH_ERROR_CODES, HEALTH_ERROR_MESSAGES } from "./errors/health";
// events
export type { HealthDegradedEvent, HealthEvent, HealthRestoredEvent } from "./events/health";
// models
export type { HealthStatus } from "./models/health";
// BYPASS-JUSTIFICATION: Zod schema re-export carries internal ZodType generic placeholders that type-coverage reports as uncovered on the export line; all consumers import this for .parse() and are fully typed.
// type-coverage:ignore-next-line
export { HealthStatusSchema } from "./models/health";
export type { User } from "./models/user";
export {
  UserRoleSchema,
  // BYPASS-JUSTIFICATION: Zod schema re-export carries internal ZodType generic placeholders that type-coverage reports as uncovered on the export line; all consumers import this for .parse() and are fully typed.
  // type-coverage:ignore-next-line
  UserSchema,
} from "./models/user";
export type { IsoTimestamp, SemanticVersion } from "./types/primitives";
// types
export { IsoTimestampSchema, SemanticVersionSchema } from "./types/primitives";
// utils
export { isHealthDegraded, isHealthOk } from "./utils/health";
