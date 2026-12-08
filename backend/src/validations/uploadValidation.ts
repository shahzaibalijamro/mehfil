import { z } from "zod";

export const uploadSignatureSchema = z.object({
  body: z
    .object({
      purpose: z.enum(["avatar", "event_photo", "invitation_snapshot"]),
      eventId: z.string().trim().optional(),
    })
    .refine(
      (data) =>
        data.purpose === "avatar" ||
        (data.eventId !== undefined && data.eventId.length > 0),
      {
        message: "eventId is required for event_photo and invitation_snapshot",
        path: ["eventId"],
      }
    ),
});
