import mongoose, { Types } from "mongoose";
import { Event, IEvent, IInvitationDesign } from "../models/Event";
import { EventGuest } from "../models/EventGuest";
import { SeatingTable } from "../models/SeatingTable";
import { IUser } from "../models/User";
import { AppError } from "../utils/appError";
import { ensureValidObjectId, findOwnedEvent } from "../utils/eventOwnership";
import {
  MAX_EVENT_PHOTOS,
  destroyCloudinaryAsset,
  isValidCloudinaryUrl,
} from "../config/cloudinary";

const EVENT_PALETTES = [
  {
    badgeBackgroundColor: "#EDE4F7",
    badgeTextColor: "#561A83",
    guestBannerColor: "#EBD9FA",
  },
  {
    badgeBackgroundColor: "#FBEFD6",
    badgeTextColor: "#561A83",
    guestBannerColor: "#FAEBBE",
  },
  {
    badgeBackgroundColor: "#E0F4E8",
    badgeTextColor: "#386641",
    guestBannerColor: "#DDF3E6",
  },
] as const;

const defaultActivitiesFor = (
  functionType: string
): Array<{ activity: string; time: string }> => {
  switch (functionType.trim()) {
    case "Wedding":
      return [
        { activity: "Guest Arrival & Welcome", time: "7:00 PM" },
        { activity: "Nikah / Ceremony & Dinner", time: "8:30 PM" },
      ];
    case "Birthday":
      return [
        { activity: "Welcome & Games", time: "6:00 PM" },
        { activity: "Cake Cutting & Dinner", time: "8:00 PM" },
      ];
    default:
      return [
        { activity: `${functionType.trim()} Opening Reception`, time: "7:00 PM" },
        { activity: "Main Program & Dinner", time: "8:30 PM" },
      ];
  }
};

const formatShortDate = (date: Date): string => {
  const months = [
    "Jan", "Feb", "Mar", "Apr", "May", "Jun",
    "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
  ];
  const day = String(date.getUTCDate()).padStart(2, "0");
  const month = months[date.getUTCMonth()] || "Jan";
  const year = date.getUTCFullYear();
  return `${day} ${month} ${year}`;
};

export interface CreateEventInput {
  title: string;
  hostName?: string;
  email?: string;
  phone?: string;
  eventDate: Date;
  timings?: string;
  venue?: string;
  latitude?: number;
  longitude?: number;
  totalGuests: number;
  guestsPerTable: number;
  activities?: Array<{ activity: string; time: string }>;
}

export const listHostEvents = async (hostId: string) => {
  const events = await Event.find({ hostId }).sort({ eventDate: 1 }).lean();

  if (events.length === 0) {
    return [];
  }

  const eventIds = events.map((e) => e._id);
  const stats = await EventGuest.aggregate([
    { $match: { eventId: { $in: eventIds } } },
    {
      $group: {
        _id: { eventId: "$eventId", status: "$status" },
        count: { $sum: 1 },
      },
    },
  ]);

  const statsMap = new Map<
    string,
    { accepted: number; pending: number; cancelled: number }
  >();
  for (const row of stats) {
    const key = String(row._id.eventId);
    const current = statsMap.get(key) || {
      accepted: 0,
      pending: 0,
      cancelled: 0,
    };
    const status = row._id.status as "accepted" | "pending" | "cancelled";
    current[status] = row.count;
    statsMap.set(key, current);
  }

  return events.map((event) => ({
    ...event,
    guestStats: statsMap.get(String(event._id)) || {
      accepted: 0,
      pending: 0,
      cancelled: 0,
    },
  }));
};

export const createEvent = async (
  host: IUser,
  input: CreateEventInput
): Promise<IEvent> => {
  const existingCount = await Event.countDocuments({ hostId: host._id });
  const palette = EVENT_PALETTES[existingCount % EVENT_PALETTES.length];

  const safeGuests = Math.max(0, input.totalGuests);
  const safePerTable = Math.max(1, input.guestsPerTable || 8);
  const tablesCount = safeGuests > 0 ? Math.ceil(safeGuests / safePerTable) : 0;

  const cleanHostName = input.hostName?.trim() || host.name || "Mehfil Host";
  const timings = input.timings?.trim() || "7:00 PM – 11:30 PM";
  const venue = input.venue?.trim() || "Grand Celebration Hall";

  const event = await Event.create({
    hostId: host._id,
    title: input.title,
    hostName: cleanHostName,
    email: input.email || host.email,
    phone: input.phone ?? host.phone ?? "",
    eventDate: input.eventDate,
    timings,
    venue,
    latitude: input.latitude,
    longitude: input.longitude,
    totalGuests: safeGuests,
    guestsPerTable: safePerTable,
    tablesCount,
    badgeBackgroundColor: palette.badgeBackgroundColor,
    badgeTextColor: palette.badgeTextColor,
    guestBannerColor: palette.guestBannerColor,
    activities:
      input.activities && input.activities.length > 0
        ? input.activities
        : defaultActivitiesFor(input.title),
    invitationDesign: {
      templateName: "Classic Event Card",
      bgColor: "#FBF6EE",
      textColor: "#2D0F4E",
      fontFamily: "Great Vibes",
      intro: `${cleanHostName} invites you to celebrate`,
      name1: input.title,
      name2: "",
      dateTime: `${formatShortDate(input.eventDate)} · ${timings}`,
      venue,
      showDetails: true,
    },
  });

  if (tablesCount > 0) {
    const seedCount = Math.min(tablesCount, 30);
    const tablesToCreate = Array.from({ length: seedCount }, (_, idx) => ({
      eventId: event._id,
      hostId: host._id,
      name: `Table ${idx + 1}`,
      shape: "round" as const,
      seatCapacity: Math.min(Math.max(safePerTable, 2), 30),
      assignedGuestIds: [],
    }));
    await SeatingTable.insertMany(tablesToCreate);
  }

  return event;
};

export const getHostEventById = async (
  eventId: string,
  hostId: string
): Promise<IEvent> => {
  return findOwnedEvent(eventId, hostId);
};

export const updateEvent = async (
  eventId: string,
  hostId: string,
  input: Record<string, unknown>
): Promise<IEvent> => {
  const event = await findOwnedEvent(eventId, hostId);

  if (typeof input.title === "string") event.title = input.title;
  if (typeof input.hostName === "string") event.hostName = input.hostName;
  if (typeof input.email === "string") event.email = input.email;
  if (typeof input.phone === "string") event.phone = input.phone;
  if (input.eventDate instanceof Date) event.eventDate = input.eventDate;
  if (typeof input.timings === "string") event.timings = input.timings;
  if (typeof input.venue === "string") event.venue = input.venue;
  if (input.latitude === null) event.latitude = undefined;
  else if (typeof input.latitude === "number") event.latitude = input.latitude;
  if (input.longitude === null) event.longitude = undefined;
  else if (typeof input.longitude === "number") event.longitude = input.longitude;
  if (typeof input.totalGuests === "number") event.totalGuests = input.totalGuests;
  if (typeof input.guestsPerTable === "number") {
    event.guestsPerTable = input.guestsPerTable;
  }
  if (typeof input.tablesCount === "number") event.tablesCount = input.tablesCount;

  await event.save();
  return event;
};

export const deleteEvent = async (
  eventId: string,
  hostId: string
): Promise<void> => {
  const event = await findOwnedEvent(eventId, hostId);

  const assetPublicIds: string[] = event.photos.map((p) => p.publicId);
  if (event.invitationDesign?.cardSnapshot?.publicId) {
    assetPublicIds.push(event.invitationDesign.cardSnapshot.publicId);
  }

  await Promise.all([
    EventGuest.deleteMany({ eventId: event._id }),
    SeatingTable.deleteMany({ eventId: event._id }),
    Event.deleteOne({ _id: event._id }),
  ]);

  await Promise.all(assetPublicIds.map((id) => destroyCloudinaryAsset(id)));
};

// ─── Activities ────────────────────────────────────────────────────────
export const addActivity = async (
  eventId: string,
  hostId: string,
  input: { activity: string; time: string }
): Promise<IEvent> => {
  const event = await findOwnedEvent(eventId, hostId);
  event.activities.push({
    _id: new mongoose.Types.ObjectId(),
    activity: input.activity,
    time: input.time,
  });
  await event.save();
  return event;
};

export const updateActivity = async (
  eventId: string,
  hostId: string,
  activityId: string,
  input: { activity?: string; time?: string }
): Promise<IEvent> => {
  ensureValidObjectId(activityId, "activity ID");
  const event = await findOwnedEvent(eventId, hostId);

  const target = event.activities.find((a) => String(a._id) === activityId);
  if (!target) {
    throw new AppError(404, "Activity not found");
  }

  if (input.activity !== undefined) target.activity = input.activity;
  if (input.time !== undefined) target.time = input.time;

  await event.save();
  return event;
};

export const deleteActivity = async (
  eventId: string,
  hostId: string,
  activityId: string
): Promise<IEvent> => {
  ensureValidObjectId(activityId, "activity ID");
  const event = await findOwnedEvent(eventId, hostId);

  const beforeLen = event.activities.length;
  event.activities = event.activities.filter(
    (a) => String(a._id) !== activityId
  );

  if (event.activities.length === beforeLen) {
    throw new AppError(404, "Activity not found");
  }

  await event.save();
  return event;
};

export const replaceActivities = async (
  eventId: string,
  hostId: string,
  activities: Array<{ activity: string; time: string }>
): Promise<IEvent> => {
  const event = await findOwnedEvent(eventId, hostId);
  event.activities = activities.map((item) => ({
    _id: new mongoose.Types.ObjectId(),
    activity: item.activity,
    time: item.time,
  }));
  await event.save();
  return event;
};

// ─── Invitation Design ─────────────────────────────────────────────────
export const saveInvitationDesign = async (
  eventId: string,
  hostId: string,
  design: IInvitationDesign
): Promise<IEvent> => {
  const event = await findOwnedEvent(eventId, hostId);

  const oldSnapshotPublicId = event.invitationDesign?.cardSnapshot?.publicId;

  if (design.cardSnapshot) {
    if (!isValidCloudinaryUrl(design.cardSnapshot.url)) {
      throw new AppError(400, "Invalid Cloudinary URL for invitation snapshot");
    }
    const expectedPrefix = `mehfil/events/${eventId}/invitation`;
    if (!design.cardSnapshot.publicId.startsWith(expectedPrefix)) {
      throw new AppError(
        400,
        "Invalid Cloudinary asset folder for invitation snapshot"
      );
    }
  }

  event.invitationDesign = {
    templateName: design.templateName,
    bgColor: design.bgColor,
    textColor: design.textColor,
    fontFamily: design.fontFamily,
    intro: design.intro,
    name1: design.name1,
    name2: design.name2,
    dateTime: design.dateTime,
    venue: design.venue,
    showDetails: design.showDetails,
    cardSnapshot:
      design.cardSnapshot ?? event.invitationDesign?.cardSnapshot,
  };

  await event.save();

  if (
    design.cardSnapshot &&
    oldSnapshotPublicId &&
    oldSnapshotPublicId !== design.cardSnapshot.publicId
  ) {
    await destroyCloudinaryAsset(oldSnapshotPublicId);
  }

  return event;
};

// ─── Gallery Photos ────────────────────────────────────────────────────
export const addPhotos = async (
  eventId: string,
  hostId: string,
  photos: Array<{ url: string; publicId: string }>
): Promise<IEvent> => {
  const event = await findOwnedEvent(eventId, hostId);
  const expectedPrefix = `mehfil/events/${eventId}/gallery`;

  const existingPublicIds = new Set(event.photos.map((p) => p.publicId));
  const newPhotos: Array<{
    _id: Types.ObjectId;
    url: string;
    publicId: string;
    uploadedAt: Date;
  }> = [];

  for (const photo of photos) {
    if (!isValidCloudinaryUrl(photo.url)) {
      throw new AppError(400, "Invalid Cloudinary photo URL");
    }
    if (!photo.publicId.startsWith(expectedPrefix)) {
      throw new AppError(
        400,
        "Invalid Cloudinary asset folder for event photo"
      );
    }
    if (!existingPublicIds.has(photo.publicId)) {
      existingPublicIds.add(photo.publicId);
      newPhotos.push({
        _id: new mongoose.Types.ObjectId(),
        url: photo.url,
        publicId: photo.publicId,
        uploadedAt: new Date(),
      });
    }
  }

  if (event.photos.length + newPhotos.length > MAX_EVENT_PHOTOS) {
    throw new AppError(
      400,
      `An event can have at most ${MAX_EVENT_PHOTOS} photos`
    );
  }

  if (newPhotos.length > 0) {
    event.photos.push(...newPhotos);
    await event.save();
  }

  return event;
};

export const removePhoto = async (
  eventId: string,
  hostId: string,
  photoId: string
): Promise<IEvent> => {
  ensureValidObjectId(photoId, "photo ID");
  const event = await findOwnedEvent(eventId, hostId);

  const target = event.photos.find((p) => String(p._id) === photoId);
  if (!target) {
    throw new AppError(404, "Photo not found");
  }

  const publicId = target.publicId;
  event.photos = event.photos.filter((p) => String(p._id) !== photoId);
  await event.save();

  await destroyCloudinaryAsset(publicId);
  return event;
};
