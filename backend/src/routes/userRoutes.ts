import { Router } from "express";
import * as userController from "../controllers/userController";
import { authenticate } from "../middlewares/authMiddleware";
import { validate } from "../middlewares/validateMiddleware";
import {
  updateProfileSchema,
  updateAvatarSchema,
  changePasswordSchema,
  updateNotificationsSchema,
} from "../validations/userValidation";

const router = Router();

router.use(authenticate);

router.get("/me", userController.getMe);
router.patch("/me", validate(updateProfileSchema), userController.updateMe);
router.patch("/me/avatar", validate(updateAvatarSchema), userController.updateAvatar);
router.delete("/me/avatar", userController.deleteAvatar);
router.patch("/me/password", validate(changePasswordSchema), userController.changePassword);
router.patch(
  "/me/notifications",
  validate(updateNotificationsSchema),
  userController.updateNotifications
);

export default router;
