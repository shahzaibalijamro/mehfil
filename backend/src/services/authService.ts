import bcrypt from "bcryptjs";
import { User, IUser, UserRole } from "../models/User";
import { Otp, OtpPurpose } from "../models/Otp";
import { sendOtpEmail } from "./emailService";
import {
  generateAccessToken,
  generateRefreshToken,
  hashToken,
  verifyRefreshToken,
} from "../utils/token";
import { generateOtp } from "../utils/otp";
import { AppError } from "../utils/appError";

const OTP_EXPIRY_MS = 10 * 60 * 1000; // 10 minutes
const OTP_RESEND_COOLDOWN_MS = 60 * 1000; // 60 seconds
const MAX_OTP_ATTEMPTS = 5;
const MAX_REFRESH_SESSIONS = 5;

const appendRefreshToken = (existing: string[] | undefined, rawToken: string): string[] => {
  const hashed = hashToken(rawToken);
  const filtered = (existing || []).filter((t) => t !== hashed);
  filtered.push(hashed);
  return filtered.slice(-MAX_REFRESH_SESSIONS);
};

// ─── Initiate Host Signup (send OTP) ───────────────────────────────────
export const initiateSignup = async (
  name: string,
  email: string,
  password: string
): Promise<void> => {
  const existingUser = await User.findOne({ email });
  if (existingUser) {
    throw new AppError(409, "Email already registered");
  }

  const salt = await bcrypt.genSalt(12);
  const hashedPassword = await bcrypt.hash(password, salt);

  const otp = generateOtp();
  const now = new Date();
  const expiresAt = new Date(now.getTime() + OTP_EXPIRY_MS);

  await Otp.findOneAndUpdate(
    { email, purpose: "signup" },
    {
      otp,
      purpose: "signup",
      name,
      password: hashedPassword,
      role: "host",
      attempts: 0,
      lastSentAt: now,
      expiresAt,
    },
    { upsert: true, new: true }
  );

  await sendOtpEmail(email, otp, "signup");
};

// ─── Resend OTP ────────────────────────────────────────────────────────
export const resendOtp = async (
  email: string,
  purpose: OtpPurpose
): Promise<void> => {
  const otpRecord = await Otp.findOne({ email, purpose });

  if (!otpRecord) {
    throw new AppError(
      400,
      purpose === "signup"
        ? "No pending signup found. Please sign up first."
        : "No pending password reset found. Please request a new code."
    );
  }

  const elapsed = Date.now() - otpRecord.lastSentAt.getTime();
  if (elapsed < OTP_RESEND_COOLDOWN_MS) {
    const waitSeconds = Math.ceil((OTP_RESEND_COOLDOWN_MS - elapsed) / 1000);
    throw new AppError(
      429,
      `Please wait ${waitSeconds}s before requesting a new code.`
    );
  }

  const newOtp = generateOtp();
  const now = new Date();

  otpRecord.otp = newOtp;
  otpRecord.attempts = 0;
  otpRecord.lastSentAt = now;
  otpRecord.expiresAt = new Date(now.getTime() + OTP_EXPIRY_MS);
  await otpRecord.save();

  await sendOtpEmail(email, newOtp, purpose);
};

// ─── Verify Signup OTP & Log Host In Immediately ───────────────────────
export const verifyOtpAndCreateUser = async (
  email: string,
  otp: string
): Promise<{ user: IUser; accessToken: string; refreshToken: string }> => {
  const otpRecord = await Otp.findOne({ email, purpose: "signup" });

  if (!otpRecord) {
    throw new AppError(400, "No pending signup found. Please sign up first.");
  }

  if (otpRecord.expiresAt < new Date()) {
    await Otp.deleteOne({ _id: otpRecord._id });
    throw new AppError(400, "OTP has expired. Please sign up again.");
  }

  if (otpRecord.attempts >= MAX_OTP_ATTEMPTS) {
    await Otp.deleteOne({ _id: otpRecord._id });
    throw new AppError(429, "Too many invalid attempts. Please sign up again.");
  }

  if (otpRecord.otp !== otp) {
    otpRecord.attempts += 1;
    await otpRecord.save();
    throw new AppError(400, "Invalid OTP");
  }

  const existing = await User.findOne({ email });
  if (existing) {
    await Otp.deleteOne({ _id: otpRecord._id });
    throw new AppError(409, "Email already registered");
  }

  const now = new Date();
  const insertResult = await User.collection.insertOne({
    name: otpRecord.name,
    email: otpRecord.email,
    password: otpRecord.password,
    role: "host",
    phone: "",
    dateOfBirth: "",
    gender: "Male",
    notifications: {
      eventReminders: true,
      invitationUpdates: true,
      guestRsvps: true,
      announcements: false,
    },
    refreshTokens: [],
    createdAt: now,
    updatedAt: now,
  });

  const user = await User.findById(insertResult.insertedId).select("+refreshTokens");
  if (!user) {
    throw new AppError(500, "Failed to create user");
  }

  const accessToken = generateAccessToken(String(user._id), user.role);
  const refreshToken = generateRefreshToken(String(user._id));

  user.refreshTokens = appendRefreshToken(user.refreshTokens, refreshToken);
  await User.updateOne(
    { _id: user._id },
    { $set: { refreshTokens: user.refreshTokens } }
  );

  await Otp.deleteOne({ _id: otpRecord._id });

  return { user, accessToken, refreshToken };
};

// ─── Login (Host or Guest) ─────────────────────────────────────────────
export const login = async (
  email: string,
  password: string,
  expectedRole?: UserRole
): Promise<{ user: IUser; accessToken: string; refreshToken: string }> => {
  const user = await User.findOne({ email }).select("+password +refreshTokens");

  if (!user) {
    throw new AppError(401, "Invalid email or password");
  }

  const isMatch = await user.comparePassword(password);
  if (!isMatch) {
    throw new AppError(401, "Invalid email or password");
  }

  if (expectedRole && user.role !== expectedRole) {
    throw new AppError(
      403,
      `This account is registered as a ${user.role}. Please use the ${user.role} sign-in portal.`
    );
  }

  const accessToken = generateAccessToken(String(user._id), user.role);
  const refreshToken = generateRefreshToken(String(user._id));

  const updatedTokens = appendRefreshToken(user.refreshTokens, refreshToken);
  await User.updateOne(
    { _id: user._id },
    { $set: { refreshTokens: updatedTokens } }
  );

  user.password = undefined as unknown as string;

  return { user, accessToken, refreshToken };
};

// ─── Refresh Access Token (Multi-Device Rotation) ──────────────────────
export const refreshAccessToken = async (
  token: string
): Promise<{ accessToken: string; refreshToken: string }> => {
  try {
    const decoded = verifyRefreshToken(token);
    const tokenHash = hashToken(token);

    const user = await User.findById(decoded.id).select("+refreshTokens");
    if (!user || !user.refreshTokens.includes(tokenHash)) {
      throw new AppError(401, "Invalid refresh token");
    }

    const accessToken = generateAccessToken(String(user._id), user.role);
    const newRefreshToken = generateRefreshToken(String(user._id));

    const remaining = user.refreshTokens.filter((t) => t !== tokenHash);
    const updatedTokens = appendRefreshToken(remaining, newRefreshToken);

    await User.updateOne(
      { _id: user._id },
      { $set: { refreshTokens: updatedTokens } }
    );

    return { accessToken, refreshToken: newRefreshToken };
  } catch (error) {
    if (error instanceof AppError) throw error;
    throw new AppError(401, "Invalid or expired refresh token");
  }
};

// ─── Logout ────────────────────────────────────────────────────────────
export const logout = async (
  userId: string,
  refreshToken?: string
): Promise<void> => {
  if (refreshToken) {
    const tokenHash = hashToken(refreshToken);
    await User.updateOne(
      { _id: userId },
      { $pull: { refreshTokens: tokenHash } }
    );
    return;
  }

  await User.updateOne({ _id: userId }, { $set: { refreshTokens: [] } });
};

// ─── Forgot Password (Send Reset OTP) ──────────────────────────────────
export const forgotPassword = async (email: string): Promise<void> => {
  const user = await User.findOne({ email });
  if (!user) {
    // Silent return to prevent email enumeration
    return;
  }

  const otp = generateOtp();
  const now = new Date();
  const expiresAt = new Date(now.getTime() + OTP_EXPIRY_MS);

  await Otp.findOneAndUpdate(
    { email, purpose: "password_reset" },
    {
      otp,
      purpose: "password_reset",
      attempts: 0,
      lastSentAt: now,
      expiresAt,
    },
    { upsert: true, new: true }
  );

  await sendOtpEmail(email, otp, "password_reset");
};

// ─── Reset Password with OTP ───────────────────────────────────────────
export const resetPassword = async (
  email: string,
  otp: string,
  newPassword: string
): Promise<void> => {
  const otpRecord = await Otp.findOne({ email, purpose: "password_reset" });

  if (!otpRecord) {
    throw new AppError(400, "No pending password reset found.");
  }

  if (otpRecord.expiresAt < new Date()) {
    await Otp.deleteOne({ _id: otpRecord._id });
    throw new AppError(400, "Reset code has expired. Please request a new one.");
  }

  if (otpRecord.attempts >= MAX_OTP_ATTEMPTS) {
    await Otp.deleteOne({ _id: otpRecord._id });
    throw new AppError(
      429,
      "Too many invalid attempts. Please request a new reset code."
    );
  }

  if (otpRecord.otp !== otp) {
    otpRecord.attempts += 1;
    await otpRecord.save();
    throw new AppError(400, "Invalid reset code");
  }

  const user = await User.findOne({ email }).select("+refreshTokens");
  if (!user) {
    await Otp.deleteOne({ _id: otpRecord._id });
    throw new AppError(404, "User not found");
  }

  user.password = newPassword;
  user.refreshTokens = [];
  await user.save();

  await Otp.deleteOne({ _id: otpRecord._id });
};
