import { Router } from "express";
import * as uploadController from "../controllers/uploadController";
import { authenticate } from "../middlewares/authMiddleware";
import { validate } from "../middlewares/validateMiddleware";
import { uploadSignatureSchema } from "../validations/uploadValidation";

const router = Router();

router.use(authenticate);

router.post(
  "/signature",
  validate(uploadSignatureSchema),
  uploadController.createSignature
);

export default router;
