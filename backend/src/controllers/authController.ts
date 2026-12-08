import { Request, Response, NextFunction } from "express";
import * as authService from "../services/authService";
import { sendResponse } from "../utils/apiResponse";
import { sanitizeUser } from "../utils/userSerializer";

// POST /api/auth/signup
export const signup = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { name, email, password, role } = req.body;

    if (role && role !== "host") {
      sendResponse(
        res,
        403,
        "Guest accounts cannot self-register. Please ask your host for an invitation."
      );
      return;
    }

    await authService.initiateSignup(name, email, password);

    sendResponse(
      res,
      200,
      "OTP sent to your email. Please verify to complete signup."
    );
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/resend-otp
export const resendOtp = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { email, purpose } = req.body;
    await authService.resendOtp(email, purpose);
    sendResponse(res, 200, "A new verification code has been sent to your email.");
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/verify-otp
export const verifyOtp = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { email, otp } = req.body;
    const result = await authService.verifyOtpAndCreateUser(email, otp);

    sendResponse(res, 201, "Signup verified and logged in", {
      user: sanitizeUser(result.user),
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/login
export const login = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { email, password, role } = req.body;
    const result = await authService.login(email, password, role);

    sendResponse(res, 200, "Login successful", {
      user: sanitizeUser(result.user),
      accessToken: result.accessToken,
      refreshToken: result.refreshToken,
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/refresh
export const refresh = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { refreshToken } = req.body;
    const tokens = await authService.refreshAccessToken(refreshToken);

    sendResponse(res, 200, "Token refreshed", tokens);
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/logout
export const logout = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { refreshToken } = req.body;
    await authService.logout(String(req.user!._id), refreshToken);
    sendResponse(res, 200, "Logged out successfully");
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/forgot-password
export const forgotPassword = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { email } = req.body;
    await authService.forgotPassword(email);
    sendResponse(
      res,
      200,
      "If an account exists with that email, a password reset code has been sent."
    );
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/reset-password
export const resetPassword = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { email, otp, newPassword } = req.body;
    await authService.resetPassword(email, otp, newPassword);
    sendResponse(
      res,
      200,
      "Password has been reset successfully. Please sign in with your new password."
    );
  } catch (error) {
    next(error);
  }
};
