import {repository} from '@loopback/repository';
import {FriendsUserRepository, SettingsRepository} from '../repositories';
import {inject, injectable} from '@loopback/core';
import { Hasher } from './hasher.service';
import { HttpErrors } from '@loopback/rest';

@injectable()
export class PasswordService {
  constructor(
    @repository(FriendsUserRepository) private userRepo: FriendsUserRepository,
    @inject('services.Hasher') private hasher: Hasher,
  ) {}

  async changePassword(userId: number, oldPassword: string, newPassword: string): Promise<void> {
    try {
      const user = await this.userRepo.findById(userId);
      
      if (!user) {
        throw new HttpErrors.NotFound(`User with ID ${userId} not found`);
      }
  
      const isOldPasswordValid = await this.hasher.comparePassword(oldPassword, user.password);
      if (!isOldPasswordValid) {
        throw new HttpErrors.BadRequest('Invalid old password');
      }
  
      const hashedNewPassword = await this.hasher.hashPassword(newPassword);
  
      user.password = hashedNewPassword;
      await this.userRepo.updateById(userId, user);
  
    } catch (error) {
      if (error instanceof HttpErrors.HttpError) {
        throw new HttpErrors.InternalServerError("HttpError in passwordService");
      } else {
        throw new HttpErrors.InternalServerError('An unexpected error occurred while changing the password');
      }
    }
  }
}