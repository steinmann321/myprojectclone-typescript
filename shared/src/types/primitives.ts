import { z } from "zod";

export const IsoTimestampSchema = z.string().brand("ISOTimestamp");
export type IsoTimestamp = z.infer<typeof IsoTimestampSchema>;

export const SemanticVersionSchema = z.string().brand("SemanticVersion");
export type SemanticVersion = z.infer<typeof SemanticVersionSchema>;
