import { Request, Response, NextFunction } from "express";
import mongoose from "mongoose";
import { sendResponse } from "../utils/apiResponse";
import { AppError } from "../utils/appError";
import { env } from "../config/env";

interface MongoDuplicateError extends Error {
  code?: number;
  keyValue?: Record<string, unknown>;
}

export const errorHandler = (
  err: Error | AppError | MongoDuplicateError,
  _req: Request,
  res: Response,
  _next: NextFunction
): void => {
  if (err instanceof AppError) {
    sendResponse(res, err.statusCode, err.message, err.details);
    return;
  }

  if (err instanceof mongoose.Error.ValidationError) {
    const firstMessage =
      Object.values(err.errors)[0]?.message || "Validation failed";
    sendResponse(res, 400, firstMessage);
    return;
  }

  if (err instanceof mongoose.Error.CastError) {
    sendResponse(res, 400, `Invalid ${err.path}: ${err.value}`);
    return;
  }

  const mongoErr = err as MongoDuplicateError;
  if (mongoErr.code === 11000) {
    const duplicateField = mongoErr.keyValue
      ? Object.keys(mongoErr.keyValue)[0]
      : "field";
    sendResponse(res, 409, `${duplicateField} already exists`);
    return;
  }

  if (env.NODE_ENV !== "test") {
    console.error("🔥 Unhandled Error:", err);
  }
  sendResponse(res, 500, "Internal server error");
};
