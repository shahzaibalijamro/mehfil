import { Router } from "express";
import * as guestController from "../controllers/guestController";
import { authenticate, authorize } from "../middlewares/authMiddleware";
import { validate } from "../middlewares/validateMiddleware";
import { updateRsvpSchema } from "../validations/guestValidation";

const router = Router();

router.use(authenticate, authorize("guest"));

router.get("/invitations", guestController.listInvitations);
router.get("/invitations/:eventId", guestController.getInvitationDetail);
router.patch(
  "/invitations/:eventId/rsvp",
  validate(updateRsvpSchema),
  guestController.updateRsvp
);

export default router;
