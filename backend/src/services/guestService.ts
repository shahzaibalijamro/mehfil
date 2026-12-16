import { Event, IEvent } from "../models/Event";
import { EventGuest, GuestInviteStatus, IEventGuest } from "../models/EventGuest";
import { SeatingTable, ISeatingTable } from "../models/SeatingTable";
import { AppError } from "../utils/appError";
import { ensureValidObjectId } from "../utils/eventOwnership";

export type GuestPortalRsvpStatus = "pending" | "going" | "declined";

const toPortalRsvpStatus = (
  status: GuestInviteStatus
): GuestPortalRsvpStatus => {
  switch (status) {
    case "accepted":
      return "going";
    case "cancelled":
      return "declined";
    default:
      return "pending";
  }
};

const toGuestInviteStatus = (input: {
  rsvpStatus?: GuestPortalRsvpStatus;
  status?: GuestInviteStatus;
}): GuestInviteStatus => {
  if (input.status) return input.status;
  switch (input.rsvpStatus) {
    case "going":
      return "accepted";
    case "declined":
      return "cancelled";
    default:
      return "pending";
  }
};

const formatInvitation = (
  invite: IEventGuest,
  event: IEvent,
  assignedTable?: ISeatingTable | null
) => ({
  guestInviteId: String(invite._id),
  eventId: String(event._id),
  title: event.title,
  hostName: event.hostName,
  venue: event.venue,
  latitude: event.latitude ?? null,
  longitude: event.longitude ?? null,
  eventDate: event.eventDate,
  timings: event.timings,
  activities: event.activities,
  photos: event.photos,
  guestBannerColor: event.guestBannerColor,
  badgeBackgroundColor: event.badgeBackgroundColor,
  badgeTextColor: event.badgeTextColor,
  invitationDesign: event.invitationDesign || null,
  partySize: invite.partySize,
  status: invite.status,
  rsvpStatus: toPortalRsvpStatus(invite.status),
  respondedAt: invite.respondedAt || null,
  assignedTable: assignedTable
    ? {
        id: String(assignedTable._id),
        name: assignedTable.name,
        shape: assignedTable.shape,
      }
    : null,
});

export const listGuestInvitations = async (guestUserId: string) => {
  const invites = await EventGuest.find({ guestUserId }).sort({
    createdAt: -1,
  });

  if (invites.length === 0) {
    return [];
  }

  const eventIds = invites.map((i) => i.eventId);
  const inviteIds = invites.map((i) => i._id);

  const [events, tables] = await Promise.all([
    Event.find({ _id: { $in: eventIds } }),
    SeatingTable.find({
      eventId: { $in: eventIds },
      assignedGuestIds: { $in: inviteIds },
    }),
  ]);

  const eventMap = new Map(events.map((e) => [String(e._id), e]));
  const tableByGuestId = new Map<string, ISeatingTable>();
  for (const table of tables) {
    for (const gId of table.assignedGuestIds) {
      tableByGuestId.set(String(gId), table);
    }
  }

  return invites
    .map((invite) => {
      const event = eventMap.get(String(invite.eventId));
      if (!event) return null;
      const assignedTable = tableByGuestId.get(String(invite._id)) || null;
      return formatInvitation(invite, event, assignedTable);
    })
    .filter((item): item is NonNullable<typeof item> => item !== null)
    .sort(
      (a, b) =>
        new Date(a.eventDate).getTime() - new Date(b.eventDate).getTime()
    );
};

export const getGuestInvitationDetail = async (
  guestUserId: string,
  eventId: string
) => {
  ensureValidObjectId(eventId, "event ID");

  const invite = await EventGuest.findOne({ eventId, guestUserId });
  if (!invite) {
    throw new AppError(404, "Invitation not found");
  }

  const [event, assignedTable] = await Promise.all([
    Event.findById(eventId),
    SeatingTable.findOne({ eventId, assignedGuestIds: invite._id }),
  ]);

  if (!event) {
    throw new AppError(404, "Event not found");
  }

  return formatInvitation(invite, event, assignedTable);
};

export const updateGuestRsvp = async (
  guestUserId: string,
  eventId: string,
  input: { rsvpStatus?: GuestPortalRsvpStatus; status?: GuestInviteStatus }
) => {
  ensureValidObjectId(eventId, "event ID");

  const invite = await EventGuest.findOne({ eventId, guestUserId });
  if (!invite) {
    throw new AppError(404, "Invitation not found");
  }

  const nextStatus = toGuestInviteStatus(input);
  invite.status = nextStatus;
  invite.respondedAt = new Date();
  await invite.save();

  if (nextStatus !== "accepted") {
    await SeatingTable.updateMany(
      { eventId },
      { $pull: { assignedGuestIds: invite._id } }
    );
  }

  const [event, assignedTable] = await Promise.all([
    Event.findById(eventId),
    nextStatus === "accepted"
      ? SeatingTable.findOne({ eventId, assignedGuestIds: invite._id })
      : Promise.resolve(null),
  ]);

  if (!event) {
    throw new AppError(404, "Event not found");
  }

  return formatInvitation(invite, event, assignedTable);
};
