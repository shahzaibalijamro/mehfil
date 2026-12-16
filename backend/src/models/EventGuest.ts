import mongoose, { Document, Schema, Types } from "mongoose";

export type GuestInviteStatus = "pending" | "accepted" | "cancelled";

export interface IEventGuest extends Document {
  eventId: Types.ObjectId;
  hostId: Types.ObjectId;
  guestUserId: Types.ObjectId;
  name: string;
  email: string;
  partySize: number;
  status: GuestInviteStatus;
  respondedAt?: Date;
  createdAt: Date;
  updatedAt: Date;
}

const eventGuestSchema = new Schema<IEventGuest>(
  {
    eventId: {
      type: Schema.Types.ObjectId,
      ref: "Event",
      required: true,
      index: true,
    },
    hostId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    guestUserId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    name: {
      type: String,
      required: [true, "Guest name is required"],
      trim: true,
    },
    email: {
      type: String,
      required: [true, "Guest email is required"],
      lowercase: true,
      trim: true,
    },
    partySize: {
      type: Number,
      required: true,
      min: [1, "Party size must be at least 1"],
      default: 1,
    },
    status: {
      type: String,
      enum: ["pending", "accepted", "cancelled"],
      default: "pending",
    },
    respondedAt: {
      type: Date,
      default: undefined,
    },
  },
  { timestamps: true }
);

eventGuestSchema.index({ eventId: 1, guestUserId: 1 }, { unique: true });

export const EventGuest = mongoose.model<IEventGuest>(
  "EventGuest",
  eventGuestSchema
);
