import { Request, Response, NextFunction } from "express";
import * as eventService from "../services/eventService";
import { sendResponse } from "../utils/apiResponse";

export const listEvents = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const events = await eventService.listHostEvents(String(req.user!._id));
    sendResponse(res, 200, "Events fetched", { events });
  } catch (error) {
    next(error);
  }
};

export const createEvent = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.createEvent(req.user!, req.body);
    sendResponse(res, 201, "Event created", { event });
  } catch (error) {
    next(error);
  }
};

export const getEvent = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.getHostEventById(
      req.params.eventId,
      String(req.user!._id)
    );
    sendResponse(res, 200, "Event fetched", { event });
  } catch (error) {
    next(error);
  }
};

export const updateEvent = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.updateEvent(
      req.params.eventId,
      String(req.user!._id),
      req.body
    );
    sendResponse(res, 200, "Event updated", { event });
  } catch (error) {
    next(error);
  }
};

export const deleteEvent = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    await eventService.deleteEvent(req.params.eventId, String(req.user!._id));
    sendResponse(res, 200, "Event deleted");
  } catch (error) {
    next(error);
  }
};

export const addActivity = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.addActivity(
      req.params.eventId,
      String(req.user!._id),
      req.body
    );
    sendResponse(res, 201, "Activity added", { event });
  } catch (error) {
    next(error);
  }
};

export const updateActivity = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.updateActivity(
      req.params.eventId,
      String(req.user!._id),
      req.params.activityId,
      req.body
    );
    sendResponse(res, 200, "Activity updated", { event });
  } catch (error) {
    next(error);
  }
};

export const deleteActivity = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.deleteActivity(
      req.params.eventId,
      String(req.user!._id),
      req.params.activityId
    );
    sendResponse(res, 200, "Activity deleted", { event });
  } catch (error) {
    next(error);
  }
};

export const replaceActivities = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.replaceActivities(
      req.params.eventId,
      String(req.user!._id),
      req.body.activities
    );
    sendResponse(res, 200, "Activities updated", { event });
  } catch (error) {
    next(error);
  }
};

export const saveInvitationDesign = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.saveInvitationDesign(
      req.params.eventId,
      String(req.user!._id),
      req.body
    );
    sendResponse(res, 200, "Invitation design saved", { event });
  } catch (error) {
    next(error);
  }
};

export const addPhotos = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.addPhotos(
      req.params.eventId,
      String(req.user!._id),
      req.body.photos
    );
    sendResponse(res, 201, "Photos added", { event });
  } catch (error) {
    next(error);
  }
};

export const removePhoto = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const event = await eventService.removePhoto(
      req.params.eventId,
      String(req.user!._id),
      req.params.photoId
    );
    sendResponse(res, 200, "Photo removed", { event });
  } catch (error) {
    next(error);
  }
};
