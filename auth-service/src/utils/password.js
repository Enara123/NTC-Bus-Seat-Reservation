import bcrypt from "bcryptjs";

const SALT_ROUNDS = 10;

export const hashPassword = (plainPassword) => bcrypt.hash(plainPassword, SALT_ROUNDS);

export const verifyPassword = (plainPassword, passwordHash) => {
  if (!plainPassword || !passwordHash) return Promise.resolve(false);
  return bcrypt.compare(plainPassword, passwordHash);
};

// Strip the password hash before a user record is sent back to a client.
export const toPublicUser = (user) => {
  const data = typeof user?.get === "function" ? user.get({ plain: true }) : { ...user };
  delete data.password;
  return data;
};
