import { v2 as cloudinary } from "cloudinary";
import { env } from "./env";
import { AppError } from "../utils/appError";

export const MAX_FILE_SIZE_BYTES = 5 * 1024 * 1024; // 5 MB
export const ALLOWED_IMAGE_FORMATS = ["jpg", "jpeg", "png", "webp"] as const;
export const MAX_EVENT_PHOTOS = 30;

let isConfigured = false;

export const getCloudinary = () => {
  if (!isConfigured) {
    if (
      !env.CLOUDINARY_CLOUD_NAME ||
      !env.CLOUDINARY_API_KEY ||
      !env.CLOUDINARY_API_SECRET
    ) {
      throw new AppError(500, "Cloudinary credentials are not configured");
    }
    cloudinary.config({
      cloud_name: env.CLOUDINARY_CLOUD_NAME,
      api_key: env.CLOUDINARY_API_KEY,
      api_secret: env.CLOUDINARY_API_SECRET,
      secure: true,
    });
    isConfigured = true;
  }
  return cloudinary;
};

export interface SignedUploadParams {
  signature: string;
  timestamp: number;
  cloudName: string;
  apiKey: string;
  folder: string;
  allowedFormats: string;
  maxFileSizeBytes: number;
}

export const createSignedUploadParams = (folder: string): SignedUploadParams => {
  const client = getCloudinary();
  const timestamp = Math.round(Date.now() / 1000);
  const allowedFormats = ALLOWED_IMAGE_FORMATS.join(",");

  const paramsToSign = {
    timestamp,
    folder,
    allowed_formats: allowedFormats,
  };

  const signature = client.utils.api_sign_request(
    paramsToSign,
    env.CLOUDINARY_API_SECRET
  );

  return {
    signature,
    timestamp,
    cloudName: env.CLOUDINARY_CLOUD_NAME,
    apiKey: env.CLOUDINARY_API_KEY,
    folder,
    allowedFormats,
    maxFileSizeBytes: MAX_FILE_SIZE_BYTES,
  };
};

export const destroyCloudinaryAsset = async (
  publicId?: string | null
): Promise<void> => {
  if (!publicId || !publicId.trim()) return;
  if (
    !env.CLOUDINARY_CLOUD_NAME ||
    !env.CLOUDINARY_API_KEY ||
    !env.CLOUDINARY_API_SECRET
  ) {
    return;
  }
  try {
    const client = getCloudinary();
    await client.uploader.destroy(publicId.trim(), { resource_type: "image" });
  } catch (error) {
    if (env.NODE_ENV !== "test") {
      console.error("⚠️ Cloudinary destroy failed:", error);
    }
  }
};

export const isValidCloudinaryUrl = (url: string): boolean => {
  try {
    const parsed = new URL(url);
    if (parsed.protocol !== "https:") return false;
    if (parsed.hostname !== "res.cloudinary.com") return false;
    if (env.CLOUDINARY_CLOUD_NAME) {
      return parsed.pathname.startsWith(`/${env.CLOUDINARY_CLOUD_NAME}/`);
    }
    return true;
  } catch {
    return false;
  }
};
