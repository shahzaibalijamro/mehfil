import { Request, Response, NextFunction } from "express";
import * as guestBookService from "../services/guestBookService";
import { GuestInviteStatus } from "../models/EventGuest";
import { sendResponse } from "../utils/apiResponse";

export const listGuests = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const status = req.query.status as "all" | GuestInviteStatus | undefined;
    const result = await guestBookService.listEventGuests(
      req.params.eventId,
      String(req.user!._id),
      status
    );
    sendResponse(res, 200, "Guests fetched", result);
  } catch (error) {
    next(error);
  }
};

export const inviteGuest = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const result = await guestBookService.inviteGuest(
      req.params.eventId,
      String(req.user!._id),
      req.body
    );
    sendResponse(res, 201, "Guest invited", result);
  } catch (error) {
    next(error);
  }
};

export const updateGuest = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const guest = await guestBookService.updateEventGuest(
      req.params.eventId,
      String(req.user!._id),
      req.params.guestId,
      req.body
    );
    sendResponse(res, 200, "Guest updated", { guest });
  } catch (error) {
    next(error);
  }
};

export const resetGuestCredentials = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const credentials = await guestBookService.resetGuestCredentials(
      req.params.eventId,
      String(req.user!._id),
      req.params.guestId
    );
    sendResponse(res, 200, "Temporary guest credentials generated", credentials);
  } catch (error) {
    next(error);
  }
};

export const removeGuest = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    await guestBookService.removeEventGuest(
      req.params.eventId,
      String(req.user!._id),
      req.params.guestId
    );
    sendResponse(res, 200, "Guest removed from event");
  } catch (error) {
    next(error);
  }
};

export const listTables = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const result = await guestBookService.listEventTables(
      req.params.eventId,
      String(req.user!._id)
    );
    sendResponse(res, 200, "Seating tables fetched", result);
  } catch (error) {
    next(error);
  }
};

export const createTable = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const table = await guestBookService.createTable(
      req.params.eventId,
      String(req.user!._id),
      req.body
    );
    sendResponse(res, 201, "Table created", { table });
  } catch (error) {
    next(error);
  }
};

export const batchCreateTables = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const tables = await guestBookService.batchCreateTables(
      req.params.eventId,
      String(req.user!._id),
      req.body
    );
    sendResponse(res, 201, "Tables created", { tables });
  } catch (error) {
    next(error);
  }
};

export const updateTable = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const table = await guestBookService.updateTable(
      req.params.eventId,
      String(req.user!._id),
      req.params.tableId,
      req.body
    );
    sendResponse(res, 200, "Table updated", { table });
  } catch (error) {
    next(error);
  }
};

export const deleteTable = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    await guestBookService.deleteTable(
      req.params.eventId,
      String(req.user!._id),
      req.params.tableId
    );
    sendResponse(res, 200, "Table deleted");
  } catch (error) {
    next(error);
  }
};

export const assignGuest = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const table = await guestBookService.assignGuestToTable(
      req.params.eventId,
      String(req.user!._id),
      req.params.tableId,
      req.body.guestId
    );
    sendResponse(res, 200, "Guest assigned to table", { table });
  } catch (error) {
    next(error);
  }
};

export const unassignGuest = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const table = await guestBookService.unassignGuestFromTable(
      req.params.eventId,
      String(req.user!._id),
      req.params.tableId,
      req.params.guestId
    );
    sendResponse(res, 200, "Guest unassigned from table", { table });
  } catch (error) {
    next(error);
  }
};
