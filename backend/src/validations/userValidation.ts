import { z } from "zod";

export const updateProfileSchema = z.object({
  body: z
    .object({
      name: z.string().trim().min(2, "Name must be at least 2 characters").optional(),
      email: z.string().trim().email("Please enter a valid email address").toLowerCase().optional(),
      phone: z.string().trim().max(30).optional(),
      dateOfBirth: z.string().trim().max(30).optional(),
      gender: z.string().trim().min(1).max(30).optional(),
    })
    .refine((data) => Object.keys(data).length > 0, {
      message: "At least one profile field is required",
    }),
});

export const updateAvatarSchema = z.object({
  body: z.object({
    url: z.string().trim().url("Valid Cloudinary image URL is required"),
    publicId: z.string().trim().min(1, "Cloudinary publicId is required"),
  }),
});

export const changePasswordSchema = z.object({
  body: z.object({
    currentPassword: z.string().min(1, "Current password is required"),
    newPassword: z.string().min(6, "New password must be at least 6 characters"),
  }),
});

export const updateNotificationsSchema = z.object({
  body: z
    .object({
      eventReminders: z.boolean().optional(),
      invitationUpdates: z.boolean().optional(),
      guestRsvps: z.boolean().optional(),
      announcements: z.boolean().optional(),
    })
    .refine((data) => Object.keys(data).length > 0, {
      message: "At least one notification preference is required",
    }),
});
