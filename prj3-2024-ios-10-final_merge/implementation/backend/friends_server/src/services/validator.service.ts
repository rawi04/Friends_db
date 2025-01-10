import {differenceInYears} from 'date-fns';
import validator from 'validator';
import {LoginRequest} from '../dtos/login/login_request.dto';
import {RegisterRequest} from '../dtos/register/register_request.dto';
import {ServiceError} from '../errors/service-error.error';

export class Validator {
  private minAge = 13;

  private strongPass(pass: string): boolean {
    return validator.isStrongPassword(pass, {
      minLength: 6,
      minLowercase: 1,
      minUppercase: 1,
      minSymbols: 1,
    });
  }

  public trim(input: string): string {
    return validator.trim(input);
  }

  public normalizeEmail(email: string): string {
    if (!email) {
      throw new Error('Email is required');
    }
    return email.trim().toLowerCase();
  }

  private verifyAge(dateOfBirth: Date): boolean {
    const age = differenceInYears(new Date(), dateOfBirth);
    return age >= this.minAge;
  }

  public validateEmail(email: string): boolean {
    return validator.isEmail(email);
  }

  public validateRegister(registerRequest: RegisterRequest): RegisterRequest {
    const email: string = validator.trim(registerRequest.email);
    const password: string = validator.trim(registerRequest.password);

    if (!validator.isEmail(email)) {
      throw ServiceError.WRONG_EMAIL_FORMAT;
    }
    if (!this.strongPass(password)) {
      throw ServiceError.WRONG_PASSWORD;
    }
    if (!this.verifyAge(registerRequest.dob)) {
      throw ServiceError.UNDERAGE;
    }
    return {
      email: email,
      password: password,
      dob: registerRequest.dob,
    };
  }

  public validateLogin(loginRequest: LoginRequest): LoginRequest {
    const email: string = validator.trim(loginRequest.email);
    const password: string = validator.trim(loginRequest.password);
    if (!validator.isEmail(email)) {
      throw ServiceError.WRONG_EMAIL_FORMAT;
    }
    return {
      email: email,
      password: password,
    };
  }
}
