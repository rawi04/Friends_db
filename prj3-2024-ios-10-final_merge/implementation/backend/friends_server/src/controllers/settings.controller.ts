import {inject} from '@loopback/core';
import { PasswordService } from '../services/password.service';
import { FriendsUserRepository, HobbyRepository, ProfileHobbyRepository, ProfileRepository, SettingsRepository } from '../repositories';
import { repository } from '@loopback/repository';
import { del, get, getModelSchemaRef, HttpErrors, param, patch, post, put, requestBody, response } from '@loopback/rest';
import { SettingsRequest } from '../dtos/settings_request.dto';
import { request } from 'http';
import { FriendsUser, FriendsUserRelations, Settings } from '../models'
import { JWTService } from '@loopback/authentication-jwt';


export class SettingsController {
  constructor(
    @inject('services.password') private passwordChangeService: PasswordService,
    @inject('services.jwt') private jwtService : JWTService,
    @repository(FriendsUserRepository) private userRepository: FriendsUserRepository, 
    @repository(SettingsRepository) private settingsRepository: SettingsRepository,
    @repository(ProfileHobbyRepository) private profileHobbyRepository : ProfileHobbyRepository,
    @repository(ProfileRepository) private profileRepository: ProfileRepository
  ) {}

  @get('/settings/{userId}', {
    responses: {
      '200': {
        description: 'Retrieve user settings',
        content: {
          'application/json': {
            schema: getModelSchemaRef(SettingsRequest),
          },
        },
      },
      '400': {
        description: "Unable to retrieve user's settings",
        content: {
          'application/json': {
            schema: {
              type: 'object',
              properties: {
                error: {type: 'string'},
              },
            },
          },
        },
      },
    },
  })
  public async getUserSettings(
    @param.path.number('userId') userId: number, 
    @param.header.string('Authorization') token: string
  ): Promise<SettingsRequest> {
    await this.jwtService.verifyToken(token);
  
    let settings: Settings | null;
    try {
      settings = await this.userRepository.settings(userId).get();
    } catch (err) {
      throw new HttpErrors.NotFound('Error retrieving user settings');
    }
  
    const settingsResponse = this.mapSettingsToResponse(settings);
    return settingsResponse;
  } 

  /* CREATE SETTINGS TRIGGERED IN REGISTER ENDPOINT
  @post('/settings/{userId}/create', {
    responses: {
      '200' : {
        description: 'Settings correctly created',
        content: {
          'application/json' : {
            schema: getModelSchemaRef(SettingsRequest)
          },
        },
      },
      '401' : {
        description: 'Token verification failed',
        content: {
          'application/json' : {
            schema: {type: 'object', properties: {error: {type: 'string'}}},
          },
        },
      },
      '404' : {
        description: 'User not found',
        content: {
          'application/json' : {
            schema: {type: 'object', properties: {error: {type: 'string'}}},
          },
        },
      },
    },
  })
  async createSettings(
    @requestBody({
      content: {
        'application/json': {
          schema: getModelSchemaRef(SettingsRequest),
        },
      },
    })
    settings: SettingsRequest,
    @param.header.string('Authorization') token: string,
  ) : Promise<SettingsRequest>{

    try{
      await this.jwtService.verifyToken(token)
    } catch (error){
      throw new HttpErrors.Unauthorized('Token verification failed'); 
    }

    const {...props} = settings;
    let found: FriendsUser & FriendsUserRelations;

    try{
      found = await this.userRepository.findById(settings.userId);
    } catch (error){
      throw new HttpErrors.NotFound('Unable to retrieve user from the database')
    }

    const newSettings = await this.settingsRepository.create({friendsUserId: settings.userId, canChangePassword : settings.canChangePassword});
    const mappedSettings = this.mapSettingsToResponse(newSettings);

    return mappedSettings
  }
    */


  // FUNCTIONALITIES PRESENT IN THE SETTINGS TAB

  @patch('/settings/{userId}/changePassword', {
    responses: {
      '200': {
        description: 'Password successfully updated',
        content: {
          'application/json': {
            schema: {type: 'object', properties: {message: {type: 'string'}}},
          },
        },
      },
      '400': {
        description: 'Bad Request',
        content: {
          'application/json': {
            schema: {type: 'object', properties: {error: {type: 'string'}}},
          },
        },
      },
    },
  })
  public async changePassword(
    @param.path.number('userId') userId: number,
    @param.header.string('Authorization') token: string,
    @requestBody({
      description: 'Old and new password',
      required: true,
      content: {
        'application/json': {
          schema: {
            type: 'object',
            properties: {
              oldPassword: {type: 'string'},
              newPassword: {type: 'string'},
            },
            required: ['oldPassword', 'newPassword'],
          },
        },
      },
    })
    passwords: {oldPassword: string; newPassword: string},
  ): Promise<{message: string}> {
    try {
      await this.jwtService.verifyToken(token);
      await this.passwordChangeService.changePassword(userId, passwords.oldPassword, passwords.newPassword);
      return {message: 'Password updated successfully'};
    } catch (error) {
      throw new HttpErrors.InternalServerError(error.message);
    }
  }

  @del('/settings/{userId}/deleteAccount', {
    responses: {
      '200': {
        description: 'User successfully deleted',
        content: {
          'application/json': {
            schema: {
              type: 'object',
              properties: {
                message: { type: 'string' },
              },
            },
          },
        },
      },
      '400': {
        description: 'Bad Request',
        content: {
          'application/json': {
            schema: {
              type: 'object',
              properties: {
                error: { type: 'string' },
              },
            },
          },
        },
      },
      '404': {
        description: 'Not Found',
        content: {
          'application/json': {
            schema: {
              type: 'object',
              properties: {
                error: { type: 'string' },
              },
            },
          },
        },
      },
    },
  })
  public async deleteAccount(
    @param.path.number('userId') userId: number,
    @param.header.string("Authorization") token: string
  ): Promise<{ message: string }> {
    try {
      await this.jwtService.verifyToken(token);

      const user = await this.userRepository.findById(userId);
      const profile = await this.profileRepository.findOne({where: {userId: userId}});
      
      if(profile){
        const profileHobbyResult = await this.profileHobbyRepository.deleteAll({profileId: profile.id});
        const profileResult = await this.profileRepository.deleteAll({userId: userId});
      }
      
      const settingsResult = await this.settingsRepository.deleteAll({friendsUserId: userId});
      const userResult = await this.userRepository.deleteAll({id: userId});

  
      return { message: 'User successfully deleted' };
    } catch (error) {
      if(error.message = 'Token is invalid'){
        throw new HttpErrors.Unauthorized(error.message);
      }
      throw new HttpErrors.InternalServerError(error.message);
    }
  }

  private mapSettingsToResponse(settings: Settings): SettingsRequest {
    return {
      userId: settings.friendsUserId,
      canChangePassword: settings.canChangePassword,
    };
  }
}