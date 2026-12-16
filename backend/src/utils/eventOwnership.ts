import mongoose from "mongoose";
import { Event, IEvent } from "../models/Event";
import { AppError } from "./appError";

export const ensureValidObjectId = (id: string, label = "ID"): void => {
  if (!mongoose.Types.ObjectId.isValid(id)) {
    throw new AppError(400, `Invalid ${label}`);
  }
};

export const findOwnedEvent = async (
  eventId: string,
  hostId: string
): Promise<IEvent> => {
  ensureValidObjectId(eventId, "event ID");

  const event = await Event.findById(eventId);
  if (!event) {
    throw new AppError(404, "Event not found");
  }

  if (String(event.hostId) !== hostId) {
    throw new AppError(403, "You do not have access to this event");
  }

  return event;
};
