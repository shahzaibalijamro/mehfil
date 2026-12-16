import mongoose, { Document, Schema, Types } from "mongoose";

export type TableShape = "round" | "rectangular";

export interface ISeatingTable extends Document {
  eventId: Types.ObjectId;
  hostId: Types.ObjectId;
  name: string;
  shape: TableShape;
  seatCapacity: number;
  assignedGuestIds: Types.ObjectId[];
  createdAt: Date;
  updatedAt: Date;
}

const seatingTableSchema = new Schema<ISeatingTable>(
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
    name: {
      type: String,
      required: [true, "Table name is required"],
      trim: true,
    },
    shape: {
      type: String,
      enum: ["round", "rectangular"],
      default: "round",
    },
    seatCapacity: {
      type: Number,
      required: true,
      min: [1, "Seat capacity must be at least 1"],
      max: [30, "Seat capacity cannot exceed 30"],
      default: 8,
    },
    assignedGuestIds: {
      type: [{ type: Schema.Types.ObjectId, ref: "EventGuest" }],
      default: [],
    },
  },
  { timestamps: true }
);

export const SeatingTable = mongoose.model<ISeatingTable>(
  "SeatingTable",
  seatingTableSchema
);
