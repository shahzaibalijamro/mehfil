import { User, IUser } from "../models/User";
import { Event } from "../models/Event";
import { AppError } from "../utils/appError";
import {
  destroyCloudinaryAsset,
  isValidCloudinaryUrl,
} from "../config/cloudinary";

export interface UpdateProfileInput {
  name?: string;
  email?: string;
  phone?: string;
  dateOfBirth?: string;
  gender?: string;
}

export const getCurrentUser = async (userId: string): Promise<IUser> => {
  const user = await User.findById(userId);
  if (!user) {
    throw new AppError(404, "User not found");
  }
  return user;
};

export const updateProfile = async (
  userId: string,
  input: UpdateProfileInput
): Promise<IUser> => {
  const user = await User.findById(userId);
  if (!user) {
    throw new AppError(404, "User not found");
  }

  if (input.email && input.email !== user.email) {
    const existing = await User.findOne({
      email: input.email,
      _id: { $ne: user._id },
    });
    if (existing) {
      throw new AppError(409, "Email is already in use by another account");
    }
    user.email = input.email;
  }

  const previousName = user.name;
  if (input.name !== undefined) user.name = input.name;
  if (input.phone !== undefined) user.phone = input.phone;
  if (input.dateOfBirth !== undefined) user.dateOfBirth = input.dateOfBirth;
  if (input.gender !== undefined) user.gender = input.gender;

  await user.save();

  if (user.role === "host" && input.name && input.name !== previousName) {
    await Event.updateMany(
      { hostId: user._id },
      { $set: { hostName: input.name } }
    );
  }

  return user;
};

export const updateAvatar = async (
  userId: string,
  url: string,
  publicId: string
): Promise<IUser> => {
  if (!isValidCloudinaryUrl(url)) {
    throw new AppError(400, "Invalid Cloudinary URL");
  }

  const expectedPrefix = `mehfil/avatars/${userId}`;
  if (!publicId.startsWith(expectedPrefix)) {
    throw new AppError(400, "Invalid Cloudinary asset folder for user avatar");
  }

  const user = await User.findById(userId);
  if (!user) {
    throw new AppError(404, "User not found");
  }

  const oldPublicId = user.avatar?.publicId;
  user.avatar = { url, publicId };
  await user.save();

  if (oldPublicId && oldPublicId !== publicId) {
    await destroyCloudinaryAsset(oldPublicId);
  }

  return user;
};

export const removeAvatar = async (userId: string): Promise<IUser> => {
  const user = await User.findById(userId);
  if (!user) {
    throw new AppError(404, "User not found");
  }

  const oldPublicId = user.avatar?.publicId;
  user.avatar = undefined;
  await user.save();

  if (oldPublicId) {
    await destroyCloudinaryAsset(oldPublicId);
  }

  return user;
};

export const changePassword = async (
  userId: string,
  currentPassword: string,
  newPassword: string
): Promise<void> => {
  const user = await User.findById(userId).select("+password");
  if (!user) {
    throw new AppError(404, "User not found");
  }

  const isMatch = await user.comparePassword(currentPassword);
  if (!isMatch) {
    throw new AppError(400, "Current password is incorrect");
  }

  user.password = newPassword;
  await user.save();
};

export const updateNotifications = async (
  userId: string,
  prefs: Partial<IUser["notifications"]>
): Promise<IUser> => {
  const user = await User.findById(userId);
  if (!user) {
    throw new AppError(404, "User not found");
  }

  user.notifications = {
    eventReminders: prefs.eventReminders ?? user.notifications.eventReminders,
    invitationUpdates: prefs.invitationUpdates ?? user.notifications.invitationUpdates,
    guestRsvps: prefs.guestRsvps ?? user.notifications.guestRsvps,
    announcements: prefs.announcements ?? user.notifications.announcements,
  };

  await user.save();
  return user;
};
