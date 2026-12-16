import { z } from "zod";

const activityItemSchema = z.object({
  activity: z.string().trim().min(1, "Activity name is required").max(120),
  time: z.string().trim().min(1, "Activity time is required").max(40),
});

const photoInputSchema = z.object({
  url: z.string().trim().url("Valid photo URL is required"),
  publicId: z.string().trim().min(1, "Photo publicId is required"),
});

export const createEventSchema = z.object({
  body: z.object({
    title: z.string().trim().min(1, "Event title / function type is required").max(100),
    hostName: z.string().trim().min(1).max(100).optional(),
    email: z.string().trim().email("Invalid contact email").toLowerCase().optional().or(z.literal("")),
    phone: z.string().trim().max(30).optional().default(""),
    eventDate: z.coerce.date({ invalid_type_error: "Valid eventDate is required" }),
    timings: z.string().trim().min(1).max(80).optional(),
    venue: z.string().trim().max(200).optional(),
    latitude: z.number().min(-90).max(90).optional(),
    longitude: z.number().min(-180).max(180).optional(),
    totalGuests: z.coerce.number().int().min(0).max(5000).default(0),
    guestsPerTable: z.coerce.number().int().min(1).max(30).default(8),
    activities: z.array(activityItemSchema).max(30).optional(),
  }),
});

export const updateEventSchema = z.object({
  body: z
    .object({
      title: z.string().trim().min(1).max(100).optional(),
      hostName: z.string().trim().min(1).max(100).optional(),
      email: z.string().trim().email().toLowerCase().optional().or(z.literal("")),
      phone: z.string().trim().max(30).optional(),
      eventDate: z.coerce.date().optional(),
      timings: z.string().trim().min(1).max(80).optional(),
      venue: z.string().trim().min(1).max(200).optional(),
      latitude: z.number().min(-90).max(90).nullable().optional(),
      longitude: z.number().min(-180).max(180).nullable().optional(),
      totalGuests: z.coerce.number().int().min(0).max(5000).optional(),
      guestsPerTable: z.coerce.number().int().min(1).max(30).optional(),
      tablesCount: z.coerce.number().int().min(0).max(200).optional(),
    })
    .refine((data) => Object.keys(data).length > 0, {
      message: "At least one event field is required",
    }),
});

export const addActivitySchema = z.object({
  body: activityItemSchema,
});

export const updateActivitySchema = z.object({
  body: z
    .object({
      activity: z.string().trim().min(1).max(120).optional(),
      time: z.string().trim().min(1).max(40).optional(),
    })
    .refine((data) => data.activity !== undefined || data.time !== undefined, {
      message: "Provide activity or time to update",
    }),
});

export const replaceActivitiesSchema = z.object({
  body: z.object({
    activities: z.array(activityItemSchema).max(30),
  }),
});

export const saveInvitationDesignSchema = z.object({
  body: z.object({
    templateName: z.string().trim().min(1, "Template name is required").max(80),
    bgColor: z.string().trim().min(4).max(20),
    textColor: z.string().trim().min(4).max(20),
    fontFamily: z.string().trim().min(1).max(60),
    intro: z.string().trim().max(200).default(""),
    name1: z.string().trim().max(120).default(""),
    name2: z.string().trim().max(120).default(""),
    dateTime: z.string().trim().max(120).default(""),
    venue: z.string().trim().max(200).default(""),
    showDetails: z.boolean().default(true),
    cardSnapshot: photoInputSchema.optional(),
  }),
});

export const addPhotosSchema = z.object({
  body: z.object({
    photos: z
      .array(photoInputSchema)
      .min(1, "At least one photo is required")
      .max(15, "You can attach at most 15 photos per request"),
  }),
});
