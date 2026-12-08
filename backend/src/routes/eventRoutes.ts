import { Router } from "express";
import * as eventController from "../controllers/eventController";
import { authenticate, authorize } from "../middlewares/authMiddleware";
import { validate } from "../middlewares/validateMiddleware";
import {
  createEventSchema,
  updateEventSchema,
  addActivitySchema,
  updateActivitySchema,
  replaceActivitiesSchema,
  saveInvitationDesignSchema,
  addPhotosSchema,
} from "../validations/eventValidation";
import guestBookRoutes from "./guestBookRoutes";

const router = Router();

router.use(authenticate, authorize("host"));

router.get("/", eventController.listEvents);
router.post("/", validate(createEventSchema), eventController.createEvent);
router.get("/:eventId", eventController.getEvent);
router.patch("/:eventId", validate(updateEventSchema), eventController.updateEvent);
router.delete("/:eventId", eventController.deleteEvent);

// Activities
router.post(
  "/:eventId/activities",
  validate(addActivitySchema),
  eventController.addActivity
);
router.put(
  "/:eventId/activities",
  validate(replaceActivitiesSchema),
  eventController.replaceActivities
);
router.patch(
  "/:eventId/activities/:activityId",
  validate(updateActivitySchema),
  eventController.updateActivity
);
router.delete("/:eventId/activities/:activityId", eventController.deleteActivity);

// Invitation Design
router.put(
  "/:eventId/invitation",
  validate(saveInvitationDesignSchema),
  eventController.saveInvitationDesign
);

// Event Gallery Photos
router.post(
  "/:eventId/photos",
  validate(addPhotosSchema),
  eventController.addPhotos
);
router.delete("/:eventId/photos/:photoId", eventController.removePhoto);

// Guest Book & Seating nested routes (/api/events/:eventId/guests, /tables)
router.use("/:eventId", guestBookRoutes);

export default router;
