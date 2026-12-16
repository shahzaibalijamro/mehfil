import { Request, Response, NextFunction } from "express";
import * as uploadService from "../services/uploadService";
import { sendResponse } from "../utils/apiResponse";

export const createSignature = async (
  req: Request,
  res: Response,
  next: NextFunction
): Promise<void> => {
  try {
    const { purpose, eventId } = req.body;
    const signaturePayload = await uploadService.generateUploadSignature(
      req.user!,
      purpose,
      eventId
    );
    sendResponse(res, 200, "Upload signature generated", signaturePayload);
  } catch (error) {
    next(error);
  }
};
