import { Request, Response, NextFunction } from "express";
import * as userService from "../services/userService";
import { sendResponse } from "../utils/apiResponse";
import { sanitizeUser } from "../utils/userSerializer";

export const getMe = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const user = await userService.getCurrentUser(String(req.user!._id));
    sendResponse(res, 200, "Profile fetched", { user: sanitizeUser(user) });
  } catch (error) {
    next(error);
  }
};

export const updateMe = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const user = await userService.updateProfile(String(req.user!._id), req.body);
    sendResponse(res, 200, "Profile updated", { user: sanitizeUser(user) });
  } catch (error) {
    next(error);
  }
};

export const updateAvatar = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { url, publicId } = req.body;
    const user = await userService.updateAvatar(
      String(req.user!._id),
      url,
      publicId
    );
    sendResponse(res, 200, "Avatar updated", { user: sanitizeUser(user) });
  } catch (error) {
    next(error);
  }
};

export const deleteAvatar = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const user = await userService.removeAvatar(String(req.user!._id));
    sendResponse(res, 200, "Avatar removed", { user: sanitizeUser(user) });
  } catch (error) {
    next(error);
  }
};

export const changePassword = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { currentPassword, newPassword } = req.body;
    await userService.changePassword(
      String(req.user!._id),
      currentPassword,
      newPassword
    );
    sendResponse(res, 200, "Password updated successfully");
  } catch (error) {
    next(error);
  }
};

export const updateNotifications = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const user = await userService.updateNotifications(
      String(req.user!._id),
      req.body
    );
    sendResponse(res, 200, "Notification preferences updated", {
      user: sanitizeUser(user),
    });
  } catch (error) {
    next(error);
  }
};
