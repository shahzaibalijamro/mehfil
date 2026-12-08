import { z } from "zod";

export const updateRsvpSchema = z.object({
  body: z.object({
    rsvpStatus: z.enum(["going", "declined", "pending"]).optional(),
    status: z.enum(["accepted", "cancelled", "pending"]).optional(),
  }).refine((data) => data.rsvpStatus !== undefined || data.status !== undefined, {
    message: "rsvpStatus ('going' | 'declined' | 'pending') is required",
  }),
});
