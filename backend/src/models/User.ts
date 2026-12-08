import mongoose, { Document, Schema, Types } from "mongoose";
import bcrypt from "bcryptjs";

export type UserRole = "host" | "guest";

export interface IAvatar {
  url: string;
  publicId: string;
}

export interface INotificationPreferences {
  eventReminders: boolean;
  invitationUpdates: boolean;
  guestRsvps: boolean;
  announcements: boolean;
}

export interface IUser extends Document {
  name: string;
  email: string;
  password: string;
  role: UserRole;
  avatar?: IAvatar;
  phone: string;
  dateOfBirth: string;
  gender: string;
  notifications: INotificationPreferences;
  invitedByHostId?: Types.ObjectId;
  refreshTokens: string[];
  createdAt: Date;
  updatedAt: Date;
  comparePassword(candidatePassword: string): Promise<boolean>;
}

const avatarSchema = new Schema<IAvatar>(
  {
    url: { type: String, required: true, trim: true },
    publicId: { type: String, required: true, trim: true },
  },
  { _id: false }
);

const notificationSchema = new Schema<INotificationPreferences>(
  {
    eventReminders: { type: Boolean, default: true },
    invitationUpdates: { type: Boolean, default: true },
    guestRsvps: { type: Boolean, default: true },
    announcements: { type: Boolean, default: false },
  },
  { _id: false }
);

const userSchema = new Schema<IUser>(
  {
    name: {
      type: String,
      required: [true, "Name is required"],
      trim: true,
    },
    email: {
      type: String,
      required: [true, "Email is required"],
      unique: true,
      lowercase: true,
      trim: true,
    },
    password: {
      type: String,
      required: [true, "Password is required"],
      minlength: [6, "Password must be at least 6 characters"],
      select: false,
    },
    role: {
      type: String,
      enum: ["host", "guest"],
      required: [true, "Role is required"],
    },
    avatar: {
      type: avatarSchema,
      default: undefined,
    },
    phone: {
      type: String,
      default: "",
      trim: true,
    },
    dateOfBirth: {
      type: String,
      default: "",
      trim: true,
    },
    gender: {
      type: String,
      default: "Male",
      trim: true,
    },
    notifications: {
      type: notificationSchema,
      default: () => ({
        eventReminders: true,
        invitationUpdates: true,
        guestRsvps: true,
        announcements: false,
      }),
    },
    invitedByHostId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      default: undefined,
    },
    refreshTokens: {
      type: [String],
      default: [],
      select: false,
    },
  },
  { timestamps: true }
);

userSchema.pre("save", async function (next) {
  if (!this.isModified("password")) return next();
  const salt = await bcrypt.genSalt(12);
  this.password = await bcrypt.hash(this.password, salt);
  next();
});

userSchema.methods.comparePassword = async function (
  candidatePassword: string
): Promise<boolean> {
  return bcrypt.compare(candidatePassword, this.password);
};

export const User = mongoose.model<IUser>("User", userSchema);
