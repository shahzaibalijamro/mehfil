import mongoose, { Document, Schema, Types } from "mongoose";

export interface IEventActivity {
  _id: Types.ObjectId;
  activity: string;
  time: string;
}

export interface IEventPhoto {
  _id: Types.ObjectId;
  url: string;
  publicId: string;
  uploadedAt: Date;
}

export interface IInvitationSnapshot {
  url: string;
  publicId: string;
}

export interface IInvitationDesign {
  templateName: string;
  bgColor: string;
  textColor: string;
  fontFamily: string;
  intro: string;
  name1: string;
  name2: string;
  dateTime: string;
  venue: string;
  showDetails: boolean;
  cardSnapshot?: IInvitationSnapshot;
}

export interface IEvent extends Document {
  hostId: Types.ObjectId;
  title: string;
  hostName: string;
  email: string;
  phone: string;
  eventDate: Date;
  timings: string;
  venue: string;
  latitude?: number;
  longitude?: number;
  totalGuests: number;
  guestsPerTable: number;
  tablesCount: number;
  badgeBackgroundColor: string;
  badgeTextColor: string;
  guestBannerColor: string;
  activities: IEventActivity[];
  photos: IEventPhoto[];
  invitationDesign?: IInvitationDesign;
  createdAt: Date;
  updatedAt: Date;
}

const activitySchema = new Schema<IEventActivity>({
  activity: { type: String, required: true, trim: true },
  time: { type: String, required: true, trim: true },
});

const photoSchema = new Schema<IEventPhoto>({
  url: { type: String, required: true, trim: true },
  publicId: { type: String, required: true, trim: true },
  uploadedAt: { type: Date, default: Date.now },
});

const invitationSnapshotSchema = new Schema<IInvitationSnapshot>(
  {
    url: { type: String, required: true, trim: true },
    publicId: { type: String, required: true, trim: true },
  },
  { _id: false }
);

const invitationDesignSchema = new Schema<IInvitationDesign>(
  {
    templateName: { type: String, required: true, trim: true },
    bgColor: { type: String, required: true, trim: true },
    textColor: { type: String, required: true, trim: true },
    fontFamily: { type: String, required: true, trim: true },
    intro: { type: String, default: "", trim: true },
    name1: { type: String, default: "", trim: true },
    name2: { type: String, default: "", trim: true },
    dateTime: { type: String, default: "", trim: true },
    venue: { type: String, default: "", trim: true },
    showDetails: { type: Boolean, default: true },
    cardSnapshot: { type: invitationSnapshotSchema, default: undefined },
  },
  { _id: false }
);

const eventSchema = new Schema<IEvent>(
  {
    hostId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    title: {
      type: String,
      required: [true, "Event title / function type is required"],
      trim: true,
    },
    hostName: {
      type: String,
      required: [true, "Host name is required"],
      trim: true,
    },
    email: {
      type: String,
      default: "",
      lowercase: true,
      trim: true,
    },
    phone: {
      type: String,
      default: "",
      trim: true,
    },
    eventDate: {
      type: Date,
      required: [true, "Event date is required"],
    },
    timings: {
      type: String,
      default: "7:00 PM – 11:30 PM",
      trim: true,
    },
    venue: {
      type: String,
      default: "Grand Celebration Hall",
      trim: true,
    },
    latitude: {
      type: Number,
      default: undefined,
    },
    longitude: {
      type: Number,
      default: undefined,
    },
    totalGuests: {
      type: Number,
      default: 0,
      min: 0,
    },
    guestsPerTable: {
      type: Number,
      default: 8,
      min: 1,
    },
    tablesCount: {
      type: Number,
      default: 0,
      min: 0,
    },
    badgeBackgroundColor: {
      type: String,
      default: "#EDE4F7",
    },
    badgeTextColor: {
      type: String,
      default: "#561A83",
    },
    guestBannerColor: {
      type: String,
      default: "#EBD9FA",
    },
    activities: {
      type: [activitySchema],
      default: [],
    },
    photos: {
      type: [photoSchema],
      default: [],
    },
    invitationDesign: {
      type: invitationDesignSchema,
      default: undefined,
    },
  },
  { timestamps: true }
);

export const Event = mongoose.model<IEvent>("Event", eventSchema);
