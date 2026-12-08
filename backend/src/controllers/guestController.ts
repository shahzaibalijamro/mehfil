import { Request, Response, NextFunction } from "express";
import * as guestService from "../services/guestService";
import { sendResponse } from "../utils/apiResponse";

export const listInvitations = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const invitations = await guestService.listGuestInvitations(
      String(req.user!._id)
    );
    sendResponse(res, 200, "Invitations fetched", { invitations });
  } catch (error) {
    next(error);
  }
};

export const getInvitationDetail = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const invitation = await guestService.getGuestInvitationDetail(
      String(req.user!._id),
      req.params.eventId
    );
    sendResponse(res, 200, "Invitation fetched", { invitation });
  } catch (error) {
    next(error);
  }
};

export const updateRsvp = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const invitation = await guestService.updateGuestRsvp(
      String(req.user!._id),
      req.params.eventId,
      req.body
    );
    sendResponse(res, 200, "RSVP updated", { invitation });
  } catch (error) {
    next(error);
  }
};
