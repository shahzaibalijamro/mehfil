import { Request, Response, NextFunction } from "express";
import { verifyAccessToken } from "../utils/token";
import { User, IUser, UserRole } from "../models/User";
import { sendResponse } from "../utils/apiResponse";

declare global {
  namespace Express {
    interface Request {
      user?: IUser;
    }
  }
}

export const authenticate = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      sendResponse(res, 401, "Access token is required");
      return;
    }

    const token = authHeader.split(" ")[1];
    const decoded = verifyAccessToken(token);

    const user = await User.findById(decoded.id);
    if (!user) {
      sendResponse(res, 401, "User not found");
      return;
    }

    req.user = user;
    next();
  } catch {
    sendResponse(res, 401, "Invalid or expired access token");
  }
};

export const authorize = (...allowedRoles: UserRole[]) => {
  return (req: Request, res: Response, next: NextFunction): void => {
    if (!req.user) {
      sendResponse(res, 401, "Authentication required");
      return;
    }

    if (!allowedRoles.includes(req.user.role)) {
      sendResponse(res, 403, "You do not have permission to perform this action");
      return;
    }

    next();
  };
};
