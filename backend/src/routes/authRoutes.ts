import { Router } from "express";
import * as authController from "../controllers/authController";
import { authenticate } from "../middlewares/authMiddleware";
import { validate } from "../middlewares/validateMiddleware";
import { authRateLimiter, otpRateLimiter } from "../middlewares/rateLimitMiddleware";
import {
  signupSchema,
  verifyOtpSchema,
  resendOtpSchema,
  loginSchema,
  refreshSchema,
  logoutSchema,
  forgotPasswordSchema,
  resetPasswordSchema,
} from "../validations/authValidation";

const router = Router();

router.post("/signup", otpRateLimiter, validate(signupSchema), authController.signup);
router.post("/resend-otp", otpRateLimiter, validate(resendOtpSchema), authController.resendOtp);
router.post("/verify-otp", authRateLimiter, validate(verifyOtpSchema), authController.verifyOtp);
router.post("/login", authRateLimiter, validate(loginSchema), authController.login);
router.post("/refresh", authRateLimiter, validate(refreshSchema), authController.refresh);
router.post("/logout", authenticate, validate(logoutSchema), authController.logout);
router.post("/forgot-password", otpRateLimiter, validate(forgotPasswordSchema), authController.forgotPassword);
router.post("/reset-password", authRateLimiter, validate(resetPasswordSchema), authController.resetPassword);

export default router;
