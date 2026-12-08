import crypto from "crypto";
import { User } from "../models/User";
import { EventGuest, GuestInviteStatus, IEventGuest } from "../models/EventGuest";
import { SeatingTable, ISeatingTable, TableShape } from "../models/SeatingTable";
import { AppError } from "../utils/appError";
import { ensureValidObjectId, findOwnedEvent } from "../utils/eventOwnership";

const generateGuestPassword = (): string => {
  return `mhf${crypto.randomInt(10000, 99999)}`;
};

const generateUniqueGuestEmail = async (fullName: string): Promise<string> => {
  const slug = fullName
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ".")
    .replace(/^\.+|\.+$/g, "");
  const base = slug || "guest";

  let candidate = `${base}@mehfil.guest`;
  let suffix = 2;

  while (await User.exists({ email: candidate })) {
    candidate = `${base}${suffix}@mehfil.guest`;
    suffix += 1;
  }

  return candidate;
};

const computeOccupiedSeats = (
  table: ISeatingTable,
  guestMap: Map<string, IEventGuest>
): number => {
  let occupied = 0;
  for (const guestId of table.assignedGuestIds) {
    const guest = guestMap.get(String(guestId));
    if (guest) {
      occupied += guest.partySize;
    }
  }
  return occupied;
};

// ─── Guests ────────────────────────────────────────────────────────────
export const listEventGuests = async (
  eventId: string,
  hostId: string,
  statusFilter?: "all" | GuestInviteStatus
) => {
  await findOwnedEvent(eventId, hostId);

  const allGuests = await EventGuest.find({ eventId })
    .sort({ createdAt: -1 })
    .lean();

  const counts = {
    total: allGuests.length,
    accepted: allGuests.filter((g) => g.status === "accepted").length,
    pending: allGuests.filter((g) => g.status === "pending").length,
    cancelled: allGuests.filter((g) => g.status === "cancelled").length,
  };

  const guests =
    statusFilter && statusFilter !== "all"
      ? allGuests.filter((g) => g.status === statusFilter)
      : allGuests;

  return { guests, counts };
};

export const inviteGuest = async (
  eventId: string,
  hostId: string,
  input: { name: string; partySize: number; email?: string }
) => {
  const event = await findOwnedEvent(eventId, hostId);
  const cleanName = input.name.trim() || "Guest User";
  const providedEmail = input.email?.trim().toLowerCase() || "";

  let guestUser = providedEmail
    ? await User.findOne({ email: providedEmail })
    : null;

  if (guestUser && guestUser.role === "host") {
    throw new AppError(
      409,
      "This email belongs to a host account and cannot be invited as a guest"
    );
  }

  let isNewUser = false;
  let temporaryPassword: string | null = null;

  if (!guestUser) {
    const resolvedEmail =
      providedEmail || (await generateUniqueGuestEmail(cleanName));
    temporaryPassword = generateGuestPassword();
    isNewUser = true;

    guestUser = await User.create({
      name: cleanName,
      email: resolvedEmail,
      password: temporaryPassword,
      role: "guest",
      invitedByHostId: event.hostId,
    });
  }

  const existingInvite = await EventGuest.findOne({
    eventId: event._id,
    guestUserId: guestUser._id,
  });

  if (existingInvite) {
    if (input.partySize > existingInvite.partySize) {
      const assignedTable = await SeatingTable.findOne({
        eventId: event._id,
        assignedGuestIds: existingInvite._id,
      });
      if (assignedTable) {
        const allGuests = await EventGuest.find({ eventId: event._id });
        const guestMap = new Map(allGuests.map((g) => [String(g._id), g]));
        const currentOccupied = computeOccupiedSeats(assignedTable, guestMap);
        const delta = input.partySize - existingInvite.partySize;
        if (currentOccupied + delta > assignedTable.seatCapacity) {
          throw new AppError(
            400,
            `Cannot increase party size: "${assignedTable.name}" does not have enough remaining seats`
          );
        }
      }
    }

    existingInvite.name = cleanName;
    existingInvite.partySize = input.partySize;
    await existingInvite.save();

    return {
      guest: existingInvite,
      isNewUser,
      temporaryPassword,
    };
  }

  const eventGuest = await EventGuest.create({
    eventId: event._id,
    hostId: event.hostId,
    guestUserId: guestUser._id,
    name: cleanName,
    email: guestUser.email,
    partySize: input.partySize,
    status: "pending",
  });

  return {
    guest: eventGuest,
    isNewUser,
    temporaryPassword,
  };
};

export const updateEventGuest = async (
  eventId: string,
  hostId: string,
  guestId: string,
  input: { name?: string; partySize?: number }
): Promise<IEventGuest> => {
  ensureValidObjectId(guestId, "guest ID");
  await findOwnedEvent(eventId, hostId);

  const guest = await EventGuest.findOne({ _id: guestId, eventId });
  if (!guest) {
    throw new AppError(404, "Guest invitation not found");
  }

  if (input.partySize !== undefined && input.partySize > guest.partySize) {
    const assignedTable = await SeatingTable.findOne({
      eventId,
      assignedGuestIds: guest._id,
    });
    if (assignedTable) {
      const allGuests = await EventGuest.find({ eventId });
      const guestMap = new Map(allGuests.map((g) => [String(g._id), g]));
      const occupied = computeOccupiedSeats(assignedTable, guestMap);
      const delta = input.partySize - guest.partySize;
      if (occupied + delta > assignedTable.seatCapacity) {
        throw new AppError(
          400,
          `Cannot increase party size: "${assignedTable.name}" only has ${assignedTable.seatCapacity - occupied} seat(s) left`
        );
      }
    }
  }

  if (input.name !== undefined) guest.name = input.name;
  if (input.partySize !== undefined) guest.partySize = input.partySize;

  await guest.save();
  return guest;
};

export const resetGuestCredentials = async (
  eventId: string,
  hostId: string,
  guestId: string
): Promise<{ email: string; temporaryPassword: string }> => {
  ensureValidObjectId(guestId, "guest ID");
  await findOwnedEvent(eventId, hostId);

  const eventGuest = await EventGuest.findOne({ _id: guestId, eventId });
  if (!eventGuest) {
    throw new AppError(404, "Guest invitation not found");
  }

  const guestUser = await User.findById(eventGuest.guestUserId).select(
    "+refreshTokens"
  );
  if (!guestUser || guestUser.role !== "guest") {
    throw new AppError(404, "Guest user account not found");
  }

  const temporaryPassword = generateGuestPassword();
  guestUser.password = temporaryPassword;
  guestUser.refreshTokens = [];
  await guestUser.save();

  return {
    email: guestUser.email,
    temporaryPassword,
  };
};

export const removeEventGuest = async (
  eventId: string,
  hostId: string,
  guestId: string
): Promise<void> => {
  ensureValidObjectId(guestId, "guest ID");
  await findOwnedEvent(eventId, hostId);

  const guest = await EventGuest.findOneAndDelete({ _id: guestId, eventId });
  if (!guest) {
    throw new AppError(404, "Guest invitation not found");
  }

  await SeatingTable.updateMany(
    { eventId },
    { $pull: { assignedGuestIds: guest._id } }
  );
};

// ─── Seating Tables ────────────────────────────────────────────────────
export const listEventTables = async (eventId: string, hostId: string) => {
  await findOwnedEvent(eventId, hostId);

  const [tables, guests] = await Promise.all([
    SeatingTable.find({ eventId }).sort({ createdAt: 1 }),
    EventGuest.find({ eventId }),
  ]);

  const guestMap = new Map(guests.map((g) => [String(g._id), g]));
  const assignedSet = new Set<string>();

  const enrichedTables = tables.map((table) => {
    const assignedGuests: IEventGuest[] = [];
    for (const gId of table.assignedGuestIds) {
      const idStr = String(gId);
      assignedSet.add(idStr);
      const guest = guestMap.get(idStr);
      if (guest) assignedGuests.push(guest);
    }
    const occupiedSeats = assignedGuests.reduce(
      (sum, g) => sum + g.partySize,
      0
    );
    const availableSeats = Math.max(0, table.seatCapacity - occupiedSeats);

    return {
      ...table.toObject(),
      assignedGuests,
      occupiedSeats,
      availableSeats,
    };
  });

  const unseatedAcceptedGuests = guests.filter(
    (g) => g.status === "accepted" && !assignedSet.has(String(g._id))
  );

  const totalCapacity = enrichedTables.reduce(
    (sum, t) => sum + t.seatCapacity,
    0
  );
  const totalOccupiedSeats = enrichedTables.reduce(
    (sum, t) => sum + t.occupiedSeats,
    0
  );

  return {
    tables: enrichedTables,
    unseatedAcceptedGuests,
    summary: {
      totalTables: enrichedTables.length,
      totalCapacity,
      totalOccupiedSeats,
      unseatedAcceptedGuestsCount: unseatedAcceptedGuests.length,
    },
  };
};

export const createTable = async (
  eventId: string,
  hostId: string,
  input: { name?: string; seatCapacity: number; shape: TableShape }
): Promise<ISeatingTable> => {
  const event = await findOwnedEvent(eventId, hostId);
  const count = await SeatingTable.countDocuments({ eventId });

  return SeatingTable.create({
    eventId: event._id,
    hostId: event.hostId,
    name: input.name?.trim() || `Table ${count + 1}`,
    seatCapacity: input.seatCapacity,
    shape: input.shape,
    assignedGuestIds: [],
  });
};

export const batchCreateTables = async (
  eventId: string,
  hostId: string,
  input: { count: number; seatCapacity: number; shape: TableShape }
): Promise<ISeatingTable[]> => {
  const event = await findOwnedEvent(eventId, hostId);
  const existingCount = await SeatingTable.countDocuments({ eventId });

  const docs = Array.from({ length: input.count }, (_, idx) => ({
    eventId: event._id,
    hostId: event.hostId,
    name: `Table ${existingCount + idx + 1}`,
    seatCapacity: input.seatCapacity,
    shape: input.shape,
    assignedGuestIds: [],
  }));

  return SeatingTable.insertMany(docs);
};

export const updateTable = async (
  eventId: string,
  hostId: string,
  tableId: string,
  input: { name?: string; seatCapacity?: number; shape?: TableShape }
): Promise<ISeatingTable> => {
  ensureValidObjectId(tableId, "table ID");
  await findOwnedEvent(eventId, hostId);

  const table = await SeatingTable.findOne({ _id: tableId, eventId });
  if (!table) {
    throw new AppError(404, "Seating table not found");
  }

  if (input.seatCapacity !== undefined) {
    const guests = await EventGuest.find({
      _id: { $in: table.assignedGuestIds },
    });
    const occupiedSeats = guests.reduce((sum, g) => sum + g.partySize, 0);
    if (input.seatCapacity < occupiedSeats) {
      throw new AppError(
        400,
        `Cannot reduce capacity below currently occupied seats (${occupiedSeats})`
      );
    }
    table.seatCapacity = input.seatCapacity;
  }

  if (input.name !== undefined) table.name = input.name;
  if (input.shape !== undefined) table.shape = input.shape;

  await table.save();
  return table;
};

export const deleteTable = async (
  eventId: string,
  hostId: string,
  tableId: string
): Promise<void> => {
  ensureValidObjectId(tableId, "table ID");
  await findOwnedEvent(eventId, hostId);

  const deleted = await SeatingTable.findOneAndDelete({
    _id: tableId,
    eventId,
  });
  if (!deleted) {
    throw new AppError(404, "Seating table not found");
  }
};

export const assignGuestToTable = async (
  eventId: string,
  hostId: string,
  tableId: string,
  guestId: string
): Promise<ISeatingTable> => {
  ensureValidObjectId(tableId, "table ID");
  ensureValidObjectId(guestId, "guest ID");
  await findOwnedEvent(eventId, hostId);

  const [table, guest, allTables] = await Promise.all([
    SeatingTable.findOne({ _id: tableId, eventId }),
    EventGuest.findOne({ _id: guestId, eventId }),
    SeatingTable.find({ eventId }),
  ]);

  if (!table) {
    throw new AppError(404, "Seating table not found");
  }
  if (!guest) {
    throw new AppError(404, "Guest invitation not found for this event");
  }
  if (guest.status !== "accepted") {
    throw new AppError(
      400,
      "Only guests who have accepted the invitation can be assigned to a table"
    );
  }

  const alreadyAssignedTable = allTables.find((t) =>
    t.assignedGuestIds.some((id) => String(id) === guestId)
  );
  if (alreadyAssignedTable) {
    if (String(alreadyAssignedTable._id) === tableId) {
      return table;
    }
    throw new AppError(
      409,
      `Guest is already assigned to ${alreadyAssignedTable.name}`
    );
  }

  const assignedGuests = await EventGuest.find({
    _id: { $in: table.assignedGuestIds },
  });
  const occupiedSeats = assignedGuests.reduce((sum, g) => sum + g.partySize, 0);
  const availableSeats = table.seatCapacity - occupiedSeats;

  if (guest.partySize > availableSeats) {
    throw new AppError(
      400,
      `Not enough seats at ${table.name} (${availableSeats} left, party of ${guest.partySize})`
    );
  }

  table.assignedGuestIds.push(guest._id);
  await table.save();
  return table;
};

export const unassignGuestFromTable = async (
  eventId: string,
  hostId: string,
  tableId: string,
  guestId: string
): Promise<ISeatingTable> => {
  ensureValidObjectId(tableId, "table ID");
  ensureValidObjectId(guestId, "guest ID");
  await findOwnedEvent(eventId, hostId);

  const table = await SeatingTable.findOneAndUpdate(
    { _id: tableId, eventId },
    { $pull: { assignedGuestIds: guestId } },
    { new: true }
  );

  if (!table) {
    throw new AppError(404, "Seating table not found");
  }

  return table;
};
