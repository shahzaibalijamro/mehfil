import { Router } from "express";
import * as guestBookController from "../controllers/guestBookController";
import { validate } from "../middlewares/validateMiddleware";
import {
  listGuestsQuerySchema,
  inviteGuestSchema,
  updateGuestSchema,
  createTableSchema,
  batchCreateTablesSchema,
  updateTableSchema,
  assignGuestToTableSchema,
} from "../validations/guestBookValidation";

const router = Router({ mergeParams: true });

// Guests
router.get("/guests", validate(listGuestsQuerySchema), guestBookController.listGuests);
router.post("/guests", validate(inviteGuestSchema), guestBookController.inviteGuest);
router.patch("/guests/:guestId", validate(updateGuestSchema), guestBookController.updateGuest);
router.post("/guests/:guestId/reset-credentials", guestBookController.resetGuestCredentials);
router.delete("/guests/:guestId", guestBookController.removeGuest);

// Seating Tables
router.get("/tables", guestBookController.listTables);
router.post("/tables", validate(createTableSchema), guestBookController.createTable);
router.post(
  "/tables/batch",
  validate(batchCreateTablesSchema),
  guestBookController.batchCreateTables
);
router.patch("/tables/:tableId", validate(updateTableSchema), guestBookController.updateTable);
router.delete("/tables/:tableId", guestBookController.deleteTable);
router.post(
  "/tables/:tableId/assign",
  validate(assignGuestToTableSchema),
  guestBookController.assignGuest
);
router.delete("/tables/:tableId/assign/:guestId", guestBookController.unassignGuest);

export default router;
