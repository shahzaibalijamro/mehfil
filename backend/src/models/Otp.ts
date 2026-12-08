import mongoose, { Document, Schema } from "mongoose";
import { UserRole } from "./User";

export type OtpPurpose = "signup" | "password_reset";

export interface IOtp extends Document {
  email: string;
  otp: string;
  purpose: OtpPurpose;
  name?: string;
  password?: string;
  role?: UserRole;
  attempts: number;
  lastSentAt: Date;
  expiresAt: Date;
  createdAt: Date;
}

const otpSchema = new Schema<IOtp>(
  {
    email: {
      type: String,
      required: true,
      lowercase: true,
      trim: true,
    },
    otp: {
      type: String,
      required: true,
    },
    purpose: {
      type: String,
      enum: ["signup", "password_reset"],
      required: true,
    },
    name: {
      type: String,
      trim: true,
    },
    password: {
      type: String,
    },
    role: {
      type: String,
      enum: ["host", "guest"],
    },
    attempts: {
      type: Number,
      default: 0,
    },
    lastSentAt: {
      type: Date,
      default: Date.now,
    },
    expiresAt: {
      type: Date,
      required: true,
      index: { expires: 0 }, // TTL index — auto-deletes when expiresAt is reached
    },
  },
  { timestamps: true }
);

otpSchema.index({ email: 1, purpose: 1 }, { unique: true });

export const Otp = mongoose.model<IOtp>("Otp", otpSchema);
