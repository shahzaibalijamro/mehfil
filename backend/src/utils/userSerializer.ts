import { IUser } from "../models/User";

export const sanitizeUser = (user: IUser) => ({
  id: String(user._id),
  name: user.name,
  email: user.email,
  role: user.role,
  avatar: user.avatar || null,
  phone: user.phone || "",
  dateOfBirth: user.dateOfBirth || "",
  gender: user.gender || "Male",
  notifications: user.notifications || {
    eventReminders: true,
    invitationUpdates: true,
    guestRsvps: true,
    announcements: false,
  },
  createdAt: user.createdAt,
  updatedAt: user.updatedAt,
});
