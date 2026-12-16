import { createSignedUploadParams, SignedUploadParams } from "../config/cloudinary";
import { IUser } from "../models/User";
import { AppError } from "../utils/appError";
import { findOwnedEvent } from "../utils/eventOwnership";

export type UploadPurpose = "avatar" | "event_photo" | "invitation_snapshot";

export const generateUploadSignature = async (
  user: IUser,
  purpose: UploadPurpose,
  eventId?: string
): Promise<SignedUploadParams> => {
  if (purpose === "avatar") {
    return createSignedUploadParams(`mehfil/avatars/${String(user._id)}`);
  }

  if (user.role !== "host") {
    throw new AppError(403, "Only hosts can upload event media");
  }

  if (!eventId) {
    throw new AppError(400, "eventId is required");
  }

  await findOwnedEvent(eventId, String(user._id));

  const folder =
    purpose === "event_photo"
      ? `mehfil/events/${eventId}/gallery`
      : `mehfil/events/${eventId}/invitation`;

  return createSignedUploadParams(folder);
};
