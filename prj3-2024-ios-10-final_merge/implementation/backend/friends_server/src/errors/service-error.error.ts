import {HttpErrors} from '@loopback/rest';

export enum ServiceErrors {
  WOOPSIE = 'Something went wrong',
  WRONG_EMAIL_FORMAT = 'Wrong email format',
  WRONG_PASSWORD = 'Password must be at least 6 characters long and include at least one lowercase letter, one uppercase letter, and one special character.',
  UNDERAGE = 'User must be at least 13 years old',
  EMAIL_IN_USE = 'This email adress is already used',
  NO_PROFILE = 'Profile of this',
  USER_NOT_FOUND = 'User not found',
  INVALID_PASSWORD = 'Invalid password',
  PROFILE_ALREADY_EXISTS = 'Profile for this account already exists',
  HOBBY_NOT_FOUND = 'Hobby not found',
  PROFILE_NOT_FOUND = 'Profile of this user do not exists',
  CANNOT_SEARCH_FOR_GROUP = 'User needs to have profile and character assigned to search for groups',
}

export class ServiceError extends Error {
  code: ServiceErrors;
  throwHttp: () => void;

  constructor(code: ServiceErrors, throwHttp: () => void) {
    super(code);
    this.code = code;
    this.throwHttp = throwHttp;
  }

  static CANNOT_SEARCH_FOR_GROUP = new ServiceError(
    ServiceErrors.CANNOT_SEARCH_FOR_GROUP,
    () => {
      throw new HttpErrors.NotFound(ServiceErrors.CANNOT_SEARCH_FOR_GROUP);
    },
  );

  static PROFILE_NOT_FOUND = new ServiceError(
    ServiceErrors.PROFILE_NOT_FOUND,
    () => {
      throw new HttpErrors.NotFound(ServiceErrors.PROFILE_NOT_FOUND);
    },
  );

  static WOOPSIE = new ServiceError(ServiceErrors.WOOPSIE, () => {
    throw new HttpErrors.InternalServerError(ServiceErrors.WOOPSIE);
  });

  static WRONG_EMAIL_FORMAT = new ServiceError(
    ServiceErrors.WRONG_EMAIL_FORMAT,
    () => {
      throw new HttpErrors.BadRequest(ServiceErrors.WRONG_EMAIL_FORMAT);
    },
  );

  static WRONG_PASSWORD = new ServiceError(ServiceErrors.WRONG_PASSWORD, () => {
    throw new HttpErrors.BadRequest(ServiceErrors.WRONG_PASSWORD);
  });

  static UNDERAGE = new ServiceError(ServiceErrors.UNDERAGE, () => {
    throw new HttpErrors.BadRequest(ServiceErrors.UNDERAGE);
  });

  static EMAIL_IN_USE = new ServiceError(ServiceErrors.EMAIL_IN_USE, () => {
    throw new HttpErrors.Conflict(ServiceErrors.EMAIL_IN_USE);
  });

  static USER_NOT_FOUND = new ServiceError(ServiceErrors.USER_NOT_FOUND, () => {
    throw new HttpErrors.NotFound(ServiceErrors.USER_NOT_FOUND);
  });

  static INVALID_PASSWORD = new ServiceError(
    ServiceErrors.INVALID_PASSWORD,
    () => {
      throw new HttpErrors.Unauthorized(ServiceErrors.INVALID_PASSWORD);
    },
  );

  static PROFILE_ALREADY_EXISTS = new ServiceError(
    ServiceErrors.PROFILE_ALREADY_EXISTS,
    () => {
      throw new HttpErrors.Conflict(ServiceErrors.PROFILE_ALREADY_EXISTS);
    },
  );

  static HOBBY_NOT_FOUND = new ServiceError(
    ServiceErrors.HOBBY_NOT_FOUND,
    () => {
      throw new HttpErrors.NotFound(ServiceErrors.HOBBY_NOT_FOUND);
    },
  );
}
