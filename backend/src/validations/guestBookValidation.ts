import { z } from "zod";

export const listGuestsQuerySchema = z.object({
  query: z.object({
    status: z.enum(["all", "accepted", "pending", "cancelled"]).optional(),
  }),
});

export const inviteGuestSchema = z.object({
  body: z.object({
    name: z.string().trim().min(1, "Guest name is required").max(100),
    partySize: z.coerce.number().int().min(1, "Party size must be at least 1").max(50).default(1),
    email: z
      .string()
      .trim()
      .email("Please enter a valid email address")
      .toLowerCase()
      .optional()
      .or(z.literal("")),
  }),
});

export const updateGuestSchema = z.object({
  body: z
    .object({
      name: z.string().trim().min(1).max(100).optional(),
      partySize: z.coerce.number().int().min(1).max(50).optional(),
    })
    .refine((data) => data.name !== undefined || data.partySize !== undefined, {
      message: "Provide name or partySize to update",
    }),
});

export const createTableSchema = z.object({
  body: z.object({
    name: z.string().trim().min(1).max(60).optional(),
    seatCapacity: z.coerce.number().int().min(1).max(30).default(8),
    shape: z.enum(["round", "rectangular"]).default("round"),
  }),
});

export const batchCreateTablesSchema = z.object({
  body: z.object({
    count: z.coerce.number().int().min(1).max(30),
    seatCapacity: z.coerce.number().int().min(1).max(30).default(8),
    shape: z.enum(["round", "rectangular"]).default("round"),
  }),
});

export const updateTableSchema = z.object({
  body: z
    .object({
      name: z.string().trim().min(1).max(60).optional(),
      seatCapacity: z.coerce.number().int().min(1).max(30).optional(),
      shape: z.enum(["round", "rectangular"]).optional(),
    })
    .refine((data) => Object.keys(data).length > 0, {
      message: "At least one table field is required",
    }),
});

export const assignGuestToTableSchema = z.object({
  body: z.object({
    guestId: z.string().trim().min(1, "guestId is required"),
  }),
});
